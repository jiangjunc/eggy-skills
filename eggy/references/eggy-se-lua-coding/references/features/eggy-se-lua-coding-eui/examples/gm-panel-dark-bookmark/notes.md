# GM 面板暗色书签风样例 — 设计笔记

> 本目录是一份「实证产物」:HumanController 调试用 GM 面板,暗底 + 卡片化 + 书签 Tab。
> 用户在 4 轮迭代后接受了视觉效果,我们把它沉淀为可复用的最小骨架。

---

## 📂 目录内容

| 文件 | 用途 | 怎么打开 |
|---|---|---|
| `mock.html` | 视觉源稿(单文件,无外部依赖) | **双击文件,浏览器自动打开**(Chrome/Edge 都行) |
| `STYLE-table.lua` | 把 mock.html 的样式翻译成 Lua 的最小骨架 | 文本编辑器打开,按需 copy 三个工具函数 + STYLE 表 |
| `notes.md` | 本文件,讲清楚 mock 与 lua 的对应、iteration 经过 | 文本编辑器或 markdown 预览 |

---

## 🥚 小白指南:不懂 HTML 怎么用?

**不需要懂 HTML**。`mock.html` 是单文件,**双击它**,系统就用浏览器打开,你能直接看到这个面板长什么样。

- ✅ 想换颜色:在浏览器里按 **F12** 打开开发者工具,找到顶部 `:root { --panel-bg: #0e121c; ... }`,改 `--panel-bg` 后面的颜色值,页面会立刻刷新预览。
- ✅ 想知道这是不是你想要的样式:看一眼如果觉得 OK,直接告诉 AI「按 mock.html 的样式落地」即可。
- ✅ 不想看 HTML?也可以让 AI 截图描述给你听。

---

## 🧪 Iteration 史(4 轮迭代 → 接受版)

### v1:首版 HTML 草稿

- **AI 行为**:基于用户的「暗色书签风 + 卡片化 + 不要白色刺眼」需求,直接输出 mock.html。
- **结果**:用户接受 v1 视觉,确认「方向对」。

### v2:首次落 STYLE(白底糊)

- **问题**:Lua 落地后整体偏亮,卡片与背景区分不开,看着糊。
- **根因**:首版 STYLE 颜色搬的是 v1 HTML 的"中等亮度"调色板,没考虑 EUI 渲染叠加游戏黑底后整体会被"提亮 1~2 档"。
- **修复**:整体压暗 2 档,加大卡片底与内容区的明度差(`CARD_BG_COLOR` 比 `CONTENT_BG_COLOR` 暗 2 档),让卡片"浮"出来。

### v3:整体压暗 OK,但按钮仍白

- **问题**:背景、卡片都暗下去了,但按钮颜色仍然是亮白(肉眼可见非常突兀)。
- **根因**:`_euiManager:CreateButton(..., { Color = ... })` 中传的 `Color` 字段被静默忽略 —— EUIButton **不支持** SetColor。
- **修复**:**模式切换** —— 所有需要染色的按钮一律用 `EUIImage + TouchEnabled + OnClicked` 替代 EUIButton。封装为 `_createColorBtn` 工具函数。

### v4:接受版 — 色块按钮 + 文字色语义

- **改动**:
  1. 所有按钮走 `_createColorBtn`(EUIImage 模式),底色统一深色 (`BTN_BG_COLOR`)
  2. 按钮文字色按动作语义切换:`+N` 用绿(POS)、`-N` 用红(NEG)、「切换」用蓝(TOGGLE)、其他用中性灰白(NORMAL)
  3. 启发式由 `_inferBtnTextColor(text, type)` 自动推断,业务方在 `spec.buttons` 上加 `type='pos'/'neg'/'toggle'/'normal'` 可显式覆盖
- **结果**:用户接受。这个状态被沉淀到 `STYLE-table.lua`。

### 教训沉淀

