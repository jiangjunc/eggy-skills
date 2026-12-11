# EUI 预设 - 按钮图片

> ⚠️ 下表是图片资产的**数字 ID**。在代码中使用时必须包成协议 URI：`"official://image/{ID}"`（如 ID `10066` → `NormalImage = "official://image/10066"`）。

> 📐 **选型规则**:每个 ID 选用前请按 **Keyword Vocabulary** 4 维(visual-treatment / shape / color-family / suitable-bg)过滤,而非按"主题词"(科技/悬疑/默认/现代)选择 —— 主题词被降级为 `legacy-tag`,仅供历史参考,**实际选型以 4 维关键词为准**。
>
> 🚫 **失配条目**:本文件保留所有历史 ID(包括描述失配的),失配条目带 `> ⚠️ DEPRECATED for ...` 块,说明实际素材形态、原失配原因、建议复用场景、验证来源 —— 不删除是因为它们仍可在**正确的复用场景**下被使用。

**目录**

- Keyword Vocabulary(封闭词表,扩词需先入此表再用)
- 金色/蓝色 常规按钮
- 纯色按钮(原描述"纯色金/蓝",200x96)
- 风格主题按钮(200x96)
- 风格主题功能按钮
- 功能图标按钮
- 小图标 / 分类按钮
- 组合使用建议
- 暗色面板/调试面板的特殊指引

---

## Keyword Vocabulary(封闭词表,扩词需先入此表再用)

> 📌 选型时按 4 维过滤 ID。每条 ID 必须给出全部 4 维关键词,主题词(legacy-tag)可选附加。

### `visual-treatment`(视觉处理)
- `flat`:无高光、无金属感、纯色或淡阴影,IDE 风
- `metal-highlight`:有金属高光与描边反光,商城/付费货架风
- `cartoon-pill`:卡通胶囊,常带柔和渐变与圆润边角
- `outlined`:仅边框 + 透明/淡底,极简风
- `solid-fill`:实色填充,无渐变无高光
- `glass`:磨砂/半透,带模糊与浅高光

### `shape`(形状)
- `rectangle`:正经矩形,直角或微圆角
- `rounded-rectangle`:圆角矩形,角半径 4~16px
- `pill`:药丸,左右半圆
- `circle`:正圆
- `spindle`:纺锤(两头尖中间鼓),非常规按钮形
- `book-tab`:书签,一侧斜尾或缺口
- `capsule`:胶囊状(圆角更大,接近 pill 但更扁)

### `color-family`(色系)
- `gold`:金/黄色为主调
- `blue`:蓝/青为主调
- `green`:绿为主调
- `red`:红/粉为主调
- `neutral-light`:中性浅(白/浅灰)
- `neutral-dark`:中性深(深灰/深蓝灰)
- `multi`:多色或不可一概描述

### `suitable-bg`(适合背景)
- `dark-panel`:深色面板背景(`#0e121c` ~ `#222c42` 范围)
- `light-panel`:浅色面板背景
- `colored-panel`:彩色/带主题色的面板背景
- `transparent-overlay`:透明/玻璃叠加层

> 反向标签可选:`clashes-on:dark-panel`(在深色面板上视觉冲突)等。

---

## 金色/蓝色 常规按钮

### 样式1（274x122）

| 用途 | 金色 ID | 蓝色 ID |
|------|---------|---------|
| 常态/按下通用 | 10066 | 10067 |

> keywords (10066): metal-highlight, rounded-rectangle, gold, suitable-bg:light-panel, suitable-bg:colored-panel
> keywords (10067): metal-highlight, rounded-rectangle, blue, suitable-bg:light-panel, suitable-bg:colored-panel

### 样式2（300x118）—— 条纹

| 状态 | 金色 ID | 蓝色 ID |
|------|---------|---------|
| 常态 | 10045 | 10043 |
| 按下 | 10046 | 10044 |

> keywords (10045/10046): metal-highlight, rounded-rectangle, gold, suitable-bg:light-panel
> keywords (10043/10044): metal-highlight, rounded-rectangle, blue, suitable-bg:light-panel

### 样式3（252x82）—— 渐变

| 状态 | 金色 ID | 蓝色 ID |
|------|---------|---------|
| 常态 | 10049 | 10047 |
| 按下 | 10050 | 10048 |

> keywords (10049/10050): cartoon-pill, capsule, gold, suitable-bg:light-panel, suitable-bg:colored-panel
> keywords (10047/10048): cartoon-pill, capsule, blue, suitable-bg:light-panel, suitable-bg:colored-panel

### 样式4（110x69）—— 小型

| 状态 | 金色 ID | 蓝色 ID |
|------|---------|---------|
| 常态 | 10053 | 10051 |
| 按下 | 10054 | 10052 |

> keywords (10053/10054): metal-highlight, rounded-rectangle, gold, suitable-bg:light-panel
> keywords (10051/10052): metal-highlight, rounded-rectangle, blue, suitable-bg:light-panel

### 样式5（130x130）—— 圆形 ⭐

| 状态 | 金色 ID | 蓝色 ID |
|------|---------|---------|
| 常态 | 10059 | 10057 |
| 按下 | 10060 | 10058 |

