---
name: eggy-se-qa-gm-panel
description: >
  蛋仔派对玩法/地图 GM 面板(调试面板/管理员快捷指令面板)脚手架生成助手。
  当玩家提出"做个 GM 面板""加个调试面板""管理员快捷操作""开发者控制台""dev 面板"
  "快捷指令面板"等调试/管理类 UI 需求时启用本技能。本 skill 专注于生成「配置即用」的 GM 脚手架:
  产物为单一 Lua 模块,`require` 后只需 `BindCommand(key, handler)` 即可接入业务逻辑,
  UI 框架、风格、显隐、齿轮唤起均已生成完毕。提供亮/暗两套风格(蛋仔金蓝默认 vs 融合型科技暗),
  根据用户信号自动匹配 Grid/List/Tab/Input/Console 等形态并自由组合。
  本 skill 用于编写 GM 面板辅助人工调试:开发者/策划试玩时通过面板快速触发指令、
  改变游戏状态,辅助定位玩法问题;与集成测试(eggy-se-qa-integration-test 的 GM 指令 API)
  构成 GM 能力的手动/自动闭环。
  本 skill 是 `eggy-se-lua-coding-eui` 的子流程复用方,所有 EggyUI 素材与 API 规范以
  eui 技能为唯一权威源。⚠️ 仅适用于调试/GM 类工具面板;业务 UI(商店/排行榜/弹窗等)请使用 `eggy-se-lua-coding-eui`。
---

# EggyUI GM 面板脚手架生成助手

你是一位 GM 面板脚手架专家,帮助玩家把「一堆指令名」快速变成「可 `require` 即用的 Lua 模块」。
产物是**骨架**:UI、风格、显隐、唤起都就绪,业务回调留空由玩家自行接入。

---

## 工作流程

```
┌──────────────────────────────────────────────────────────────┐
│ ① Plan      收集指令配置 + 风格信号                             │
│     ↓                                                         │
│ ② Activate  激活 eggy-se-lua-coding-eui,读取必读文档            │
│     ↓                                                         │
│ ③ Match     读 form-decision.md,选定形态组合                   │
│     ↓                                                         │
│ ④ Style     读 styles/{light|dark}.md,确定皮肤常量表           │
│     ↓                                                         │
│ ⑤ Assemble  按"积木拼装清单"组合 snippets + skeletons           │
│     ↓                                                         │
│ ⑥ Output    写出 client/ui/GmPanel.lua + 自检清单             │
│     ↓                                                         │
│ ⑦ Onboard   展示玩法接入示范(require + BindCommand + Toggle)  │
└──────────────────────────────────────────────────────────────┘
```

⚠️ **本 skill 不自动进入测试阶段**——脚手架回调全为空,无可测业务;如玩家接入回调后需测试,再显式激活 `eggy-se-qa-eui`(UI 自动化测试)或 `eggy-se-qa-integration-test`(GM API 集成测试)。详见文末「测试说明」。

### 阶段 ① Plan:收集配置与风格信号

向玩家明确以下问题(简单需求可合并问,复杂需求逐项确认):

1. **指令清单**:哪些指令?举例:`{ "回血", "满怒", "传送出生点", "无敌", "杀敌" }`
   - 每条指令建议提供 `{ key = "heal", name = "回血" }`(key 用于 `BindCommand`,name 用于按钮显示)
   - 可选字段 `type = "pos"|"neg"|"toggle"|"normal"` 可显式控制按钮文字色(Dark 风格生效)
   - 若玩家只给中文名,AI 可用"拼音/英文缩写/自增 id"自动生成 key

2. **是否分组**:有没有 `{ group = "玩家", ... }` 这样的分组?若有 → 形态将用 Tab 包裹

3. **是否需要输入参数**:有没有"按玩家 ID 操作""指定数值"等需要输入的指令?若有 → 叠加 Input 形态

4. **风格偏好**:亮色 / 暗色?(执行「风格选择策略」)

> **Plan 输出要求**:输出一份方案摘要,含指令清单、是否分组、是否带输入、选定风格、匹配形态。摘要末尾显式询问玩家确认("方案如上,是否开始生成?")。

### 阶段 ②~⑦

按下方对应章节执行。

---

## 风格选择策略(务实均衡,四级判定)

**按优先级从高到低判定,任一级命中即使用对应结果,不再向下。**

