# EUIButton API 参考

> `ui.eui.node.EUIButton` 继承自 `EUINodeBase`。通过 `game:GetService("World"):CreateUnit("EUIButton", {Parent=..., ...})` 创建。

**目录**

- [按钮染色用法(必读)](#按钮染色用法必读)
- ⚠️ 关键约束
- 专属属性
- 使用示例

## 按钮染色用法(必读)

> ✅ **按钮染色用三态字段**：`ButtonNormalColor` / `ButtonPressColor` / `ButtonDisableColor`（见下方专属属性）。这三个字段是对按钮图片做 **multiply 叠加染色**（仅 RGB 生效，alpha 忽略），分别作用于常态/按下/禁用三态。
>
> 选型：
> - 改现有按钮图的颜色 → 用 `ButtonNormalColor` 等（保留按钮交互、九宫格、文本能力）
> - 需要纯色色块当按钮（无图素材） → 用 `EUIImage + TouchEnabled + OnClicked`，或工具函数 `_createColorBtn`（见 [`eui-fact-check.md` § fact-3](./eui-fact-check.md#fact-3-_createcolorbtn-工具函数推荐复用)）

## ⚠️ 关键约束

- `NormalImage` / `PressImage` / `DisableImage` 用**资产协议 URI** `"official://image/{ID}"`（预设表数字 ID 即末尾 `{ID}`）
- `NormalImage` 未设置或无效（裸名/路径）时，按钮 **hit-test 区域无法生成**，点击无反应
- 交互按钮需要 `TouchEnabled = true`

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| NormalImage | String | 常态图片 `"official://image/{ID}"`（**必填**，决定 hit-test 区域） |
| PressImage | String | 按下状态图片 |
| DisableImage | String | 禁用状态图片 |
| Disabled | Bool | 是否禁用 |
| ButtonNormalColor | Color | 常态叠加染色 `Color.New(r,g,b,a)`（multiply 到 NormalImage，**仅 RGB 生效，a 忽略**） |
| ButtonPressColor | Color | 按下态叠加染色（仅 RGB 生效） |
| ButtonDisableColor | Color | 禁用态叠加染色（仅 RGB 生效） |
| ButtonText | String | 按钮文本 |
| ButtonTextColor | Color | 按钮文本颜色 |
| ButtonTextFont | TextFontType | 按钮文本字体 |
| ButtonTextFontSize | Int | 按钮文本字体大小 |
| StretchArea | Vector4 | 九宫格拉伸区域 `Vector4.New(top, bottom, left, right)`（上、下、左、右） |
| StretchAreaPercentEnabled | Bool | 拉伸区域是否按百分比计算 |

**字体枚举 `TextFontType`（`ButtonTextFont` 的取值，全 SDK 共用一处成表）** —— 赋值用枚举常量：`btn.ButtonTextFont = Enums.TextFontType.WEIBEI_W7`（常量键即下表「名称」列，值列只作反查）。`EUITextLabel` / `EUIRichTextLabel` / `EUISimpleRichTextLabel` / `EUIInputField` 的 `Font` 同为此类型，取值表不重复列，回查此处。

| 值 | 名称 | 描述 |
|----|------|------|
| `hkxzyt_w9_gb.ttf` | HKXZYT_W9_GB | 综艺体（默认） |
| `HuaWenYuanTi-Bold-2.ttf` | YUANTI_BOLD | 粗圆体 |
| `HuaWenYuanTi-REGULAR-2.ttf` | YUANTI_REGULAR | 细圆体 |
| `Huakangbiaotisong_w9.ttf` | BIAOTISONG_W9 | 宋体 |
| `Huakangweibei_w7.ttf` | WEIBEI_W7 | 魏碑体 |
| `FZLongKSXSJW.ttf` | FZLONGKSXSJW | 行书 |
| `Shangshouzhuiguang.ttf` | SHANGSHOUZHUIGUANG | 手写体 |

> 专属属性一律**直读直写**：写用 `btn.ButtonText = "确认"`、`btn.NormalImage = "official://image/11001"`、`btn.Disabled = true`；读用 `local t = btn.ButtonText`、`local dis = btn.Disabled`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」；`OnClicked` 等触摸事件亦在其中。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 创建确认按钮
local btnConfirm = world:CreateUnit("EUIButton", {
    Parent            = rootNode,
    NormalImage       = "official://image/11001",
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
local btnWide = world:CreateUnit("EUIButton", {
    Parent      = rootNode,
    NormalImage = "official://image/11001",
    PressImage  = "official://image/11001",
    Position    = Vector2.New(400, 450),
    Size        = Vector2.New(400, 122),
    StretchArea = Vector4.New(40, 40, 40, 40),
    ButtonText  = "宽按钮",
    ButtonTextFontSize = 24,
    TouchEnabled = true,
})

-- 染色按钮：三态叠加色（multiply，仅 RGB 生效）
local btnRed = world:CreateUnit("EUIButton", {
    Parent            = rootNode,
    NormalImage       = "official://image/11001",
    PressImage        = "official://image/11001",
    DisableImage      = "official://image/11002",
    Position          = Vector2.New(400, 600),
    Size              = Vector2.New(274, 122),
    ButtonNormalColor = Color.New(255, 80, 80, 255),
    ButtonPressColor  = Color.New(180, 40, 40, 255),
    ButtonDisableColor= Color.New(120, 120, 120, 255),
    ButtonText        = "红色按钮",
    ButtonTextColor   = Color.New(255, 255, 255, 255),
    TouchEnabled      = true,
})
-- 运行时改色：直接给属性赋值
btnRed.ButtonNormalColor = Color.New(80, 255, 80, 255)  -- 改绿
```