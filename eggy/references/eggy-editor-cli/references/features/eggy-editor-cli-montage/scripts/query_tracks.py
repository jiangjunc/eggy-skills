# -*- coding: utf-8 -*-
"""轨道结构与关键帧字段查询（技能版）：建轨落帧前"该写什么"的本地依据。

**派生自 montage 知识库的 `kb/out/track_reference.json` + `kb/out/schema.json`**，
经 `kb/export_track_pack.py` 合成单个自包含数据包（`montage_tracks_pack.json[.gz]`），
故可脱离开发机发布。改了导出侧（轨道元类、配置表或在线 dump）要重导此包。

回答四类问题：

  1. **建轨**：某父轨允许挂哪些子轨（`--children`）／这条轨能挂在谁下面（`--parents`）；
  2. **字段**：某类轨道的关键帧字段名、类型、默认值与取值范围（`--track`）；
  3. **帧模式**：`point` / `span_required` / `not_supported`——决定这一帧要不要给 duration；
  4. **落帧前自检**：字段名与取值形态是否合法（`--check`）。

包内键为**编辑器 API 收的类型名**（不带 `T` 前缀，如 `OgcSfxAttach`），与
`add_eggimon_track` / `add_eggimon_track_frame` 的取值一致。

⚠️ **本脚本不校验两类东西**，别当作"全过就是能写"：
  - **挂点值域**（`hardPointId` 是 per-model 下标）→ 用同目录的 `query_sockets.py --id`；
  - **资源值域**（动作 id / 特效 eid 是否存在）→ 由检索侧（云端数据集）与知识库校验器承担。

用法::

    python query_tracks.py --list                        # 建轨总览：根轨 → 各层可挂子轨
    python query_tracks.py --children CharacterFolder    # 演员下能挂什么
    python query_tracks.py --parents OgcSfxAttach        # 特效轨能挂在谁下面
    python query_tracks.py --track OgcSfxAttach          # 该类轨道的字段与帧模式
    python query_tracks.py --check OgcSfxAttach --time 1.0 --duration 2.0 \
        --prop attachChildId=21407 --prop hardpointid=550
    python query_tracks.py --track OgcSfxAttach --json   # 机器可读
"""
from __future__ import print_function

import argparse
import gzip
import io
import json
import os
import sys

HERE = os.path.dirname(os.path.abspath(__file__))
PACK_NAMES = ('montage_tracks_pack.json.gz', 'montage_tracks_pack.json')
ENV_VAR = 'MONTAGE_TRACKS_PACK'
RESOURCE_SIDE_FIELDS = ('hardPointId',)


def load_pack(path=None):
    cands = []
    if path:
        cands.append(path)
    cands += [os.path.join(HERE, n) for n in PACK_NAMES]
    if os.environ.get(ENV_VAR):
        cands.append(os.environ[ENV_VAR])
    for p in cands:
        if not os.path.exists(p):
            continue
        if p.endswith('.gz'):
            with gzip.open(p, 'rb') as f:
                return json.loads(f.read().decode('utf-8')), p
        with io.open(p, encoding='utf-8') as f:
            return json.load(f), p
    raise SystemExit('找不到数据包 %s（当前目录 %s）' % (' / '.join(PACK_NAMES), HERE))


def stamp(pack):
    return '%s（生成于 %s）' % (pack.get('title'), pack.get('generated_at'))


def _scene_root(pack):
    """场景轨的根：实例名 + 可挂子树（子树记在类上，映射由导出侧核对后写进包）。"""
    sr = pack.get('scene_root') or {}
    return sr.get('instance') or 'SceneTrackRoot', sr.get('children') or []


