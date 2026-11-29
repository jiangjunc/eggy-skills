# -*- coding: utf-8 -*-
"""挂点查询（技能版）：模型 → 挂点序列；部位词 → hardPointId；下标 → 挂点名。

**派生自 montage 知识库的 `kb/query_sockets.py`**（匹配逻辑逐字一致：方位词表 +
名字词素 + 部位词素、四级排序）。差异只有数据层——技能版读**单个自包含数据包**
而不是知识库的多个产物文件，故可脱离开发机发布。修改匹配逻辑时两侧须同步。

数据包（`montage_sockets_pack.json[.gz]`）含：全部模型的挂点序列（名字 + 下标）、
模型桥接（key / uid / 显示名 / .gim 路径）、方位词表。定位顺序：

  1. `--data <路径>` 显式指定；
  2. 脚本同目录的 `montage_sockets_pack.json.gz` 或 `.json`；
  3. 环境变量 `MONTAGE_SOCKETS_PACK`。

⚠️ **数据包是发布快照**：挂点序列随资源版本重生成，用过期包查出的下标会**静默错值**
（落帧成功、运行时表现错误，校验器抓不住"挂错部位"）。输出会带包的生成时间与资源
版本戳；对不上当前资源版本时，以编辑器运行时的 `get_socket_name(i)` 为准。

用法：

    python query_sockets.py 9000094                  # 列挂点清单（key/uid/路径/显示名皆可）
    python query_sockets.py 9000094 --part 右手       # 部位词匹配 → 候选（按证据强度排序）
    python query_sockets.py 9000094 --id 550         # 下标反查（--id=-1 为「不挂接」）
    python query_sockets.py 9000094 --part 右手 --json
    python query_sockets.py --selftest

**候选列表不是答案**：命中多条或一条不中时列给作者挑，不外推、不猜——挂点名无语义
（`c01` / `Socket_char1`）时离线没有判据，猜错的代价不可逆。
"""
from __future__ import print_function

import argparse
import gzip
import io
import json
import os
import re
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PACK_NAMES = ('montage_sockets_pack.json.gz', 'montage_sockets_pack.json',
              'montage_sockets_pack.txt')   # .txt = 同一份 JSON（部分知识库只收文档类型）

# 名字方位词素（与 kb/query_sockets.py 的 _LEXICON 保持一致；词素须处于 `_` 或串界之间，
# 防子串误报：`lod` 不含词素 l，拼音 bei 不入本组）
_LEXICON = (
    (re.compile(r'(?:^|_)l(?:_|$)'), '左'),
    (re.compile(r'(?:^|_)left(?:_|$)'), '左'),
    (re.compile(r'(?:^|_)zuo(?:_|$)'), '左'),
    (re.compile(r'(?:^|_)lhand(?:_|$)'), '左'),
    (re.compile(r'(?:^|_)r(?:_|$)'), '右'),
    (re.compile(r'(?:^|_)right(?:_|$)'), '右'),
    (re.compile(r'(?:^|_)you(?:_|$)'), '右'),
    (re.compile(r'(?:^|_)rhand(?:_|$)'), '右'),
    (re.compile(r'(?:^|_)(?:up|top)(?:_|$)'), '上'),
    (re.compile(r'(?:^|_)(?:down|bottom)(?:_|$)'), '下'),
    (re.compile(r'(?:^|_)(?:back|rear)(?:_|$)'), '后'),
    (re.compile(r'(?:^|_)front(?:_|$)'), '前'),
    (re.compile(r'(?:^|_)(?:mid|center|centre)(?:_|$)'), '中'),
)

# 部位词素 → 方位弱推断（inferred；仅当词表未给出方位时补充）。hand 不在此表：
# 单说 hand 定不了左右，左右须由词素 `_l`/`_r` 给出。
_BODY_DIR = (
    (re.compile(r'(?:^|_)(?:head|tou)(?:_|$)'), '上'),
    (re.compile(r'(?:^|_)(?:foot|jiao)(?:_|$)'), '下'),
    (re.compile(r'(?:^|_)(?:tail|weiba)(?:_|$)'), '后'),
    (re.compile(r'(?:^|_)mouth(?:_|$)'), '口部'),
)

