# 剧情动画编辑（资源定位与落库）

## 适用场景

作者提出剧情动画需求（"让精英蓄力时身上冒紫光、出招瞬间换成打击特效"），需要把
自然语言翻成**轨道关键帧的落库值**。翻转分两段，性质不同：

| 段 | 作用 | 性质 |
|---|---|---|
| 桥1 语义检索 | 自然语言 → 候选资源 | 概率性：找候选、可近似 |
| 桥2 形态转换 | (候选资源, 轨道上下文) → 关键帧落库值 | 确定性：**值必须精确，不得近似** |

**落库值必须能追溯到权威源**；检索（含云端数据集）只承担"找到候选"：**锚点即键**，
挂点下标另查（见下），召回文本里的其他数字一律不得当值——照抄会产生"检索结果与权威源
不一致"的双源问题。

## 查候选："蓄力""紫光""宝箱" → 一条带锚点的资源行

五类资源（动作 / 特效 / 模型 / 皮肤 / **演员预设**）已上传云端《蛋仔组件信息》分类，走通用检索：

```bash
$CLI docs search "<作者原话>" --docset fs-component --json
# → 命中行形如：
#   资源类型: 动作 名称: 双刀-跳劈技能-循环蓄力 别名: … 资源标识: yj_sd_xuli_loop key: [anim=20683]
#   资源类型: 特效 名称: 宝箱开启1 别名: 开启 宝箱 资源标识: effect/common/eff_treasure_chest_open_v01.sfx key: [eid=14]
#   资源类型: 模型 名称: 扇叶门_半圆扇叶 … key: [model=…]
#   资源类型: 皮肤 名称: 主城_春节宝箱怪 … key: [skin=1405158_40…]
```

> 下文命令以**本技能目录**为工作目录书写（工具在 `scripts/` 下，脚本自动找同目录的数据包；
> 路径不对时用 `--data <包路径>` 显式指定）。

| 锚点 | 落库时当什么用 |
|---|---|
| `[anim=X]` | 动作轨的 `id = X` |
| `[eid=X]` | 特效轨的 `attachChildId = X` |
| `[model=X]` | 资源标识：**查挂点、查可用动作、读材质**都用它；**不能填进演员轨** |
| `[preset=X]` | **演员轨 / 组件轨的 `id = X`**——"谁在场上"只认它 |
| `[skin=X]` | 作者实际可选的那一层（摆放时选的是皮肤，不是模型资产） |

**"谁在场上"与"它长什么样"是两套 id**：`[preset=…]` 决定能不能落进轨道，
`[model=…]` 决定挂点、材质、动作这些资源属性。作者说"精英"时两样都要——
先按 preset 把演员建出来，再用它的模型查挂点。

**模型这一步不能跳**：作者说"精英耀星""大剑""宝箱"时，先落到模型或皮肤，
后面查挂点、查可用动作才有入参。

召回行只给候选，不给落库形态——落库形态见下节。

## 资源 → 轨道 → 关键帧

| 作者说的 | 轨道（类型名） | 关键帧要点 |
|---|---|---|
| 播个动作 | `CharacterAnimation`（角色）/ `CreatureAnimation`（蛋仔） | `id` = `[anim=…]` 锚点值；`playSpeed` |
| 挂个特效 / 挂个东西 | `Attach`（通用挂接） | `attachChildId` = `[eid=…]` 锚点值；`hardPointId` 见挂点一节；`attachscale` |
| 调材质参数 | `MaterialParameter` 的子轨 | 见下 |
| 播个音效 | `Sound2D` | `id`、`playSpeed` |
| 震个屏 | `ScreenShake` | `shakeType` / `shakeMaxAmplitude` / `curveId` |

### 挂接轨 `Attach`

`attachChildId` 收**单位 / 装饰 / 触发 / 装备 / 组 / 特效 / 生物 / 自定义模型**八类，
挂点、位置、旋转、缩放都齐。

特效的 `attachChildId` 有**双形态**：预设 eid（整数，即锚点值）或相对资源根的文件路径
（字符串，`.efx`/`.sfx`）——**默认用锚点给的 eid**，路径形态只在拿不到 eid 时用。
不要自己写 `effect_type` / 颜色 / 循环那几项：字段表里没有的键一律别写。

### 材质参数

`MaterialParameter` 是**虚拟轨**（帧模式 `not_supported`）：值不落在它身上，落在它的
子轨（粗糙度 / 金属度 / 自定义材质变量 / 贴花…）上。而**参数 key 由材质实例动态生成**
（工程名如 `Power`、`RimStrength`），技能侧没有这份目录：**问作者要参数名，或按材质图
（mtg）读**，不要拿"发光""描边"直接猜一个 key。

