# EUITextLabel API 参考

> `ui.eui.node.EUITextLabel` 继承自 `EUINodeBase`。使用 `World:CreateUnit("EUITextLabel", nodeInfo)` 创建，并在 `nodeInfo.Parent` 指定父节点。

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Text | String | 显示文本 |
| TextColor | Color | 文本颜色 |
| Font | TextFontType | 字体 |
| FontSize | Int | 字体大小 |
| ItalicEnabled | Bool | 开启斜体 |
| TextHorizontalAlignment | Int | 水平对齐方式 (0=左, 1=中, 2=右) |
| TextVerticalAlignment | Int | 垂直对齐方式 (0=上, 1=中, 2=下) |
| OutlineEnabled | Bool | 开启描边 |
| OutlineColor | Color | 描边颜色 |
| OutlineOpacity | Float | 描边透明度 |
| OutlineWidth | Int | 描边宽度 |
| ShadowEnabled | Bool | 开启阴影 |
| ShadowColor | Color | 阴影颜色 |
| ShadowOffset | Vector2 | 阴影偏移 `Vector2.New(x, y)` |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

## 专属方法

当前官方类型页面没有公开 EUITextLabel 专属函数；文本与样式均通过公开属性直接读写。

## 对齐方式枚举

| 枚举 | 值 | 含义 |
|------|-----|------|
| TextHorizontalAlignment | 0 | 左对齐 |
| TextHorizontalAlignment | 1 | 居中 |
| TextHorizontalAlignment | 2 | 右对齐 |
| TextVerticalAlignment | 0 | 顶部 |
| TextVerticalAlignment | 1 | 居中 |
| TextVerticalAlignment | 2 | 底部 |

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 基础文本
local title = game:GetService("World"):CreateUnit("EUITextLabel", { Parent = rootNode,
    Text                     = "游戏标题",
    Position                 = Vector2.New(480, 50),
    Size                     = Vector2.New(400, 60),
    FontSize                 = 36,
    TextColor                = Color.New(255, 255, 255, 255),
    TextHorizontalAlignment  = 1,  -- 居中
    TextVerticalAlignment    = 1,  -- 居中
})

-- 带描边 + 阴影的文本
local fancyText = game:GetService("World"):CreateUnit("EUITextLabel", { Parent = rootNode,
    Text            = "带描边和阴影",
    Position        = Vector2.New(480, 150),
    Size            = Vector2.New(300, 40),
    FontSize        = 28,
    TextColor       = Color.New(255, 255, 0, 255),   -- 黄色
    OutlineEnabled  = true,
    OutlineColor    = Color.New(0, 0, 0, 255),        -- 黑色描边
    OutlineWidth    = 2,
    ShadowEnabled   = true,
    ShadowColor     = Color.New(0, 0, 0, 128),
    ShadowOffset    = Vector2.New(2, -2),
})

-- 动态更新文本
title.Text = "第 1 关"
title.FontSize = 42
title.TextColor = Color.New(255, 200, 0, 255)
```
