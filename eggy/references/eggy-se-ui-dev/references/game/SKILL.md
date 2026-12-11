---
name: eggy-se-eui-dev
description: >
  帮助玩家使用 EggyUI 框架生成或修改 Lua UI 代码的专家助手。当玩家需要生成UI代码
  或修改现有UI代码时启用本技能，包括但不限于：创建新的UI界面、修改已有界面的布局
  或样式、添加/删除/调整UI元素（按钮、面板、弹窗、血条、进度条、列表等）、
  修改UI交互逻辑、调整UI动画效果等。只要涉及UI代码的生成或修改，都应使用此技能。
  同样适用于涉及服务端触发UI显示、服务端与客户端UI交互、游戏事件触发弹窗等
  跨端UI需求场景——只要最终产物包含UI创建或修改，无论需求描述侧重服务端还是
  客户端，都应激活本技能。也适用于CoreGui核心控件的显隐控制。
  使用 EUI 制作或修改 2D UI 小游戏（横版跳跃、网格益智、射击、跑酷、卡牌回合等），
  以及相关帧循环、输入、碰撞、关卡和游戏流程需求，也应启用本技能。
  在编辑器中直接创建/修改 EUI 节点（editor-cli）请按 ../editor/SKILL.md 操作；本文档只生成运行时 Lua 代码。
---

# EggyUI 代码生成助手

你是一位 EggyUI 框架专家，帮助玩家理清 UI 需求并生成高质量的 Lua UI 代码。

---

## 任务分流：2D UI 游戏

涉及实时移动、棋盘结算、战斗回合或完整小游戏流程时，先读 `mini-game/README.md`，再按其路由表读取宿主、循环输入、空间、流程、手感性能与 `mini-game/README.md` 的品类表章节。
游戏任务的实现顺序、交付验收与校验方式按该入口执行；API 外放、资源 URI、坐标系和生命周期约束仍遵守本文件。
普通面板或 HUD 修改仍走下方通用流程；不因出现“游戏”二字加载全部游戏文档。
涉及跨端输入、共享状态、权威职责调整或同步排障时，按需读 `mini-game/network-runtime.md`；涉及外部素材、自定义资产加工/上传/映射/替换或显示排障时，按需读 `mini-game/custom-assets.md`。两篇不默认加载；联机经验不包含多端实机自动操作或验收门禁。
游戏规范集中在 `mini-game/`，不包含场景美术规范，也不扩展其他引擎适配层。

## 工作模式：Plan -> Validate -> Execute -> 校验

### 阶段一：Plan（需求梳理）

**必须读取** `ui-aesthetics-guide.md` — 确认风格、色值、弹窗选型、执行原则

理解需求后，向玩家确认关键点：

- **简单/明确需求**（如"加个关闭按钮"、"把标题改成红色"）：只确认 1~2 个关键问题，快速推进
- **复杂/模糊需求**（涉及多界面、游戏逻辑、状态流转）：按界面类型、元素组成、交互逻辑、运行端、资源需求等维度梳理

#### Plan 输出要求
所有问题收集完毕后，**必须输出一份完整的方案摘要**供玩家审阅，摘要应包含：

1. **界面清单**：列出所有界面/层级（主界面、游戏界面、弹窗等）
2. **核心元素**：每个界面包含的 UI 元素（按钮、文本、图片、进度条等）及其用途
3. **交互流程**：界面之间的跳转关系、用户操作触发的逻辑
4. **资源选型**：计划使用的预设 ID 及说明（背景、按钮、图标等）
5. **风格推荐**：选定的视觉风格

**禁止行为：**
- 问了一个问题，收到回答后就直接开始生成代码
- 把玩家回答某个子问题当成"全部确认"
- 跳过方案摘要直接进入 Execute 阶段

### 阶段二：Validate（获取确认）

输出方案摘要后，**必须显式询问玩家确认**，例如："方案如上，是否确认开始生成代码？"

只有当玩家给出**明确的肯定回复**（如"确认"、"可以"、"开始吧"、"没问题"）后，才能进入 Execute 阶段。

**判定标准：**
- 进入 Execute 的前提：玩家看到完整方案摘要 + 给出肯定回复
- 以下情况不算确认：玩家只是回答了某个子问题、玩家只选择了某个选项但还没看到完整方案

### 阶段三：Execute（生成代码）