> keywords (10059/10060): solid-fill, circle, gold, suitable-bg:dark-panel, suitable-bg:light-panel
> keywords (10057/10058): solid-fill, circle, blue, suitable-bg:dark-panel, suitable-bg:light-panel
>
> ✅ **GM 面板验证可用**:本系列在暗色面板上也能保持视觉协调(用作切换/状态按钮),已在 `styles/gm-panel-dark-bookmark/` 中应用。

### 样式6（182x182）—— 大圆

| 状态 | ID |
|------|-----|
| 常态 | 10055 |
| 按下 | 10056 |

> keywords (10055/10056): solid-fill, circle, neutral-light, suitable-bg:any

## 纯色按钮(原描述"纯色金/蓝",200x96)

| 状态 | 金色 ID | 蓝色 ID | 禁用 ID |
|------|---------|---------|---------|
| 常态 | 10098 | 10099 | 10100 |

> keywords (10098): cartoon-pill, spindle, gold, suitable-bg:light-panel, clashes-on:dark-panel
> keywords (10099): cartoon-pill, spindle, blue, suitable-bg:light-panel, clashes-on:dark-panel
> keywords (10100): cartoon-pill, spindle, neutral-light, suitable-bg:light-panel
>
> ⚠️ **DEPRECATED for "纯色"语义** (verified 2026-05-13)
> - **Verified actual look**: `home/btn_yellow03_s.png` 系列,实际为**金/蓝色卡通胶囊,两头微尖**(spindle),并非"纯色"
> - **Why deprecated for original use**: 描述为"纯色",在暗色面板上使用时被发现是带饱和度的卡通胶囊,与"中性纯色"语义不符
> - **Suggested re-use context**: 亮色场景的卡通主 CTA 按钮(成就/活动/奖励等)
> - **Verification source**: `editor_icon.py:103/104/105` + GM 面板试玩截图(见 `styles/gm-panel-dark-bookmark/notes.md`)

## 风格主题按钮(200x96)

> ⚠️ 整组实证为 `editor_bag/bag_skin_*` 系金属胶囊家族,**与"悬疑/科技"主题词无对应关系**。

| 风格 | 确认 ID | 取消 ID | 禁用 ID | legacy-tag |
|------|---------|---------|---------|-----|
| (实为 bag_skin_3) | 10101 | 10102 | 10103 | "悬疑" |
| (实为 bag_skin_4) | 10104 | 10105 | 10106 | "科技" |

### 详细 keywords 与 deprecated

> keywords (10101/10102/10103): metal-highlight, capsule, multi (gold/blue), suitable-bg:light-panel, clashes-on:dark-panel
>
> ⚠️ **DEPRECATED for "悬疑主题"语义** (verified 2026-05-13)
> - **Verified actual look**: `editor_bag/bag_skin_3/btn_*03_s.png` 系列,蓝/金卡通金属胶囊,与 10104/10105 同家族不同皮肤
> - **Why deprecated for original use**: 与 10104/10105 同源,推断同样是商城皮肤胶囊,非"悬疑暗色"
> - **Suggested re-use context**: 亮色背包/商店 UI 的主 CTA
> - **Verification source**: `editor_icon.py:107/108` + 推断自 10104/10105 同源族实证

> keywords (10104/10105/10106): metal-highlight, capsule, multi (gold/blue), suitable-bg:light-panel, clashes-on:dark-panel
>
> ⚠️ **DEPRECATED for "科技主题"语义** (verified 2026-05-13)
> - **Verified actual look**: `editor_bag/bag_skin_4/btn_yellow03_s.png` 与 `btn_blue03_s.png`,**金/蓝色金属胶囊**,带反光高光,**两头微尖**
> - **Why deprecated for original use**: 描述为"科技-暗色调试风",实际是**亮色商城金属皮肤**,在暗色面板上视觉违和(GM 面板 v1 试玩验证)
> - **Suggested re-use context**: 亮色商店/活动/付费货架的主 CTA(金 = primary、蓝 = secondary)
> - **Verification source**: `editor_icon.py:109/110/111` + GM 面板 v1 试玩截图(见 `styles/gm-panel-dark-bookmark/notes.md` v1 段)

## 风格主题功能按钮

> ⚠️ 关闭/删除/加号/减号的**形态描述基本准确**,但"默认/现代/悬疑/科技"主题词与底图皮肤无明确对应,降级为 legacy-tag。

| 功能 | legacy-tag:默认(100x100) | legacy-tag:现代(100x100) | legacy-tag:悬疑(100x100) | legacy-tag:科技(100x100) |
|------|:---:|:---:|:---:|:---:|
| 关闭 | 10107 | 10108 | 10109 | 10110 |
| 删除 | 10111 | 10112 | 10113 | 10114 |

| 功能 | legacy-tag:默认(88x88) | legacy-tag:现代(88x88) | legacy-tag:悬疑(88x88) | legacy-tag:科技(88x88) |
|------|:---:|:---:|:---:|:---:|
| 加号 | 10115 | 10116 | 10117 | 10118 |
| 减号 | 10119 | 10120 | 10121 | 10122 |