# 作者部位词 → (方位集合, 部位词素集合)。含功能词（"武器/剑"）——定不了方位，
# 但能匹配 `l_weapon`/`r_weapon`，两个候选并列交给作者选。
_PART_WORDS = (
    ('右手', ('右',), ('hand',)),
    ('左手', ('左',), ('hand',)),
    ('手臂', ('左', '右'), ('hand',)),
    ('头顶', ('上', '头顶'), ('head',)),
    ('头', ('上', '头顶', '头部'), ('head',)),
    ('背上', ('后', '背'), ('back',)),
    ('背', ('后', '背'), ('back',)),
    ('脚', ('下',), ('foot',)),
    ('尾', ('后',), ('tail',)),
    ('身体', ('中',), ()),
    ('胸前', ('前',), ('chest',)),
    ('胸', ('前',), ('chest',)),
    ('右', ('右',), ()),
    ('左', ('左',), ()),
    ('上', ('上',), ()),
    ('下', ('下',), ()),
    ('前', ('前',), ()),
    ('后', ('后',), ()),
    ('中', ('中',), ()),
    ('武器', (), ('weapon',)),
    ('剑', (), ('weapon',)),
    ('刀', (), ('weapon',)),
)

_cache = {}


def load_pack(path=None):
    """读数据包。返回 (pack, 实际路径)。找不到时抛 IOError 并给出指引。"""
    if 'pack' in _cache:
        return _cache['pack'], _cache['pack_path']
    cands = []
    if path:
        cands.append(path)
    env = os.environ.get('MONTAGE_SOCKETS_PACK')
    if env:
        cands.append(env)
    for n in PACK_NAMES:
        cands.append(os.path.join(HERE, n))
    for p in cands:
        if not os.path.isfile(p):
            continue
        if p.endswith('.gz'):
            with gzip.open(p, 'rb') as f:
                data = json.loads(f.read().decode('utf-8'))
        else:
            with io.open(p, encoding='utf-8') as f:
                data = json.load(f)
        _cache['pack'], _cache['pack_path'] = data, p
        return data, p
    raise IOError('未找到挂点数据包（montage_sockets_pack.json[.gz]）。'
                  '放置到脚本同目录、用 --data 指定、或设环境变量 MONTAGE_SOCKETS_PACK')


def _vocab(pack=None):
    """方位词表（从数据包）。不显式传 pack 时用 load_pack 已缓存的那份。"""
    if 'vocab' not in _cache:
        pack = pack or _cache.get('pack')
        _cache['vocab'] = dict((r['name'], r) for r in pack['direction_vocab'])
    return _cache['vocab']


def resolve_model(arg, pack):
    """模型参数 → (gim 路径, [key, uid, display] 或 None)。歧义时抛 ValueError。"""
    rec = None
    if arg.lstrip('-').isdigit():
        want = int(arg)
        for m in pack['models']:
            if m[0] == want:
                rec = m
                break
    if rec is None:
        hits = [m for m in pack['models'] if m[1] and m[1] == arg]
        if len(hits) > 1:
            raise ValueError('uid「%s」对应多个模型：%s'
                             % (arg, ', '.join(str(m[0]) for m in hits)))
        if hits:
            rec = hits[0]
    norm = arg.replace('\\', '/')
    if rec is None:
        for m in pack['models']:
            if m[3] == norm:
                rec = m
                break
    if rec is None:
        hits = [m for m in pack['models'] if m[2] and m[2] == arg]
        if len(hits) > 1:
            raise ValueError('显示名「%s」对应多个模型（用 key 指定）：%s'
                             % (arg, ', '.join('%s=%s' % (m[0], m[3]) for m in hits)))
        if hits:
            rec = hits[0]
    if rec is not None:
        return rec[3], rec
    if norm in pack['gims']:
        return norm, None
    raise ValueError('模型「%s」不在数据包中（models: %d 条，gims: %d 条）'
                     % (arg, len(pack['models']), len(pack['gims'])))


