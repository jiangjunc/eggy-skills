# EUITextLabel API 参考

> `ui.eui.node.EUITextLabel` 继承自 `EUINodeBase`。通过 `game:GetService("World"):CreateUnit("EUITextLabel", {Parent=..., ...})` 创建。

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Text | String | 显示文本 |
| TextColor | Color | 文本颜色 |
| Font | TextFontType | 字体 |
| FontSize | Int | 字体大小 |
| ItalicEnabled | Bool | 开启斜体 |
| TextHorizontalAlignment | EUITextHorizontalAlignment | 水平对齐方式 (0=左, 1=中, 2=右) |
| TextVerticalAlignment | EUITextVerticalAlignment | 垂直对齐方式 (0=上, 1=中, 2=下) |
| OutlineEnabled | Bool | 开启描边 |
| OutlineColor | Color | 描边颜色 |
| OutlineOpacity | Float | 描边透明度 |
| OutlineWidth | Int | 描边宽度 |
| ShadowEnabled | Bool | 开启阴影 |
| ShadowColor | Color | 阴影颜色 |
| ShadowOffset | Vector2 | 阴影偏移 `Vector2.New(x, y)` |

> 专属属性一律**直读直写**：写用 `label.Text = "第 1 关"`、`label.FontSize = 42`、`label.TextColor = Color.New(255,200,0,255)`；读用 `local t = label.Text`、`local fs = label.FontSize`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。
>
> **枚举取值**：`Font` 见 `api-button.md`「字体枚举 `TextFontType`」；`TextHorizontalAlignment` / `TextVerticalAlignment` 见 `api-simple-rich-text-label.md`「水平对齐枚举」「垂直对齐枚举」。赋值一律用 `Enums.<类型>.<名称>` 常量，不写裸数值。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 基础文本
local title = world:CreateUnit("EUITextLabel", {
    Parent                   = rootNode,
    Text                     = "游戏标题",
    Position                 = Vector2.New(480, 50),
    Size                     = Vector2.New(400, 60),
    FontSize                 = 36,
    TextColor                = Color.New(255, 255, 255, 255),
    TextHorizontalAlignment  = Enums.EUITextHorizontalAlignment.Center,
    TextVerticalAlignment    = Enums.EUITextVerticalAlignment.Center,
})

-- 带描边 + 阴影的文本
local fancyText = world:CreateUnit("EUITextLabel", {
    Parent         = rootNode,
    Text           = "带描边和阴影",
    Position       = Vector2.New(480, 150),
    Size           = Vector2.New(300, 40),
    FontSize       = 28,
    TextColor      = Color.New(255, 255, 0, 255),
    OutlineEnabled = true,
    OutlineColor   = Color.New(0, 0, 0, 255),
    OutlineWidth   = 2,
    ShadowEnabled  = true,
    ShadowColor    = Color.New(0, 0, 0, 128),
    ShadowOffset   = Vector2.New(2, -2),
})

-- 动态更新文本
title.Text = "第 1 关"
title.FontSize = 42
title.TextColor = Color.New(255, 200, 0, 255)
```