def cmd_list(pack, args):
    children = pack['children']
    root, top = _scene_root(pack)
    doc = {'root': root, 'folders': dict((t, children.get(t, [])) for t in top)}
    if args.json:
        print(json.dumps(doc, ensure_ascii=False, indent=1))
        return 0
    print(stamp(pack))
    print('%s（场景轨的根）' % root)
    for t in top:
        print('  %s' % t)
        for c in children.get(t, []):
            print('      %s' % c)
    print()
    print('上表展开到第二层；包内共 %d 个轨道类，其余（第三层及其下的变换子树、'
          '各类叶子轨道）用 --children / --track 直接查。' % len(pack['tracks']))
    print('示例：--children PlayerCharacter 看一个角色下能挂什么；'
          '--track OgcSfxAttach 看特效轨的字段。')
    return 0


def cmd_children(pack, args):
    kids = pack['children'].get(args.children)
    if kids is None:
        return _unknown(pack, args.children, '可挂子轨')
    if args.json:
        print(json.dumps({'parent': args.children, 'children': kids}, ensure_ascii=False, indent=1))
        return 0
    print('%s 允许挂 %d 类子轨：' % (args.children, len(kids)))
    for c in kids:
        mode = pack['frame_modes'].get(c)
        print('  %-30s %s' % (c, ('帧模式 %s' % mode) if mode else ''))
    return 0


def cmd_parents(pack, args):
    ps = pack['parents'].get(args.parents)
    if not ps:
        return _unknown(pack, args.parents, '可挂的父轨')
    if args.json:
        print(json.dumps({'track': args.parents, 'parents': ps}, ensure_ascii=False, indent=1))
        return 0
    print('%s 可挂在：%s' % (args.parents, ' / '.join(ps)))
    return 0


def _unknown(pack, name, what):
    un = (pack.get('unavailable') or {}).get(name)
    if un:
        print('%r 在本图上**不可用**：%s' % (name, un))
        print('  （编辑器配置把它列为合法子轨，但运行时装不出来——按它选型会写出静默失效的轨道。）')
        return 2
    near = [k for k in pack['tracks'] if str(name).lower() in k.lower()][:8]
    print('没有 %r 这个轨道类（查的是%s）。' % (name, what))
    if near:
        print('名字相近的有：%s' % ' / '.join(near))
    else:
        print('用 --list 看建轨总览；注意键是不带 T 前缀的类型名（Attach，不是 TAttach）。')
    return 2


def cmd_track(pack, args):
    t = pack['tracks'].get(args.track)
    if t is None:
        return _unknown(pack, args.track, '字段表')
    mode = t.get('frame_mode')
    fields = t.get('fields') or {}
    if args.json:
        print(json.dumps({'track': args.track, 'frame_mode': mode, 'fields': fields,
                          'parents': pack['parents'].get(args.track, []),
                          'children': pack['children'].get(args.track, [])},
                         ensure_ascii=False, indent=1))
        return 0
    print('%s   帧模式 %s' % (args.track, mode or '（未知）'))
    if mode == 'span_required':
        print('  → 写帧必须带 duration')
    elif mode == 'point':
        print('  → 点帧，不带 duration')
    elif mode == 'not_supported':
        print('  → 不支持关键帧')
    ps = pack['parents'].get(args.track)
    if ps:
        print('  可挂在：%s' % ' / '.join(ps))
    ks = pack['children'].get(args.track)
    if ks:
        print('  可挂子轨：%s' % ' / '.join(ks))
    if not fields:
        print('  （本包不含该类轨道的字段表：字段名可能由运行时动态生成'
              '——如材质参数类轨道的键随材质实例而定）')
        return 0
    print('  字段 %d 个：' % len(fields))
    for name in sorted(fields):
        f = fields[name] or {}
        bits = [f.get('value_type') or '']
        if 'default' in f:
            bits.append('默认 %s' % json.dumps(f['default'], ensure_ascii=False))
        if f.get('range'):
            bits.append('范围 %s' % json.dumps(f['range'], ensure_ascii=False))
        if f.get('read_only'):
            bits.append('只读')
        title = f.get('title') or ''
        print('    %-22s %s%s' % (name, '  '.join(b for b in bits if b),
                                  ('   # %s' % title) if title and not title.startswith(('UI_', 'UGC_')) else ''))
    return 0