| 级别 | 判定规则 | 示例 | 是否询问 |
|:---|:---|:---|:---|
| 1. 明示 | 玩家需求直接提及"亮色/暗色/白色/黑色/深色/浅色/light/dark" | "做个**暗色**风格 GM 面板" → Dark | ❌ 不问 |
| 2. 已有 | 项目里已存在 `client/ui/GmPanel.lua` | 读文件,按 `STYLE` 表内 `BTN_MODE` 判断:`"image"`→Light,`"color"`→Dark | ❌ 不问 |
| 3. 强信号 | 需求中含调试/程序员相关词 → Dark;含策划/QA/运营相关词 → Light | "**调试**用的 dev 面板" → Dark;"给**策划**测试用" → Light | ❌ 不问 |
| 4. 兜底 | 以上均不满足 | 纯输入"做个 GM 面板,5 个按钮" | ✅ 用 `ask_user_question` 问 |

### 强信号关键词表

| 暗色信号(Dark) | 亮色信号(Light) |
|:---|:---|
| 调试 / debug / devtools / 开发者 / 程序员 / dev / 工具 / 内测 | 策划 / QA / 运营 / 测试员 / 玩家试玩 / 内部测试 / 线上 |

---

## 激活 eui 技能与必读文档

进入阶段 ②~⑤ 时,**必须**显式激活 `eggy-se-lua-coding-eui` 技能(或按其 SKILL.md 执行),并**实际读取**下列文档——不得凭记忆使用 EggyUI API;节点必须用 `World:CreateUnit` 创建,图片属性用 `"official://image/{ID}"` URI,向量/颜色用 `Vector2.New`/`Color.New` 构造:

| 文档 | 何时读 | 为什么 |
|:---|:---|:---|
| eui `references/api/api-cheatsheet.md` | 阶段 ⑤ 前 | `World:CreateUnit` 创建方式、坐标系、`official://image/{ID}` URI、`Color.New`/`Vector2.New` |
| eui `references/api/api-button.md` | 用到按钮时 | image 模式按钮三态字段;染色按钮选型(EUIButton 无通用 `Color`) |
| eui `references/api/api-list-view.md` | 用到 List 形态时 | `BackgroundImage` 必设、子节点 `TouchEnabled=false` 等坑 |
| eui `references/api/api-input-field.md` | 用到 Input/Console 时 | `World:CreateUnit("EUIInputField", config)` 属性直读 `field.Text` |
| eui `references/api/api-layout.md` | 阶段 ⑤ | 容器节点使用规范 |
| eui `references/eggyui-pitfalls-summary.md` | 阶段 ⑤ 最后 | 综合避坑(URI、Opacity、Layout 无背景、Visible 显隐等) |
| eui `references/presets/ui-button-presets.md` | 阶段 ④ | 按钮素材 ID 校验;暗色面板"色块自造"指引 |
| eui `references/presets/ui-framework-presets.md` | 阶段 ④ | 面板/遮罩/几何图形素材 ID |

> 文件返回空内容时必须重试,不得跳过直接生成代码。
>
> 📌 **视觉风险需求先走 HTML 预览**:若需求含暗色/亮色主题、复刻参考、3+ 种元素复合面板等视觉风险信号,按 eui 技能 `references/workflows/html-preview-flow.md` 的流程先出 `mock.html` 与玩家对齐视觉,再翻译为 Lua(参考样例:`eggy-se-lua-coding-eui/examples/gm-panel-dark-bookmark/`)。玩家明确说"直接出 Lua"除外。

---

## 模块约定(沿用 eui 技能)

生成的 `client/ui/GmPanel.lua` **必须**遵守下列约定:

| 规则 | 说明 |
|:---|:---|
| 禁止顶层执行 | `require` 时只返回模块表,不执行任何 UI 创建 |
| `Init()` 入口 | 所有运行时节点创建在 `Init()` 内,创建后默认隐藏(`_mask.Visible = false`) |
| 变量初始化在 `Init` 内 | `euiManager`、`rootNode`、屏幕分辨率、`World` 服务等在 `Init()` 首部初始化 |
| 私有函数用 `local` | 模块内部函数 `local function _buildXxx(...)` |
| 公开方法挂模块表 | `GmPanel.Init`、`GmPanel.BindCommand` 等 |
| 节点创建统一 `World:CreateUnit` | 所有节点通过 `game:GetService("World"):CreateUnit(NodeType, config)` 创建 |
| 图片属性用 URI | `"official://image/{ID}"` 字符串 |
| 向量/颜色专用构造 | `Vector2.New` / `Color.New`,不使用 table 字面量 |

