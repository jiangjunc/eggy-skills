## 一、状态同步UI (EUI) 开发规范

编写状态同步UI代码时**必须遵守**以下规则：

### 1. 图片/声音资源用资产协议 URI

图片属性（`NormalImage`、`Image`、`PressImage`、`DisableImage`、`BackgroundImage`、`ClippingImage`）用**资产协议 URI** `"official://image/{ID}"`。声音用 `"official://audio/{ID}"`（含 `PlayLocalSound` 及节点 `TouchClickAudio`/`TouchBeginAudio`/`TouchEndAudio`）。预设表里的数字就是 URI 末尾的 `{ID}`。严禁裸名/路径字符串或 nil，严禁臆造 ID。
- 图片属性是 URI 字符串，不要使用 `Image = 0`；纯色色块用 `"official://image/11017"` + `Color` + `StretchArea`，透明背景用 `BackgroundImage = "official://image/11017"` + `BackgroundOpacity = 0`

### 2. 全局对象禁止 require

| 全局对象 | 用途 |
|---------|------|
| `math` | 数学库（`math.pi`/`math.rad`/`math.random` 等；向量/颜色构造统一用 `Vector2.New`/`Vector3.New`/`Vector4.New`/`Color.New`）|
| `game` | 游戏服务入口 |
| `Enums` | 枚举常量 |
| 当前公开 Data 类 | `Vector2` / `Vector3` / `Vector4` / `Color` 等构造与运算 |

以上直接使用，禁止 `require("game")` / `require("Enums")` / `require("Vector2")` 等写法。`GameAPI` / `LuaAPI` 不在当前公开全局清单中，不生成相关调用。只 require 项目本地模块，如 `require("data.UINodes")`。

### 3. 向量与颜色必须用专用构造

| 用途 | 正确写法 | 错误写法 |
|------|---------|---------|
| 位置/尺寸 | `Vector2.New(x, y)` | `{x, y}` |
| 九宫格 | `Vector4.New(l, r, t, b)` | table |
| 颜色 | `Color.New(r, g, b, a)`（0~255） | table |

### 4. 画布从 UINodes 获取

编辑器节点存储在 `data/UINodes.lua`，直接是 ECanvas/ENode 对象：`local canvas = require("data.UINodes")["画布0"]`。
禁止臆断 `GameAPI.get_eui_node_by_id()` / `GameAPI.find_eui_node()` / `GameAPI.get_canvas_by_name()` 等不存在的 API。

### 5. EUIManager 获取方式

| 场景 | 获取方式 | 要点 |
|------|---------|------|
| 客户端 UI | `localPlayer.PlayerGui.EuiManager` | 大小写 `EuiManager`；不通过 `StarterGui` |
| 普通 EUI 节点创建 | `game:GetService("World"):CreateUnit(NodeType, config)` | `config.Parent` 设为 UI 根节点或另一个 EUI 节点 |
| 场景 3D UI 容器 | `game:GetService("SceneGui")` | 只用公开的 `CreateSceneNodeAtPosition` / `CreateSceneNodeAttachUnit` |
| CoreGui 显隐 | `game:GetService("StarterGui")` | 客户端使用公开的 `SetCoreGuiEnabled` / `GetCoreGuiEnabled` |

禁止 `game:GetService("EUIManager")` / `game:GetService("PlayerGui")` — 不存在。禁止使用当前官方页面未公开的 `EUIManager:CreateXxx` / `CreateEUINode`、StarterGui 服务端代理节点接口；服务端驱动自定义 UI 时通过项目 RemoteEvent 通知客户端，由客户端创建或更新 EUI。

### 6. 坐标系核心规则

| 规则 | 说明 |
|------|------|
| 原点 | 屏幕**左下角**，x 右为正，y 上为正 |
| Anchor 默认 | `(0.5, 0.5)`，Position 指向节点**中心点** |
| 屏幕居中 | `Position = Vector2.New(sw/2, sh/2)` |
| 子节点定位 | 相对**父节点左下角**（不是父中心） |
| 子节点居中 | `Position = Vector2.New(parentW/2, parentH/2)` |
| 子节点与父重叠 | `Anchor=(0,0)` + `Position=(0,0)` + `Size=(parentW,parentH)` |
| 动态分辨率 | 用 `euiManager:GetDeviceResolution()`，禁止硬编码 1920/1080 |

`Position=(0,0)` **不是居中**，它把节点中心放在左下角原点。

---

## 二、高频易错规则

### 7. Opacity 是不透明度

- 范围 **0~1**：`1 = 完全不透明`，`0 = 完全透明`
- 隐藏节点用 `node.Visible = false`，**不要**把 `node.Opacity = 0` 当作销毁（仍参与渲染计算）
- 不要与 `Color.New(r,g,b,a)` 的 alpha（0~255）混淆

### 8. Layout 无背景属性 & 容器选型