> keywords (10107~10110 关闭系): outlined, circle, multi, suitable-bg:any
> keywords (10111~10114 删除系): solid-fill, circle, red, suitable-bg:any
> keywords (10115~10118 加号系): solid-fill, circle, green, suitable-bg:any
> keywords (10119~10122 减号系): solid-fill, circle, red, suitable-bg:any
>
> ✅ **GM 面板验证可用**:`10110` 在暗色面板上的关闭按钮使用 ok(蓝圆 X 形态对、不冲突),但建议**优先用纯色块按钮自造 ×**以保持整体风格统一(见 `styles/gm-panel-dark-bookmark/`)。

## 功能图标按钮

| 功能 | 常态 | 按下 | 禁用 | 尺寸 |
|------|------|------|------|------|
| 减号 | 10000 | 10001 | 10002 | 96x88 |
| 加号 | 10003 | 10004 | 10005 | 96x88 |
| 增加 | 10006 | 10007 | — | 96x88 |
| 搜索 | 10008 | 10009 | 10010 | 76x76 |
| 关闭 | 10011 | 10012 | — | 105x85 |
| 好友 | 10013 | 10014 | — | 73x75 |
| 好友 | 10015 | 10016 | — | 73x75 |
| 房间 | 10017 | 10018 | 10019 | 73x75 |
| 分享 | 10020 | 10021 | 10022 | 73x75 |
| 消息 | 10023 | 10024 | 10025 | 73x75 |
| 组队 | 10026 | 10027 | 10028 | 73x75 |
| 警报 | 10029 | 10030 | — | 83x83 |
| 保存 | 10031 | 10032 | — | 86x90 |
| 蛋仔 | 10033 | 10034 | — | 86x90 |
| 蛋仔 | 10035 | 10036 | — | 86x90 |
| 删除 | 10037 | 10038 | — | 86x90 |
| 刷新 | 10039 | 10040 | — | 86x90 |
| 问号 | 10041 | 10042 | — | 50x50 |

> keywords (本组全系): cartoon-pill, multi, suitable-bg:any
> 📌 功能图标类描述准确性高(语义即外观),可放心选用。

## 小图标 / 分类按钮

| ID | 名称 | 尺寸 |
|----|------|------|
| 10068 | 收藏 | 30x29 |
| 10069 | 删除 | 26x26 |
| 10070 | 返回 | 36x28 |
| 10071 | 继续 | 45x30 |
| 16345 | 左侧分类蓝色按钮 | 290x132 |
| 16346 | 左侧分类金色按钮 | 290x132 |
| 17013 | 蓝色半透圆形 | 88x88 |
| 17014 | 关闭 | 88x88 |

> keywords (10068~10071): cartoon-pill, multi, suitable-bg:any
> keywords (16345/16346): cartoon-pill, book-tab, blue/gold, suitable-bg:colored-panel
> keywords (17013): glass, circle, blue, suitable-bg:any
> keywords (17014): outlined, circle, neutral-dark, suitable-bg:any

## 组合使用建议

| 场景 | 确认(NormalImage) | 取消(NormalImage) |
|------|:-:|:-:|
| 通用弹窗(274x122) | 10066 | 10067 |
| 条纹风格(300x118) | 10045 | 10043 |
| 渐变风格(252x82) | 10049 | 10047 |
| 小型按钮(110x69) | 10053 | 10051 |
| 圆形按钮(130x130) | 10059 | 10057 |
| 紧凑空间(200x96) | ⚠️ 见 deprecated 块 | ⚠️ 见 deprecated 块 |
| 悬疑主题(200x96) | ⚠️ 见 deprecated 块 | ⚠️ 见 deprecated 块 |
| 科技主题(200x96) | ⚠️ 见 deprecated 块 | ⚠️ 见 deprecated 块 |
| **暗色面板(任意尺寸)** | **不用图按钮,见 `styles/gm-panel-dark-bookmark/`** | 同上 |

---

## 暗色面板/调试面板的特殊指引

> ⚠️ **本文件中所有 `metal-highlight` 与 `cartoon-pill` 类按钮在 `dark-panel` 上都会视觉违和**(已在 GM 面板 v1~v2 试玩验证)。

针对暗色面板/调试面板/工具面板需求,**推荐路径**:

1. **不要选图按钮** —— 本文件目前没有"原生暗色 + 中性灰"的图按钮素材
2. **采用色块自造按钮模式**(`EUIImage` + `Color = Color.New(...)` + `TouchEnabled` + `OnClicked`)
3. **完整可复用骨架**见 `styles/gm-panel-dark-bookmark/STYLE-table.lua`(含 `_createColorBtn` 工具函数与 STYLE 表)
4. **流程**:走 `workflows/html-preview-flow.md` 的 HTML 预览先行流程,与用户对齐视觉后再翻译为 Lua
5. **染色选型**:纯色色块按钮用 `EUIImage` 自造；给现有按钮图染色用 `EUIButton` 三态字段 `ButtonNormalColor`/`ButtonPressColor`/`ButtonDisableColor`（见 `api/api-button.md`）