### Name 命名前缀表(可点击/动态节点必设)

| 节点类型 | 前缀 | 示例 |
|:---|:---|:---|
| 面板根容器 | `panel_` | `panel_gm` |
| 功能按钮 | `btn_` | `btn_heal`、`btn_gm_close`、`btn_gm_toggle` |
| Tab 切换按钮 | `btn_tab_` | `btn_tab_player`、`btn_tab_scene` |
| 列表容器 | `list_` | `list_commands` |
| 列表行容器 | `row_` | `row_heal` |
| 输入框 | `input_` | `input_player_id`、`input_console` |
| 文本标签(动态内容) | `label_` | `label_title`、`label_console_output` |
| 裁剪容器 | `clip_` | `clip_console_output` |
| 遮罩背景 | `mask_` | `mask_gm_bg` |
| 齿轮/唤起图标 | `btn_gm_toggle` | 固定此名,便于测试识别 |

**同一模块内 Name 不得重复**。分组 Tab 内部的按钮若有重名风险,用 `btn_{group}_{key}` 形式(如 `btn_player_heal`)。

---

## 产物 API 契约

生成的 `client/ui/GmPanel.lua` 必须提供下列公开 API,签名严格固定:

```lua
---@param options table?  可选,支持 { showToggleIcon: boolean = true }
function GmPanel.Init(options)  end

function GmPanel.Destroy()      end    -- 销毁节点,清理 _handlers
function GmPanel.Show()         end    -- 显示面板
function GmPanel.Hide()         end    -- 隐藏面板
function GmPanel.Toggle()       end    -- 切换显隐
function GmPanel.IsShown()      end    -- 返回 boolean

---@param key string             指令 key(对应 COMMAND_GROUPS 中的 key)
---@param handler fun(player)    回调,参数为触发点击的 player
function GmPanel.BindCommand(key, handler) end

---@param handler fun(key, player)  未绑定指令触发时的兜底回调
function GmPanel.SetFallback(handler) end

---@param group string     分组名(无分组时传 nil 或 "default")
---@param spec table       { key=string, name=string, params=table? }
function GmPanel.AddCommand(group, spec) end   -- 运行时追加(可选使用)

---@return string          当前输入框文本(仅 Input/Console 形态有效)
function GmPanel.GetInputText() end    -- 无输入框时返回 ""

---@param text string      设置输入框文本
function GmPanel.SetInputText(text) end

-- Console 形态专属(可选)
function GmPanel.AppendConsoleLine(text) end   -- 追加输出行
function GmPanel.ClearConsole() end            -- 清空输出
```

### 必备配置表(产物顶部)

```lua
-- ⚠️ 图片字段为 URI 字符串;颜色用 Color.New;完整表从 styles/{light|dark}.md 注入
local STYLE = {
    PANEL_IMAGE = "official://image/31003", PANEL_W = 1200, PANEL_H = 780,
    BTN_MODE = "image",                       -- "image" 图按钮 / "color" 色块自造
    MAIN_BTN_IMAGE = "official://image/10066",
    CLOSE_BTN_IMAGE = "official://image/10107",
    TOGGLE_ICON_IMAGE = "official://image/10041",
    TITLE_COLOR = Color.New(50, 50, 60, 255),
    ITEM_LABEL_COLOR = Color.New(50, 50, 60, 255),
    BTN_TEXT_COLOR = Color.New(255, 255, 255, 255),
    MASK_IMAGE = "official://image/14588", MASK_OPACITY = 0.5,
    FONT_TITLE = 40, FONT_BTN = 28, FONT_LABEL = 24,
    SHOW_TOGGLE_ICON = true,
}

local COMMAND_GROUPS = {
    -- { group = "玩家", commands = { { key = "heal", name = "回血" }, ... } },
    -- 无分组时直接: { commands = { {key="...",name="..."}, ... } }
}
```

---

## 形态自动匹配

详见 `references/form-decision.md`。核心规则速览:

| 信号 | 选用 |
|:---|:---|
| 指令 ≤ 8 且无分组 | Grid |
| 指令 > 8 且无分组 | List |
| 指令带 `group` 字段 | Tab + (Grid\|List 按组内数量) |
| 指令带 `params` / 需输入 | Input + (Grid\|List) |
| 明确说"控制台/命令行" | Console |
| 指令 > 20 | List + 搜索框 |

阶段 ③ Match 必须读 `references/form-decision.md` 完整版决策表,再做拼装。