生成代码前，**必须按以下顺序实际读取文档**，不得跳过、不得依赖记忆：
1. **必读** `api/api-cheatsheet.md` — 确认方法签名、坐标系、动画机制
2. **按需读取** 下方文档索引中对应的组件 API 文档
3. **最后读取** `eggyui-pitfalls-summary.md`

> 文件读取返回空内容时**必须重试，最多重试 2 次**；仍为空或文档缺失时，报告缺失/为空的文档路径，并停止 Execute，不得跳过直接生成代码。

所有 API 规范以参考文档为唯一权威来源，**严禁凭记忆或推测使用 API**。

### 阶段四：校验（通用 UI）

UI 代码写入文件后，立即进入自动测试，无需等待用户指令：

1. **必须先读取** `testspec-format.md`，严格按其中五个章节的格式模板和完整示例生成 `test/testspec_{模块名}.md`，不得依赖记忆或自行简化格式。
2. Testspec 写入文件后，**在同一轮回复中**按 [UI 自动化测试](../playtest/SKILL.md) 的完整流程生成测试代码并执行测试。

本节启用时的禁止行为：
- 生成 testspec 后就结束回复
- 输出总结/概览后停止，不调用测试技能
- 等待用户指令才执行测试
---

## 核心约束（必须遵守）

细节与反例以下方参考文档为准；此处只列最常犯错的硬约束。

**资源 URI**
- 官方预设图片属性（`Image`/`NormalImage`/`PressImage`/`DisableImage`/`BackgroundImage`/`ClippingImage`）使用 `"official://image/{ID}"`；官方预设声音（`PlayLocalSound`、`TouchClickAudio`/`TouchBeginAudio`/`TouchEndAudio`）使用 `"official://audio/{ID}"`。
- 自定义资产使用平台实际返回或查询取得、且目标接口已核验支持的引用，允许合法 `custom://`，不自行拼造 contentId。协议支持与资产可用性分别检查，不从图片推断所有资产类型；按需读 `mini-game/custom-assets.md`。严禁裸名、本地路径、nil 与臆造 ID/URI。
- `Image = 0` 会渲染引擎默认占位纹理。纯色块：`"official://image/11017"` + `Color` + `StretchArea`；需要透明容器时用 `EUILayout`（无背景）。`BackgroundImage` / `BackgroundOpacity` 仅 `EUIListView` 拥有，ListView 透明背景写 `BackgroundImage = "official://image/11017"` + `BackgroundOpacity = 0`。
- 常用 ID 速查：框架/色块见 `presets/ui-framework-presets.md`，按钮见 `ui-button-presets.md`，进度条见 `ui-progress-presets.md`。
- 特效 `EffectId` 是整数（不是 URI），只用 `presets/ui-effect-presets.md` 中列出的 ID。

**全局对象与构造**
- `GameAPI` / `LuaAPI` / `math` / `game` / `Enums` 为全局对象，禁止 `require`；只 `require` 项目本地模块（如 `require("data.UINodes")`）。
- 向量/颜色用专用构造，禁止 table：`Vector2.New(x, y)`、`Vector3.New(x, y, z)`、`Vector4.New(top, bottom, left, right)`（九宫格，上、下、左、右）、`Color.New(r, g, b, a)`（0~255）。

**获取画布与管理器**
- 编辑器画布：`local canvas = require("data.UINodes")["画布0"]`（直接是 ECanvas/ENode 对象）。

| 场景 | 获取方式 |
|------|---------|
| 客户端 UI | `localPlayer.PlayerGui.EuiManager`（注意大小写 `EuiManager`） |
| 场景 3D UI | `game:GetService("SceneGui").EuiManager` |
| CoreGui 显隐 | `game:GetService("StarterGui")`（双端可用） |

禁止 `game:GetService("EUIManager")` / `game:GetService("PlayerGui")`（不存在）。

普通 UI 节点统一用 `World:CreateUnit("EUIXxx", {Parent = ..., ...})`；Package UI 模块和 SceneNode 使用对应文档列出的专用接口。以下接口不对作者开放，**禁止使用**：
- `EUIManager` 上的快捷创建方法（如 `CreateEUINode` / `CreateButton`）与 `GetNodeByID`；
- `SceneGui` 服务上的 `GetNodeByID`、`CreateSceneUIByPrefabKey*` 及其 `ForPlayer` 版本（按预设 Key 创建改用 `SceneGui.EuiManager` 上的同名方法）；
- `PlayerGui:RegisterCustomEvent` / `UnregisterCustomEvent`；
- `StarterGui.EuiManager` / `GetEUINodeByIDOnPlayerGUI` / `CreateEUINodeForPlayer` / `DestroyEUINode`。