字段的完整清单、默认值与取值范围一律用 `query_tracks.py --track <类型>` 查，不要照记忆写。

## 挂点：hardPointId 的两条铁律

`hardPointId` 是 **"该模型挂点序列的下标"**，取值形如 0、549、550……：

1. **per-model**：同一个挂点名（如 `ugc_hand_r`）在不同模型的下标不同，
   **下标不得跨模型搬运**；每换一个模型都要重新查。
2. **过期是静默错值**：挂点序列随资源版本重生成。用旧值不会报错——落帧成功、
   运行时表现错误，且没有校验能抓住"挂错部位"。

配套语义：`-1` = 不挂接（合法值）；数据两侧不一致的条目（conflict）未裁决，
落值前须运行时 `get_socket_name(i)` 确认。

## 查询流程："挂在右手上" → 一个确切的下标

本技能自带查询脚本与数据包：`scripts/query_sockets.py` + `scripts/montage_sockets_pack.json.gz`
（全部模型的挂点序列、模型名桥接、方位词表；脚本自动找同目录数据包）。

```bash
# 1. 查该模型的挂点，并按部位词匹配（模型可给 key / uid / .gim 路径 / 显示名）
python scripts/query_sockets.py 9000094 --part 右手

#    输出（节选）：
#    550  ugc_hand_r   [方位命中 右，部位命中 hand]
#    265  r_weapon     [方位命中 右]
#    ……候选按证据强度排序（方位+部位双命中 > 词表 > 名字词素 > 仅部位词素）

# 2. 反查确认（某个值对应哪个挂点；越界会直接报错——落帧前的挂点校验就靠它）
python scripts/query_sockets.py 9000094 --id 550     # → ugc_hand_r（右）

# 3. 机器可读（供编排消费）
python scripts/query_sockets.py 9000094 --part 右手 --json
```

**候选列表不是答案**。两种情形必须回头问作者、不得外推：

- **命中多条**：把候选连同方位证据给作者挑（"右手"可能指手部挂点、也可能指右手武器位）；
- **一条不中**：挂点名无语义（`c01`、`Socket_char1`）时离线没有判据——列全部挂点
  （`--all`）请作者指定，**猜错的代价不可逆**（错误值静默生效）。

单挂点模型无需方位区分：只有一个合法值，直接说明"该模型仅 1 个挂点"。

⚠️ **数据包是发布快照**：内含生成时间与资源版本戳（`--json` 可见）。对不上当前
资源版本时，以编辑器运行时的 `get_socket_name(i)` 为准；查询工具的输出也始终提示该版本。

## 建轨："这条轨能挂在谁下面、该给什么字段"

本技能自带 `scripts/query_tracks.py` + `scripts/montage_tracks_pack.json.gz`：轨道父子兼容、
关键帧模式（`point` / `span_required` / `not_supported`）与关键帧字段表。数据来自
编辑器在线 dump 的轨道结构与源码提取的字段表，**再按本图上能建起来的类型过滤**
（包里 `unavailable` 段列出被排除的类型与原因），合成一个发布快照。

```bash
python scripts/query_tracks.py --list                     # 场景轨的根 → 各层可挂子轨
python scripts/query_tracks.py --children PlayerCharacter # 一个角色下能挂什么（动作/特效/材质…）
python scripts/query_tracks.py --track Attach             # 该类轨道的字段、默认值与取值范围
python scripts/query_tracks.py --parents Attach           # 挂接轨能挂在谁下面
```

两个硬约束：

- **类型名不带 `T` 前缀**：包内与 `add_eggimon_track` 收的都是 `Attach`，
  不是产物里那种类名 `TAttach`。
- **帧模式决定要不要 `duration`**：`span_required` 必须给、`point` 不给、
  `not_supported` 压根不能建帧。

字段表只覆盖与剧情动画落帧相关的那几类轨道；其余轨道用 `--track` 只能查到帧模式与
父子关系——**查不到字段表不等于这条轨不能用**。

调用形式（底层接口是 `INTERNAL`，不在 `api list-editor` 的公开清单里，但可直接调用）：