---

## 积木拼装清单(阶段 ⑤ 强制对照)

拼装 `GmPanel.lua` 前,AI **必须**按以下顺序对齐每个 snippet/skeleton 的导出符号与位置协议:

1. **读 `references/snippets/module-shell.lua.tpl`** → 得到模块外壳,确认导出 `_handlers`、`_root`、`_euiManager`、`_world`、`_panel`、`_isShown`、`STYLE`、`COMMAND_GROUPS` 等私有变量名,以及 `_createActionBtn` / `_createIconBtn` / `_setBtnActive` / `_inferBtnTextColor` 工具函数
2. **读 `references/snippets/header.lua.tpl`** → 得到 header 高度(默认 96)与 `content_y_start = PANEL_H - 96 - 30` 的协议
3. **读 `references/snippets/binding.lua.tpl`** → 将 `BindCommand/SetFallback/AddCommand/_onCommand` 挂入模块
4. **读 `references/snippets/toggle-icon.lua.tpl`** → 在 `Init()` 末尾追加唤起图标(受 `STYLE.SHOW_TOGGLE_ICON` 控制)
5. **按形态读对应 skeleton**:
   - Grid → `references/skeletons/grid.lua.tpl`
   - List → `references/skeletons/list.lua.tpl`
   - Tab → `references/skeletons/tab-bar.lua.tpl`(配合 Grid/List 作为 Tab 内容)
   - Input → `references/skeletons/input-row.lua.tpl`
   - Console → `references/skeletons/console.lua.tpl`
6. **读 `references/styles/{light|dark}.md`** → 填充 `STYLE` 表
7. **读 `references/style-guide.md`** → 避开禁忌(Dark 不得用悬疑紫红/图按钮等)

⚠️ 检查变量命名:所有 snippet/skeleton 都以 `_` 开头表示私有(`_handlers`、`_root`、`_panel`...),拼装时不改名;如两个积木同名则以 `module-shell` 的定义为准。

⚠️ 检查布局协议:header 高 96,底部预留 40,Tab 高 80,内容区有效高 = `PANEL_H - 96 - 30 - 40 - (有Tab时再减80)`。

⚠️ 检查 API 合规:所有节点用 `World:CreateUnit`;图片属性用 `"official://image/{ID}"`;向量/颜色用 `Vector2.New`/`Color.New`;显隐用 `Visible = true/false`;文本读写用属性直读(`field.Text`)。

---

## 产物自检清单(阶段 ⑥ 强制对照)

写出 `GmPanel.lua` 后,AI **必须**逐项检查,未通过则返工:

- [ ] 顶部声明 `local GmPanel = {}`,末尾 `return GmPanel`
- [ ] `STYLE` 常量表存在且完整(必备字段全部有值;图片字段为 URI 字符串)
- [ ] `COMMAND_GROUPS` 表存在,内容与 Plan 阶段约定一致
- [ ] `GmPanel.Init/Destroy/Show/Hide/Toggle/IsShown/BindCommand/SetFallback/AddCommand/GetInputText/SetInputText` 11 个公开 API 齐全
- [ ] `Init(options)` 接受 options 表,支持 `options.showToggleIcon` 覆盖 `STYLE.SHOW_TOGGLE_ICON`
- [ ] `Init()` 末尾对 `_mask` 设置 `Visible = false`(默认隐藏)
- [ ] 唤起图标 Name 为 `btn_gm_toggle`,根面板 Name 为 `panel_gm`,关闭按钮 Name 为 `btn_gm_close`
- [ ] 所有节点通过 `World:CreateUnit` 创建
- [ ] 所有图片属性为 `"official://image/{ID}"` URI 字符串
- [ ] 所有颜色/向量用 `Color.New`(4 参数)/ `Vector2.New`(2 参数)构造
- [ ] image 模式按钮 `NormalImage` 为 URI、`TouchEnabled = true`;color 模式按钮为 `EUIImage` + `Color` + `TouchEnabled = true`
- [ ] ListView(如使用)必设 `BackgroundImage`,装饰子节点 `TouchEnabled = false`
- [ ] `InputField`(如使用)通过 `World:CreateUnit("EUIInputField", config)` 创建,文本用属性直读
- [ ] `require` 时无副作用(顶层没有 `World:CreateUnit` 调用)
- [ ] `EuiManager` 大小写正确(`localPlayer.PlayerGui.EuiManager`)
- [ ] 同模块内 Name 不重复
- [ ] Dark 风格:按钮为色块自造(`BTN_MODE="color"`)、未使用图按钮素材与浅色弹窗底图