def sockets_of(gim, pack):
    """gim 路径 → 挂点序列与元信息；无值域返回 None。取法同知识库 join 规则。"""
    rec = pack['gims'].get(gim)
    if not rec:
        return None
    if rec['s'][0] == 's':          # source == 'skeleton'
        seq = pack['skeletons'][rec['k']]
    else:
        seq = rec['v']
    return {
        'source': 'skeleton' if rec['s'][0] == 's' else 'gim',
        'skeleton': rec.get('k'),
        'conflict': rec['c'],
        'min_value': -1,
        'max_value': rec['m'],
        'count': len(seq),
        'sockets': [{'i': p[0], 'name': p[1]} for p in seq],
    }


def annotate(name, vocab=None, pack=None):
    """挂点名 → [{'dir','from','basis'}]。词表（策展结论）与词素识别（逐名字）并用。"""
    vocab = vocab if vocab is not None else _vocab(pack)
    ann = []
    row = vocab.get(name)
    if row and row['directions']:
        for d in row['directions']:
            ann.append({'dir': d, 'from': 'vocab', 'basis': row['basis']})
    low = name.lower()
    for pat, d in _LEXICON:
        if pat.search(low) and d not in [a['dir'] for a in ann]:
            ann.append({'dir': d, 'from': 'lexicon', 'basis': 'explicit'})
    if not ann:
        for pat, d in _BODY_DIR:
            if pat.search(low):
                ann.append({'dir': d, 'from': 'lexicon', 'basis': 'inferred'})
    return ann


def part_labels(word):
    """作者部位词 → (方位集合, 部位词素集合)。单字词条被命中的多字词条覆盖时丢弃
    （最长匹配优先）：`右手上` 的"上"、`头顶` 的"头"都不得单独计入。"""
    multi = [(key, ds, ps) for key, ds, ps in _PART_WORDS if len(key) > 1 and key in word]
    spans = [(word.index(k), len(k)) for k, _, _ in multi]
    dirs, parts = set(), set()
    for key, ds, ps in _PART_WORDS:
        if key not in word:
            continue
        if len(key) == 1:
            pos = word.index(key)
            if any(start <= pos <= start + ln for start, ln in spans):
                continue
        dirs.update(ds)
        parts.update(ps)
    return dirs, parts


def _name_pref(name):
    """排序的名字系数：ugc_*（UGC 标准挂点集）优先 < 其余 < eff_*（语义是"挂了哪个
    特效"而非部位）。以名字前缀判定（数据包不带 kinds 表），与知识库版 kinds 口径一致。"""
    low = name.lower()
    if low.startswith('ugc_'):
        return 0
    if low.startswith('eff_'):
        return 2
    return 1


def match(seq, word, vocab=None, pack=None):
    """在挂点序列内按部位词匹配 → 候选（已排序）。返回 (候选列表, 词元信息)。"""
    vocab = vocab if vocab is not None else _vocab(pack)
    dirs, parts = part_labels(word)
    out = []
    for s in seq:
        ann = annotate(s['name'], vocab)
        hit_dirs = sorted(set(a['dir'] for a in ann) & dirs) if dirs else []
        low = s['name'].lower()
        hit_parts = sorted(p for p in parts if p in low) if parts else []
        if not hit_dirs and not hit_parts:
            continue
        vocab_hit = any(a['from'] == 'vocab' and a['dir'] in dirs for a in ann)
        if hit_parts and hit_dirs:
            rank = 1
        elif vocab_hit:
            rank = 2
        elif hit_dirs:
            rank = 3
        else:
            rank = 4
        out.append({
            'i': s['i'], 'name': s['name'], 'rank': rank,
            'dirs': [a['dir'] for a in ann],
            'evidence': ann,
            'hit_dirs': hit_dirs, 'hit_parts': hit_parts,
        })
    out.sort(key=lambda c: (c['rank'], _name_pref(c['name']), c['i']))
    return out, {'dirs': sorted(dirs), 'parts': sorted(parts)}


def find_by_id(vr, hp):
    """下标反查。返回 (状态, 描述)：ok / none(-1) / out_of_range。"""
    if hp == vr['min_value']:
        return 'none', 'hardPointId=-1：编辑器 UI 的「不挂接」占位，合法且无对应挂点名'
    if hp < 0 or hp > vr['max_value']:
        return 'out_of_range', ('hardPointId=%s 越界：合法范围 [-1, %s]'
                                % (hp, vr['max_value']))
    for s in vr['sockets']:
        if s['i'] == hp:
            return 'ok', s['name']
    return 'out_of_range', 'hardPointId=%s 不在序列内（序列不连续）' % hp