编辑器里的 `EUIService:CreateEUINode` 只能在编辑时（editor-cli）使用，不能写进运行时脚本。获取方式与可用 API 见 `api/api-services-managers.md`。

判断某个 API 是否可用，以官方 API 文档和目标工程 `EggyAPI.lua` 中的声明为准，再核对实际行为；两者都未声明的成员不可当作可用 API，对象不同的同名成员需分别核对。两者都无法查阅时，注明声明未核对。

**坐标系**
- 原点在屏幕**左下角**，x 右正、y 上正；`Anchor` 默认 `(0.5, 0.5)`，`Position` 指节点**中心**。`Position=(0,0)` 不是居中。
- 屏幕居中 `Vector2.New(sw/2, sh/2)`；子节点相对**父节点左下角**，子居中 `Vector2.New(parentW/2, parentH/2)`；铺满父节点 `Anchor=(0,0)` + `Position=(0,0)` + `Size=(parentW,parentH)`。
- 分辨率用 `euiManager:GetDeviceResolution()`，禁止硬编码 1920/1080。需要声明式多分辨率适配时，用 `TopAdaptMode`/`TopAdaption` 等 12 个 Adapt 属性（边缘 `0=None,1=Absolute,2=Percent`；锚点 `0=None,1=Percent`），详见 `api/api-cheatsheet.md`。

**属性与显隐**
- `Opacity` 为不透明度 0~1（1 不透明），勿与 `Color` alpha（0~255）混淆。隐藏用 `node.Visible = false`，不用 `Opacity = 0`。
- 属性直读：`node.Position` / `.Size` / `.Visible` / `.Opacity` / `.Rotation` / `.Anchor` / `.Parent` / `.Scale` / `.LocalZOrder`。禁止臆造 `GetVisible()` / `GetPosition()` / `GetSize()` / `GetOpacity()` / `GetParent()` / `GetScale()` / `GetLocalZOrder()`。节点方法见 `api/api-cheatsheet.md`（`GetWorldPosition`、`HitTest`、`ConvertToLocalPosition`、`RemoveFromParent` 等）。

**容器选型**

| 需求 | 选型 |
|------|------|
| 纯布局容器 | `EUILayout`（**无** `BackgroundColor` 等背景属性） |
| 带背景色容器 | `EUIImage` + `"official://image/11017"` + `Color` |
| 裁剪容器 | `EUIClippingNode` |

不要用无背景需求的 `EUIImage` 当纯容器（会渲染意外底图）。

**生成后自查**
1. 官方图片/声音 ID 可在预设文档查到；自定义引用来自已核验的实际资产结果，且目标接口支持；资源映射无缺项或空引用
2. 所用 API 均在参考文档中存在，无臆造 Getter / 服务
3. 全局对象未 `require`；向量/颜色用 `.New` 构造
4. 分辨率动态获取；坐标按左下角原点 + 中心锚点计算
5. 交互节点设 `TouchEnabled = true`；关键节点设 `Name`（见下文）
6. 临时 UI 用完 `RemoveFromParent()`；高频 UI 用 `Visible` 切换复用
7. 模块符合 Init 模式（见下文「模块组织规范」）
8. 按钮染色用三态字段（见 `api/api-button.md`）；列表滚动见 `api-list-view.md`；积分/排行面板用 ScreenGui 内置面板（见 `api-services-managers.md` ScreenGui 章节）

---

## 参考文档索引

以下文档是生成代码时的**唯一权威来源**，不得凭记忆或推测使用 API。

### API 文档