| 教训 | 落地位置 |
|---|---|
| EUIButton 不支持 SetColor | `references/api/eui-fact-check.md` 首批 4 条之一 |
| 染色按钮要用 EUIImage 模式 | `references/api/api-image.md` 顶部「已验证可用模式」段 |
| 视觉风险类需求要先 HTML 预览 | `references/workflows/html-preview-flow.md`(本次 change 新增) |
| 按钮选型决策树 | `references/api/api-cheatsheet.md` 新增段落 |

---

## 🔧 如何复用本样例

### Step 1:看 mock.html,改颜色

打开 `mock.html`,在浏览器开发者工具里改 `:root` 中的 CSS 变量,直到颜色满意。

### Step 2:按下表把 CSS 变量映射到 STYLE 键

| mock.html `:root` 变量 | STYLE-table.lua 中的键 | 含义 |
|---|---|---|
| `--panel-bg` | `PANEL_COLOR` | 主面板底 |
| `--title-bg` | `TITLE_BG_COLOR` | 顶部飘带 |
| `--title-pill` | `TITLE_PILL_COLOR` | 标题胶囊 |
| `--tab-deep` | `TAB_BG_DEEP_COLOR` | 未选中 Tab |
| `--tab-rise` | `TAB_BG_RISE_COLOR` | 选中 Tab + 内容区 |
| `--card-bg` | `CARD_BG_COLOR` | 卡片底 |
| `--btn-bg` | `BTN_BG_COLOR` | 按钮底 |
| `--text-title` | `TITLE_COLOR` | 主文字 |
| `--text-value` | `ITEM_VALUE_COLOR` | 属性值 |
| `--text-pos` | `BTN_TEXT_POS` | 正向 (+N) 文字 |
| `--text-neg` | `BTN_TEXT_NEG` | 负向 (-N) 文字 |
| `--text-toggle` | `BTN_TEXT_TOGGLE` | 切换/状态 文字 |

> 命名约定:CSS 变量用 kebab-case (`--panel-bg`),STYLE 键用 SCREAMING_SNAKE (`PANEL_COLOR`)。
> 颜色值在 CSS 里是 `#0e121c`,在 Lua 里是 `Color.New(14, 18, 28, 255)`(十六进制 → 十进制 + alpha)。

### Step 3:Copy 三个工具函数 + STYLE 表到你的代码

直接 copy `STYLE-table.lua` 的整个文件内容,改掉 `local GmPanel = {}` 和 `return GmPanel`,粘到你的 UI 模块即可。

### Step 4:用 `_createActionBtn` 构造业务按钮

```lua
-- 文字以 "+" 开头,自动选 POS 绿色
_createActionBtn(parent, 100, 50, 64, 32, "+4", function() Speed:Add(4) end)

-- 文字以 "-" 开头,自动选 NEG 红色
_createActionBtn(parent, 200, 50, 64, 32, "-4", function() Speed:Add(-4) end)

-- 文字含「切换」,自动选 TOGGLE 蓝色
_createActionBtn(parent, 300, 50, 80, 32, "切换", function() Toggle() end)

-- 显式 type 覆盖启发式
_createActionBtn(parent, 400, 50, 80, 32, "重置", function() Reset() end, "neg")
```

---

## ⚠️ 已知限制(本样例不能解决的)

1. **真·圆角**:11017 是纯方块,`StretchArea` 只是九宫拉伸不变形,不能做真圆角。需要圆角必须用专门的圆角资产(如 `10010` 系)或者接受方块。
2. **真·阴影**:EUI 不支持 `box-shadow`。mock.html 里若有阴影,Lua 落地时只能舍弃。
3. **真·渐变**:EUI 不支持 `linear-gradient`。需要渐变得用 PNG 资产。
4. **悬停态**:`STYLE.BTN_BG_HOVER_COLOR` 在桌面端没用(EUI 是触摸事件模型),只在按下瞬间临时切换可见。

这些限制会在 AI 把 HTML 翻译为 Lua 时,以 `-- ⚠️ approximation:原 HTML 用了 box-shadow,EUI 不支持,降级为 ...` 注释的形式标出。详见 `references/workflows/html-preview-flow.md` 的「HTML→Lua 翻译规则」段。