_TYPE_KINDS = (
    ('FLOAT', 'number'), ('INT', 'number'), ('VEC3', 'sequence'),
    ('COLOR', 'sequence'), ('STRING', 'string'),
)


def _kind_of(value_type):
    for token, kind in _TYPE_KINDS:
        if token in (value_type or ''):
            return kind
    return None


def _parse_value(raw):
    """命令行取值 → Python 值。

    先按 JSON 解析；再认 `1,1,1` 这种逗号分隔的数组写法（作者的 `--prop attachscale=1,1,1`
    习惯，知识库侧校验器也收这个形态）——**只在每一段都能解析成数字时才当数组**，
    否则原样当字符串，免得把含逗号的字符串值悄悄改了类型。
    """
    try:
        return json.loads(raw)
    except ValueError:
        pass
    parts = raw.split(',')
    if len(parts) > 1:
        nums = []
        for p in parts:
            p = p.strip()
            try:
                nums.append(int(p))
            except ValueError:
                try:
                    nums.append(float(p))
                except ValueError:
                    nums = None
                    break
        if nums is not None:
            return nums
    return raw


def cmd_check(pack, args):
    track = args.check
    errors, warns, notes = [], [], []
    t = pack['tracks'].get(track)
    if t is None:
        return _unknown(pack, track, '字段表')

    mode = t.get('frame_mode')
    if mode == 'not_supported':
        errors.append('%s 不支持关键帧（frame_mode=not_supported）' % track)
    if mode == 'span_required' and args.duration is None:
        errors.append('%s 的关键帧模式是 span_required，必须给 --duration' % track)

    limits = pack.get('limits') or {}
    for key, val in (('time', args.time), ('duration', args.duration)):
        if val is None:
            continue
        lo, hi = limits.get('MIN_' + key.upper()), limits.get('MAX_' + key.upper())
        if lo is not None and val < lo:
            errors.append('%s=%s 小于下限 %s' % (key, val, lo))
        if hi is not None and val > hi:
            errors.append('%s=%s 超过上限 %s' % (key, val, hi))

    fields = t.get('fields') or {}
    if not fields:
        notes.append('本包不含 %s 的字段表，字段名未校验' % track)
    for raw in args.prop or []:
        if '=' not in raw:
            errors.append('--prop 写法应为 name=value：%r' % raw)
            continue
        fname, _, value = raw.partition('=')
        fname = fname.strip()
        value = _parse_value(value.strip())
        if fname in RESOURCE_SIDE_FIELDS:
            notes.append('%s 的值域是 per-model 的，本脚本不校验——'
                         '用 query_sockets.py --id %s 核对' % (fname, value))
            continue
        spec = fields.get(fname)
        if spec is None and fields:
            errors.append('字段 %r 不在 %s 的字段表内；合法字段：%s'
                          % (fname, track, ' / '.join(sorted(fields))))
            continue
        kind = _kind_of(spec.get('value_type') if spec else None)
        if kind == 'number' and not isinstance(value, (int, float)):
            errors.append('%s 期望数值，收到 %r' % (fname, value))
        elif kind == 'string' and not isinstance(value, str):
            errors.append('%s 期望字符串，收到 %r' % (fname, value))
        elif kind == 'sequence' and not isinstance(value, (list, tuple)):
            errors.append('%s 期望数组（如 [1,1,1]），收到 %r' % (fname, value))
        rng = (spec or {}).get('range')
        if rng and isinstance(value, (int, float)) and not (rng[0] <= value <= rng[1]):
            errors.append('%s=%s 超出取值范围 %s' % (fname, value, rng))

    doc = {'track': track, 'frame_mode': mode,
           'ok': not errors, 'errors': errors, 'warnings': warns, 'notes': notes}
    if args.json:
        print(json.dumps(doc, ensure_ascii=False, indent=1))
        return 0 if not errors else 1
    print('校验 %s：%s' % (track, '通过' if not errors else '不通过'))
    for e in errors:
        print('  ✗ %s' % e)
    for w in warns:
        print('  ! %s' % w)
    for n in notes:
        print('  · %s' % n)
    print('  （本脚本只看字段名与取值形态；挂点与资源值域见文件头「不校验」一节）')
    return 0 if not errors else 1