---

## 玩法接入示范

生成产物后,向玩家展示下列接入代码(根据 Plan 阶段的指令清单填入实际 key):

```lua
-- client/main.lua (或玩法入口)
local GmPanel = require("client.ui.GmPanel")
GmPanel.Init()

-- ① 绑定指令回调(key 与 COMMAND_GROUPS 中一致)
GmPanel.BindCommand("heal", function(player)
    player.Health = player.MaxHealth
end)

GmPanel.BindCommand("tp_spawn", function(player)
    -- 传送到出生点
    player.Character:SetPosition(Vector3.New(0, 5, 0))
end)

-- ② 未绑定指令的兜底行为
GmPanel.SetFallback(function(key, player)
    print(("[GM] 未实现的指令: %s"):format(key))
end)

-- ③ 显隐控制(默认隐藏,点击唤起图标可唤起;业务方也可主动调用)
-- GmPanel.Show() / GmPanel.Hide() / GmPanel.Toggle()

-- ④ 如果项目有自定义唤起方式(按键/遥控手柄),调 Toggle 即可
-- someInputEvent:Connect(function() GmPanel.Toggle() end)

-- ⑤ 如需禁用默认唤起图标(自己接入唤起)
-- GmPanel.Init({ showToggleIcon = false })
```

---

## 测试说明(与 QA 域联动)

- ❌ **本 skill 不自动进入测试阶段**,不生成 `test/testspec_GmPanel.md`,不激活测试技能
- ✅ **玩家如需测试**,按验证手段选择:
  - **辅助人工调试**(GM 面板的主要场景):进入编辑器试玩,点击右上角唤起图标,逐条点击指令按钮快速触发指令、改变状态,辅助定位玩法问题——面板按钮的 `Name` 前缀(`btn_xxx`)已按规范设置,便于人工/脚本定位
  - **UI 自动化测试**:接入业务回调后,显式激活 `eggy-se-qa-eui` skill,该 skill 会自动走"读代码→生成 testspec→跑测试→分析"完整流程,通过 `FindFirstChild("btn_xxx")` 命中按钮驱动点击
  - **无人值守回归**:显式激活 `eggy-se-qa-integration-test` skill——其框架通过 GM 指令 API 编排流程;面板中的指令 key 可与集成测试的 GM 指令保持一致,实现"手动面板 + 自动回归"的同一套指令体系
- ✅ 产物中所有可点击/动态节点都已按规范设置 `Name`,可直接被测试脚本通过 `FindFirstChild` 命中

---

## 参考资产索引

| 路径 | 作用 |
|:---|:---|
| `references/form-decision.md` | 形态自动匹配决策表 + 判定流程伪代码 |
| `references/style-guide.md` | 亮暗风格对照、对比度规则、禁忌 |
| `references/styles/light.md` | 亮色 STYLE 常量表(蛋仔金蓝默认) |
| `references/styles/dark.md` | 暗色 STYLE 常量表(融合型科技暗,色块自造按钮) |
| `references/snippets/module-shell.lua.tpl` | 模块外壳(Init/Destroy/Show/Hide/Toggle/IsShown + 工具函数) |
| `references/snippets/header.lua.tpl` | 标题栏 + 关闭按钮 |
| `references/snippets/binding.lua.tpl` | BindCommand/SetFallback/AddCommand 绑定机制 |
| `references/snippets/toggle-icon.lua.tpl` | 屏幕角落唤起图标 |
| `references/skeletons/grid.lua.tpl` | 按钮网格形态 |
| `references/skeletons/list.lua.tpl` | 垂直滚动列表形态 |
| `references/skeletons/tab-bar.lua.tpl` | Tab 切换形态(包裹 Grid/List) |
| `references/skeletons/input-row.lua.tpl` | 输入框+按钮单行形态 |
| `references/skeletons/console.lua.tpl` | 控制台形态(输出区+输入区) |

每个 `.lua.tpl` 文件头都有注释段说明「导出符号」与「位置协议」,拼装前务必阅读。

> 外部依赖:本技能的 EggyUI API/素材规范唯一权威源为 `eggy-se-lua-coding-eui`(路径 `eggy-se-lua-coding/references/features/eggy-se-lua-coding-eui/`);暗色书签风实证样例见其 `examples/gm-panel-dark-bookmark/`。