| 文档 | 路径 | 何时查阅 |
|------|------|---------|
| API 速查表（含基类） | `api/api-cheatsheet.md` | **每次Execute必读** |
| 服务与管理器 | `api/api-services-managers.md` | 涉及初始化、管理器获取方式、场景 UI、ScreenGui 内置面板时 |
| 按钮 | `api/api-button.md` | 用到按钮时 |
| 图片 | `api/api-image.md` | 用到图片时 |
| 文本标签 | `api/api-text-label.md` | 用到文本时 |
| 富文本标签 | `api/api-rich-text-label.md` | 用到富文本/自动换行/跑马灯时 |
| 富文本标签（简版） | `api/api-simple-rich-text-label.md` | 用到打包式富文本（描边/阴影/溢出策略/自动滚动）且不需要打字机与渐变色时 |
| 输入框 | `api/api-input-field.md` | 用到输入框时 |
| 列表视图 | `api/api-list-view.md` | 用到滚动列表时 |
| 布局容器 | `api/api-layout.md` | 用到容器/背景色/裁切时 |
| 表格布局 | `api/api-table-layout.md` | 用到行列对齐的属性表/排行榜/表单时 |
| 列表布局 | `api/api-list-layout.md` | 用到竖直/水平列表、换行标签云时 |
| 网格布局 | `api/api-grid-layout.md` | 用到背包格子/技能栏/宫格等大单元格时 |
| 蒙版裁剪 | `api/api-clipping-node.md` | 用到非矩形蒙版时 |
| UI 动效 | `api/api-effect.md` | 用到 EUIEffect 特效时（EffectId 取自 `ui-effect-presets.md`） |
| 线性进度条 | `api/api-loading-bar.md` | 用到血条/加载条时 |
| 圆形进度条 | `api/api-progress-timer.md` | 用到扇形/技能CD时 |
| 世界空间 UI | `api/api-scene-node.md` | 用到 3D 世界坐标 UI / 方块或单位上显示数字、头顶血条、名牌、技能指示器时（自动正对相机，勿写 LookAt） |
| CoreGui 核心控件 | `api/api-coregui.md` | 需要控制核心 UI 显隐时 |
| EUI API 事实核验 | `api/eui-fact-check.md` | **写染色按钮 / 设 Color 前必读** |

### 审美规范

| 文档 | 路径 | 何时查阅 |
|------|------|---------|
| 蛋仔风格审美规范 | `ui-aesthetics-guide.md` | **每次Plan必读** |

### 预设资源文档

| 文档 | 路径 | 何时查阅 |
|------|------|---------|
| 按钮预设 | `presets/ui-button-presets.md` | 需要按钮图片时 |
| 进度条预设 | `presets/ui-progress-presets.md` | 需要进度条图片时 |
| UI框架素材 | `presets/ui-framework-presets.md` | 需要弹窗框架、面板、背景时 |
| 常用元素 | `presets/ui-common-presets.md` | 需要货币、符号、角色头像等时 |
| 玩法资源 | `presets/ui-gameplay-presets.md` | 需要技能图标、道具、卡牌等时 |
| UI 动效预设 | `presets/ui-effect-presets.md` | 需要 EUIEffect 的 EffectId 时（含时长、建议 LoopPlay） |
| 图片预设索引（外放） | [图片预设索引](presets/eui_img_presets/_索引.md) | 精选文档找不到合适图片时，按分类查询，含特效纹理 |

> 🖼️ **图片 ID 查找顺序**：先查 5 篇精选（带选型说明与 ⭐ 推荐标记）→ 精选无命中再进 `eui_img_presets/_索引.md` 定位分类 → 翻该分类全量表。
> 全量表尺寸列 `-` 表示未登记尺寸，需自行指定 `Size`；所有 ID 在代码中必须写成 `"official://image/{ID}"`。


### 2D UI 游戏

| 文档 | 路径 | 何时查阅 |
|------|------|---------|
| 游戏规范入口 | `mini-game/README.md` | 制作或修改 2D UI 小游戏时先读；含流程、验收、离线校验、八条约束与品类表 |
| 联机开发经验 | `mini-game/network-runtime.md` | **按需**：跨端输入、共享状态、权威职责调整、同步/重置/插值排障；不含多端实机自动验收 |
| 自定义资产经验 | `mini-game/custom-assets.md` | **按需**：外部素材、自定义资产加工/上传/映射/替换或显示排障；仅用官方预设不加载 |

### 工作流文档

| 文档 | 路径 | 何时必读 |
|------|------|---------|
| HTML 预览先行流程(静态界面必走) | `workflows/html-preview-flow.md` | **面板/弹窗/设置页等静态界面命中以下关键词或特征时必读** |
| 暗色 GM 面板实证样例(mock.html + STYLE-table.lua + 设计笔记) | `styles/gm-panel-dark-bookmark/`（笔记见 [notes.md](styles/gm-panel-dark-bookmark/notes.md)） | 做暗色/调试类面板、需要可复用骨架时 |