| 需求 | 正确选型 |
|------|---------|
| 仅作布局容器（无背景） | `EUILayout` |
| 需要背景色的容器 | `EUIImage` + `Image = "official://image/11017"` + `Color` |
| 带裁剪的容器 | `EUIClippingNode` |

Layout **没有** `BackgroundColor` 等背景属性。不要用 `EUIImage` 做纯容器（会渲染出意外底图）。

### 9. 属性直读模式

读取和写入公开属性直接访问字段：`node.Position`、`node.Size`、`node.Visible`、`node.Opacity`、`node.Rotation`、`node.Anchor`、`node.Scale`、`node.LocalZOrder`、`node.Parent`。
禁止臆造：`node:GetVisible()` / `SetVisible()` / `GetPosition()` / `GetSize()` / `GetOpacity()` / `SetOpacity()` / `GetScale()` / `GetLocalZOrder()` / `GetWorldPosition()` / `GetParent()`。动画使用官网公开的 `TweenPosition` / `TweenSize` / `TweenSizeAndPosition` / `TweenOpacity`。

### 10. 模块显式初始化

UI 模块 MUST 采用 Init 模式：`require` 时只返回 table，不执行任何 UI 创建/事件绑定。
所有 UI 模块必须提供 `Init()` 方法，在 `main.lua` 中 `require("client.MyUI").Init()` 显式调用。
`euiManager`、`rootNode`、屏幕尺寸等运行时变量在 `Init()` 内初始化。

---

## 三、速查

### 11. 常用预设 ID 缩微表

**图片：**

| 用途 | ID | 尺寸 |
|------|-----|------|
| 纯色正方形 | 11017 | 120x120 |
| 圆形 | 11018 | 120x120 |
| 圆角矩形 | 11081 | 157x156 |
| 渐变半透背景 | 14588 | 104x174 |
| 蛋仔确认弹窗 | 16347 | 1477x580 |
| 弹窗（浅白） | 31003 | 1449x906 |

**按钮（NormalImage）：**

| 场景 | 确认 | 取消 | 尺寸 |
|------|:----:|:----:|------|
| 通用弹窗 | 10066 | 10067 | 274x122 |
| 关闭按钮 | 10011 | — | 105x85 |
| 纯色按钮 | 10098 | 10099 | 200x96 |

**进度条：**

| 用途 | 填充 | 背景 | 类型 |
|------|:----:|:----:|------|
| 血条/HP | 30007 | 30008 | 水平 |
| 技能冷却 | 30013 | 30014 | 环形 |

> 完整预设列表见 [presets 目录](presets/)

### 12. 参考文档索引

| 需求 | 文档路径 |
|------|---------|
| API 速查表 | `api/api-cheatsheet.md` |
| 服务与管理器 | `api/api-services-managers.md` |
| 按钮预设 | `presets/ui-button-presets.md` |
| UI框架素材 | `presets/ui-framework-presets.md` |
| 常用元素 | `presets/ui-common-presets.md` |
| 进度条预设 | `presets/ui-progress-presets.md` |
| 玩法资源 | `presets/ui-gameplay-presets.md` |
| 易错点总结 | `eggyui-pitfalls-summary.md` |

> 完整预设列表见 presets 目录

---

## 四、自查清单

| # | 检查项 | 核心要点 |
|---|--------|---------|
| 1 | 图片/声音用协议 URI | `"official://image/{ID}"` / `"official://audio/{ID}"`，严禁裸名/路径或 nil |
| 2 | 预设 ID 查文档 | 禁止凭空编造 |
| 3 | API 确认存在 | 禁止臆断不存在的 API |
| 4 | 画布从 UINodes 获取 | `require("data.UINodes")` |
| 5 | 全局对象不 require | `math` / `game` / `Enums` / 当前公开 Data 类直接用 |
| 6 | 动态分辨率 | 用 `GetDeviceResolution()`，不硬编码 |
| 7 | 向量/颜色专用构造 | `Vector2.New`/`Vector3.New`/`Color.New`，不用 table |
| 8 | 交互节点 TouchEnabled | 否则无法响应点击 |
| 9 | 临时 UI 及时销毁 | 用完调 `Destroy()`；只需脱离父级时才用 `RemoveFromParent()` |
| 10 | 高频 UI 复用 | 用 `node.Visible` 控制显隐 |
| 11 | Opacity 是不透明度 | 0~1，隐藏用 `node.Visible = false`，不用 `node.Opacity = 0` |
| 12 | Layout 无背景 | 需背景用 EUIImage + 11017 + Color |
| 13 | 属性直读 | `node.Position`/`.Size`/`.Visible`，禁止臆造 Getter |
| 14 | 容器选型 | 纯容器用 Layout，带背景用 Image |
| 15 | 模块 Init 模式 | require 只返回 table，显式调用 `Init()` |