```bash
# 1. 读父轨 uuid（返回里带 uuid / type / name）
$CLI exec --platform editor "return EditorAPI.get_eggimon_tracks_by_name('.*', true)"
# 2. 建轨：类型名 + 父轨 uuid
$CLI exec --platform editor "return EditorAPI.add_eggimon_track('Attach', '<父轨 uuid>')"
# 3. 落帧：span_required 的模式必须给 duration；properties 是字段表里的键
$CLI exec --platform editor "return EditorAPI.add_eggimon_track_frame('<新轨 uuid>', 1.0, 2.0, {attachChildId = 21407, hardPointId = 550, attachscale = {1.0, 1.0, 1.0}})"
```

在编辑器里直接操作时先 `EditorAPI.enter_eggimon_editor()`——**没进剧情动画编辑模式时
轨道接口返回空**，那不是"没有轨道"。

### 建轨要带属性——不带会产出残缺轨

`add_eggimon_track(type, parent)` **只给类型和父轨是不够的**：编辑器不补默认值，
产出的是半成品轨道，在编辑器里点它会直接崩。

| 属性 | 不给的后果 | 取值 |
|---|---|---|
| `name` | 树里显示成字面量 `{name}` | 作者看得懂的名字 |
| `control_type` | **点它 → `KeyError: 'control_type'`**（巡检面板直取这个键） | `1` = 从预设里选（默认）／`2` = 绑定场景里已有的单位 |
| `id` | 落到默认演员，不是你要的那个 | **演员预设 key**——见下，**不是模型 key** |

**`id` 要的是预设 key，模型 key 填进去是错的 id 空间。** 两者互不相通：模型目录里
12760 条，而带演员预设的只有 899 个——**多数模型根本当不了演员**。填错的表现是
编辑器解析到别处（实测：显示成"组件组"、创建不出来），且**不报错**。

```bash
# 1. 按作者的说法检索，取回带 [preset=…] 的那一行（不是 [model=…]）
$CLI docs search "精英" --docset fs-component --json
# 2. 用它的 preset key 建演员轨
$CLI exec --platform editor "return EditorAPI.add_eggimon_track('Character', '<演员文件夹 uuid>', '精英', {control_type = 1, id = <preset key>})"
```

检索不到预设时，**如实告诉作者"这个对象当不了演员"**，不要拿模型 key 硬填、也不要
拿别的模型凑数。模型的反查表在 `actor_presets.json` 的 `by_model` 段（模型 → 可用预设）。

演员轨的其它外观项（蛋壳 / 时装 / 脸 / 染色）是可选属性，不给就用默认蛋仔。

挂接类轨（`Attach`）没有模型外观，实测只给类型与父轨即可建出完整轨道。

⚠️ **残缺轨删掉重建，别原地修**：补属性（`update_eggimon_track_properties`）能成功，
但接着改名会让编辑器卡死（实测一次，未能复现）——不值得为一条轨冒这个险。

## 落帧前校验（必过）

```bash
# 挂点值域：反查越界会报错并退出非零码
python scripts/query_sockets.py 9000094 --id 550      # 合法 → 报出挂点名；越界 → 报错拦下

# 轨道能不能建 + 字段名与取值形态：帧模式、字段是否合法、数值是否超范围、时间是否超限
python scripts/query_tracks.py --check Attach --time 1.0 --duration 2.0 \
    --prop attachChildId=21407 --prop hardPointId=550 --prop attachscale=1,1,1
```

`query_tracks.py --check` **只看轨道可用性与字段形态**：它不校验挂点值域（那是 per-model
的，走 `query_sockets.py`），也不校验动作 id / 特效 eid 是否真实存在（那由检索侧承担）。
两条都过不等于能写对，只等于"形态上没写错"。

## 能力边界

- **非角色模型播动作、换肤、换材质暂无可用轨道**：宝箱、道具这类"非角色模型播动作"，
  以及 `Skin` / `MaterialReplace`，当前构建里没有能建起来的轨道类型——这几类先别承诺。
- **资源存在性不校验**：动作 id / 特效 eid 是否真实存在，本技能侧没有值域表可查——
  它们由检索侧（云端数据集）承担，取锚点值即取自已存在的资源。
  `query_tracks.py --check` 与 `query_sockets.py --id` 都**不覆盖**这一项。
- **"这个对象能播哪些动作"暂无通路**：模型→可播动作的路由维度已固化，但只服务选择面板，
  助手侧读不到；目前只能按名字搜动作，不能按对象列动作。
- **数据包都是发布快照**：挂点序列随资源版本重生成（过期是静默错值），轨道结构随编辑器
  版本变化。包内自述生成时间与版本戳；对不上当前环境时以编辑器运行时的结果为准。