def _stamp(pack):
    return '数据包 %s（资源版本 %s）' % (pack.get('generated_at') or '?',
                                        pack.get('source_revision') or '?')


def _vr_text(gim, vr, pack):
    parts = ['来源 %s' % vr['source']]
    if vr['source'] == 'skeleton':
        parts.append('骨架 %s' % vr['skeleton'])
    parts.append('%d 项' % vr['count'])
    parts.append('合法范围 [-1, %d]' % vr['max_value'])
    if vr['conflict']:
        parts.append('⚠️ conflict：两层不一致、未裁决 —— 落值前须运行时确认')
    return '%s\n  %s' % (gim, '；'.join(parts))


def _ann_text(c):
    bits = ['%s(%s·%s)' % (a['dir'], a['from'], a['basis']) for a in c['evidence']]
    tag = []
    if c['hit_dirs']:
        tag.append('方位命中 ' + '/'.join(c['hit_dirs']))
    if c['hit_parts']:
        tag.append('部位命中 ' + '/'.join(c['hit_parts']))
    return '%s  [%s]' % (' '.join(bits) if bits else '-', '，'.join(tag))


def main(argv=None):
    ap = argparse.ArgumentParser(description='挂点查询（技能版，见 docstring）')
    ap.add_argument('model', nargs='?', help='模型：key(数字) / uid / .gim 路径 / 显示名')
    ap.add_argument('--part', help='部位词（右手 / 头顶 / 武器 …）')
    ap.add_argument('--id', type=int, help='按 hardPointId 反查（-1 = 不挂接）')
    ap.add_argument('--all', action='store_true', help='列全部挂点/全部候选')
    ap.add_argument('--limit', type=int, default=10, help='候选显示上限（默认 10）')
    ap.add_argument('--json', action='store_true')
    ap.add_argument('--data', help='数据包路径（默认：脚本同目录 montage_sockets_pack.json[.gz]）')
    ap.add_argument('--selftest', action='store_true')
    args = ap.parse_args(argv)

    if args.selftest:
        return selftest()
    if not args.model:
        ap.print_help()
        return 2

    try:
        pack, pack_path = load_pack(args.data)
    except IOError as e:
        print('%s' % e)
        return 2
    try:
        gim, rec = resolve_model(args.model, pack)
    except ValueError as e:
        print(e)
        return 2

    vr = sockets_of(gim, pack)
    if vr is None:
        msg = ('模型 %s 无挂点值域：既无骨架挂点、也无 .gim <Sockets> 声明 —— '
               '对这类模型 hardPointId 无意义（不是"查不到"，是"不适用"）' % gim)
        if args.json:
            print(json.dumps({'model': {'arg': args.model, 'gim': gim},
                              'value_range': None, 'error': msg,
                              'pack': _stamp(pack)}, ensure_ascii=False, indent=1))
        else:
            print(msg)
        return 0

    doc = {
        'pack': {'path': pack_path, 'generated_at': pack.get('generated_at'),
                 'source_revision': pack.get('source_revision')},
        'model': {'arg': args.model, 'key': (rec or [None])[0],
                  'uid': (rec or ['', ''])[1], 'path': gim,
                  'display': (rec or ['', '', ''])[2]},
        'value_range': dict((k, vr[k]) for k in
                            ('source', 'skeleton', 'conflict', 'min_value', 'max_value', 'count')),
    }

    if args.id is not None:
        status, detail = find_by_id(vr, args.id)
        if status == 'ok':
            ann = annotate(detail)
            doc['lookup'] = {'id': args.id, 'name': detail, 'annotation': ann}
            if not args.json:
                print('模型 %s（%s）' % (gim, _stamp(pack)))
                print('  hardPointId=%d → %s  %s' % (args.id, detail,
                      ' '.join('(%s·%s)' % (a['dir'], a['basis']) for a in ann) or ''))
        else:
            doc['lookup'] = {'id': args.id, 'error': detail}
            if not args.json:
                print(detail)
        if args.json:
            print(json.dumps(doc, ensure_ascii=False, indent=1))
        return 0

    if args.part:
        cands, q = match(vr['sockets'], args.part, pack=pack)
        doc['query'] = {'part': args.part, 'dirs': q['dirs'], 'parts': q['parts']}
        doc['candidates'] = cands[:None if args.all else args.limit]
        doc['candidate_total'] = len(cands)
        if not args.json:
            print(_vr_text(gim, vr, pack))
            n = len(cands)
            print('查询「%s」（方位 %s / 部位 %s）→ 命中 %d 条%s'
                  % (args.part, '/'.join(q['dirs']) or '-', '/'.join(q['parts']) or '-', n,
                     '' if (args.all or n <= args.limit) else '，显示前 %d' % args.limit))
            if not n:
                print('  无匹配。候选给不出就"问作者"——不外推、不猜。'
                      '可用 --all 列全部挂点由作者挑选。')
            for c in (cands if args.all else cands[:args.limit]):
                print('  %-4d %-32s %s' % (c['i'], c['name'], _ann_text(c)))
            if vr['count'] == 1:
                print('  ⚠️ 该模型仅 1 个挂点（无部位区分）——"挂哪"落值相同。')
        if args.json:
            print(json.dumps(doc, ensure_ascii=False, indent=1))
        return 0

    doc['sockets'] = vr['sockets'] if args.all else vr['sockets'][:40]
    doc['socket_total'] = vr['count']
    if not args.json:
        print(_vr_text(gim, vr, pack))
        n = vr['count']
        show = vr['sockets'] if (args.all or n <= 40) else vr['sockets'][:40]
        for s in show:
            ann = annotate(s['name'], pack=pack)
            print('  %-4d %-40s %s' % (s['i'], s['name'],
                  ' '.join('%s(%s)' % (a['dir'], a['basis']) for a in ann)))
        if len(show) < n:
            print('  … 另有 %d 项，--all 展开' % (n - len(show)))
    if args.json:
        print(json.dumps(doc, ensure_ascii=False, indent=1))
    return 0


