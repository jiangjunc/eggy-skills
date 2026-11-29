# EUIButton API 参考

> EUIButton 继承自 EUINodeBase（完整类型：`ui.eui.node.EUIButton`）。使用 `World:CreateUnit("EUIButton", nodeInfo)` 创建，并在构造参数的 `Parent` 字段指定父节点。

## ⚠️ 已验证陷阱(必读)

> 📌 `EUIButton` **不支持通用 `EUIButton:SetColor` / `EUIButton.Color` 字段**（继承自 `EUINodeBase` 的通用色，对按钮**静默忽略**）。
> 详细见 [`eui-fact-check.md` § fact-4](./eui-fact-check.md#fact-4--按钮染色与自定义色块按钮)。
>
> ❌ 在创建 `EUIButton` 时传 `Color = Color.New(...)` 字段会被**静默忽略**,按钮显示图片本色。
>
> ✅ **按钮染色用三态字段**：`ButtonNormalColor` / `ButtonPressColor` / `ButtonDisableColor`（见下方专属属性）。这三个字段是对按钮图片做 **multiply 叠加染色**（仅 RGB 生效，alpha 忽略），分别作用于常态/按下/禁用三态。已在 `sdk/ui/eui/node/EUIButton.lua` 核实生效。
>
> 选型：
> - 改现有按钮图的颜色 → 用 `ButtonNormalColor` 等（保留按钮交互、九宫格、文本能力）
> - 需要纯色色块当按钮（无图素材） → 使用 `EUIImage + TouchEnabled + OnClicked`（见 [`eui-fact-check.md` § fact-4](./eui-fact-check.md#fact-4--按钮染色与自定义色块按钮)）

## ⚠️ 关键约束

- `NormalImage` / `PressImage` / `DisableImage` 使用图片资产 URI 字符串，例如 `"official://image/11001"`
- 不要把裸数字资源 ID 直接赋给图片属性
- 交互按钮需要 `TouchEnabled = true`

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| NormalImage | String | 常态图片 URI |
| PressImage | String | 按下状态图片 URI |
| DisableImage | String | 禁用状态图片 URI |
| Disabled | Bool | 是否禁用 |
| ButtonNormalColor | Color | 常态叠加染色 `Color.New(r,g,b,a)`（multiply 到 NormalImage，**仅 RGB 生效，a 忽略**） |
| ButtonPressColor | Color | 按下态叠加染色（仅 RGB 生效） |
| ButtonDisableColor | Color | 禁用态叠加染色（仅 RGB 生效） |
| ButtonText | String | 按钮文本 |
| ButtonTextColor | Color | 按钮文本颜色 |
| ButtonTextFont | TextFontType | 按钮文本字体 |
| ButtonTextFontSize | Int | 按钮文本字体大小 |
| StretchArea | Vector4 | 九宫格拉伸区域 `Vector4.New(left, top, right, bottom)` |
| StretchAreaPercentEnabled | Bool | 拉伸区域是否按百分比计算 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

## 专属方法

当前官方类型页面没有公开 EUIButton 专属函数；按钮文本、图片、颜色与禁用状态均通过公开属性直接读写。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 创建确认按钮
local btnConfirm = game:GetService("World"):CreateUnit("EUIButton", { Parent = rootNode,
    NormalImage       = "official://image/11001",  -- 金色按钮
    PressImage        = "official://image/11001",
    Position          = Vector2.New(400, 300),
    Size              = Vector2.New(274, 122),
    ButtonText        = "确认",
    ButtonTextFontSize = 28,
    ButtonTextColor   = Color.New(255, 255, 255, 255),
    TouchEnabled      = true,
})

-- 事件绑定
btnConfirm.OnClicked:Connect(function(player)
    print("确认按钮被点击")
end)

-- 禁用按钮
btnConfirm.Disabled = true
btnConfirm.DisableImage = "official://image/11002"

-- 九宫格拉伸（按钮自适应宽度）
local btnWide = game:GetService("World"):CreateUnit("EUIButton", { Parent = rootNode,
    NormalImage  = "official://image/11001",
    PressImage   = "official://image/11001",
    Position     = Vector2.New(400, 450),
    Size         = Vector2.New(400, 122),  -- 宽度拉伸
    StretchArea  = Vector4.New(40, 40, 40, 40),
    ButtonText   = "宽按钮",
    ButtonTextFontSize = 24,
    TouchEnabled = true,
})

-- 染色按钮：三态叠加色（multiply，仅 RGB 生效）
local btnRed = game:GetService("World"):CreateUnit("EUIButton", { Parent = rootNode,
    NormalImage       = "official://image/11001",  -- 金色底图
    PressImage        = "official://image/11001",
    DisableImage      = "official://image/11002",
    Position          = Vector2.New(400, 600),
    Size              = Vector2.New(274, 122),
    ButtonNormalColor = Color.New(255, 80, 80, 255),   -- 常态染红
    ButtonPressColor  = Color.New(180, 40, 40, 255),   -- 按下更深
    ButtonDisableColor= Color.New(120, 120, 120, 255), -- 禁用变灰
    ButtonText        = "红色按钮",
    ButtonTextColor   = Color.New(255, 255, 255, 255),
    TouchEnabled      = true,
})
-- 运行时改色：直接写公开属性
btnRed.ButtonNormalColor = Color.New(80, 255, 80, 255)  -- 改绿
```