def selftest():
    pack, path = load_pack()
    ok = True

    def chk(cond, msg):
        if not cond:
            print('  ✗ %s' % msg)
            return False
        return True

    print('数据包：%s' % path)
    print('  %s' % stamp(pack))
    root, top = _scene_root(pack)
    ok &= chk(root == 'SceneTrackRoot', '场景根应为 SceneTrackRoot')
    ok &= chk('CharacterFolder' in top and 'CameraFolder' in top,
              '场景根的可挂子树应含 CharacterFolder / CameraFolder')
    ok &= chk('Attach' in pack['tracks'], '缺 Attach（通用挂接）')
    # OGC 轨道在非 OGC 图上装不出来，包里必须没有它们——这条是实机翻车后加的防线
    ok &= chk('OgcSfxAttach' in (pack.get('unavailable') or {}),
              'OgcSfxAttach 应被列入 unavailable（OGC 轨道只在 OGC 内容注册后可用）')
    ok &= chk('OgcSfxAttach' not in pack['tracks'], 'OgcSfxAttach 不应出现在可用轨道里')
    ok &= chk('CharacterAnimation' in pack['parents'], '缺 CharacterAnimation 的父轨反查')
    ok &= chk('PlayerCharacter' in pack['children'].get('CharacterFolder', []),
              'CharacterFolder 应允许 PlayerCharacter')
    fields = pack['tracks']['Attach']['fields']
    ok &= chk('attachChildId' in fields and 'hardPointId' in fields,
              'Attach 字段表应含 attachChildId 与 hardPointId')
    ok &= chk(pack['tracks']['CharacterAnimation']['frame_mode'] == 'span_required',
              'CharacterAnimation 帧模式应为 span_required')
    # 类型名 ≠ 元类名的例外（MaterialParameter 的元类是 TMaterial）：
    # 帧模式若按类型名去查元类索引的表，这里会是空值。
    ok &= chk(pack['tracks'].get('MaterialParameter', {}).get('frame_mode') == 'not_supported',
              'MaterialParameter 的帧模式应为 not_supported（取自 schema，非元类名索引）')
    ok &= chk('Skin' in (pack.get('unavailable') or {}),
              'Skin 应被列入 unavailable（运行时无 SkinTrack 实现）')
    print('自测 %s' % ('通过' if ok else '不通过'))
    return 0 if ok else 1


def main():
    ap = argparse.ArgumentParser(add_help=True, description='轨道结构与关键帧字段查询（见文件头）')
    ap.add_argument('--list', action='store_true', help='建轨总览：根轨 → 各层可挂子轨')
    ap.add_argument('--children', metavar='PARENT', help='某父轨允许挂的子轨')
    ap.add_argument('--parents', metavar='TRACK', help='某类轨道能挂在谁下面')
    ap.add_argument('--track', metavar='TRACK', help='某类轨道的字段与帧模式')
    ap.add_argument('--check', metavar='TRACK', help='落帧前自检（配 --prop / --time / --duration）')
    ap.add_argument('--prop', action='append', help='字段=值，可重复')
    ap.add_argument('--time', type=float)
    ap.add_argument('--duration', type=float)
    ap.add_argument('--data', help='数据包路径（默认脚本同目录）')
    ap.add_argument('--json', action='store_true')
    ap.add_argument('--selftest', action='store_true')
    args = ap.parse_args()

    if args.selftest:
        return selftest()
    pack, _ = load_pack(args.data)

    if args.list:
        return cmd_list(pack, args)
    if args.children:
        return cmd_children(pack, args)
    if args.parents:
        return cmd_parents(pack, args)
    if args.track:
        return cmd_track(pack, args)
    if args.check:
        return cmd_check(pack, args)
    ap.print_help()
    return 2


if __name__ == '__main__':
    sys.exit(main())