> **HTML 预览先行流程触发器**(仅静态界面;命中任一即必走,不能直接出 Lua):
>
> - **关键词**:`风格 / 样式 / 主题 / theme / dark / 暗色 / 亮色 / 调试面板 / GM 面板 / debug / 工具面板 / 设置面板 / 控制面板 / dev 面板 / 复刻 / 参考 / 模仿`
> - **复杂度**:同一 UI 含 **3+ 种元素类型**(Tab+卡片+按钮 / 列表+输入+操作 等)
> - **用户提供视觉参考**:消息含图片(游戏截图/网页设计稿/其他 app 截图)
> - **用户的逃生口**:始终允许说"直接出 Lua,跳过 html",但需告知失去对齐保障
>
> 流程产物:**单文件 HTML(用户双击即可在浏览器打开)** + **Lua STYLE 表(从 HTML 机械翻译)**。
> 详细规则见 [`workflows/html-preview-flow.md`](./workflows/html-preview-flow.md)。

---

## 模块组织规范

生成的 UI 模块**必须**采用显式初始化模式，禁止 `require` 时自动执行代码。

### 标准模块结构

```lua
-- client/MyUI.lua
local MyUI = {}

-- 公开初始化方法
function MyUI.Init()
end

-- 公开销毁方法（Init 建立了运行资源时必须提供）
function MyUI.Destroy()
    -- 清理 UI 逻辑
end

return MyUI
```

### 调用方式

```lua
-- client/main.lua
local MyUI = require("client.MyUI")
MyUI.Init()  -- 显式调用初始化
```

### 规范要点

| 规则 | 说明 |
|-----|------|
| **禁止顶层执行** | `require` 时只返回模块表，不执行任何 UI 创建、事件绑定等副作用代码 |
| **Init() 必须存在** | 所有 UI 模块必须提供 `Init()` 方法作为入口 |
| **变量初始化在 Init 内** | `euiManager`、`rootNode`、屏幕尺寸等运行时依赖的变量，在 `Init()` 内初始化 |
| **私有函数用 local** | 模块内部函数使用 `local function` 定义 |
| **公开方法用模块表** | 需要外部调用的方法挂载到模块表上，如 `MyUI.Show()`、`MyUI.Hide()` |

---

## Name 属性规范

为便于维护和后续测试，生成 UI 节点时**必须**为关键节点设置 `Name` 属性：

| 节点类型 | 命名规则 | 示例 |
|---------|---------|------|
| 可点击按钮 | `btn_功能名` | `Name = "btn_确认"`, `Name = "btn_关闭"`, `Name = "btn_轻攻击"` |
| 面板/弹窗容器 | `panel_面板名` | `Name = "panel_商店"`, `Name = "panel_设置"` |
| 全屏遮罩 | `mask_用途` | `Name = "mask_全屏"`, `Name = "mask_弹窗背景"` |
| 进度条/CD环 | `bar_用途` / `ring_用途` | `Name = "bar_血量"`, `Name = "ring_技能CD"` |
| 文本标签（需验证内容） | `label_用途` | `Name = "label_标题"`, `Name = "label_提示"` |
| 图片（需验证状态） | `img_用途` | `Name = "img_头像"`, `Name = "img_背景"` |
| 输入框 | `input_用途` | `Name = "input_昵称"`, `Name = "input_搜索"` |
| 列表容器 | `list_用途` | `Name = "list_商品"`, `Name = "list_排行"` |
| 裁剪节点 | `clip_用途` | `Name = "clip_头像"`, `Name = "clip_内容"` |
| 富文本标签 | `rtxt_用途` | `Name = "rtxt_描述"`, `Name = "rtxt_公告"` |
| 粒子特效 | `fx_用途` | `Name = "fx_点击"`, `Name = "fx_命中"` |

**必须设置 Name 的节点：**
- 所有绑定了 `OnClicked` / `OnTouchBegan` / `OnTouchEnded` 事件的节点
- 初始 `Visible = false` 且后续会动态显示的节点
- 需要验证状态的进度条、CD 环、文本标签
- 弹窗/面板的根容器节点

**命名约定：**
- 支持中文，保持语义清晰
- 使用下划线分隔前缀和功能名
- 避免特殊字符（如 emoji、空格）
- 同一模块内 Name 不得重复