def selftest():
    checks, fails = [], []

    def check(label, cond):
        checks.append(label)
        if not cond:
            fails.append(label)

    try:
        pack, _p = load_pack()
    except IOError as e:
        print('FAIL 数据包缺失：%s' % e)
        return 1

    check('词素 ugc_hand_l→左', [a['dir'] for a in annotate('ugc_hand_l', pack=pack)] == ['左'])
    check('词素 Socket_right_hand→右', [a['dir'] for a in annotate('Socket_right_hand', pack=pack)] == ['右'])
    check('词素 子串不误报（lod 不含 l）', annotate('char_lod_x', pack=pack) == [])
    d, p = part_labels('右手')
    check('部位词 右手→右/hand', d == set(['右']) and p == set(['hand']))
    d, p = part_labels('右手上')
    check('部位词 右手上（单字上不误命中）', d == set(['右']) and p == set(['hand']))
    d, p = part_labels('头顶')
    check('部位词 头顶', d == set(['上', '头顶']) and p == set(['head']))

    gim = None
    for m in pack['models']:
        if 'danzai01_lod' in (m[3] or '') and 'cw_' in (m[3] or ''):
            gim = m[3]
            break
    check('数据包含 danzai 模型', gim is not None)
    if gim:
        vr = sockets_of(gim, pack)
        check('danzai 有值域且 1420 项', vr is not None and vr['count'] == 1420)
        if vr:
            cands, _q = match(vr['sockets'], '右手', pack=pack)
            check('右手 首位=ugc_hand_r', bool(cands) and cands[0]['name'] == 'ugc_hand_r')
            st, name = find_by_id(vr, 550)
            check('反查 550→ugc_hand_r', st == 'ok' and name == 'ugc_hand_r')
            st, _ = find_by_id(vr, -1)
            check('反查 -1=不挂接', st == 'none')
            st, _ = find_by_id(vr, 1420)
            check('反查越界', st == 'out_of_range')

    for label in fails:
        print('FAIL %s' % label)
    if fails:
        return 1
    print('ok  %d 项检查通过（%s）' % (len(checks), _stamp(pack)))
    return 0


if __name__ == '__main__':
    sys.exit(main())
