# EUIRichTextLabel API 参考

> `ui.eui.node.EUIRichTextLabel` 继承自 `EUINodeBase`。

## 创建方式

### 统一创建方法
```lua
game:GetService("World"):CreateUnit("EUIRichTextLabel", {
    Parent = parent,
    Position = position,
    Size = size,
})
```

## 与 EUITextLabel 的区别

| 特性 | TextLabel | RichTextLabel |
|------|-----------|---------------|
| 创建方法 | `World:CreateUnit("EUITextLabel", config)` | `World:CreateUnit("EUIRichTextLabel", config)` |
| 自动换行 | ❌ | ✅ (ArrangeMode=2) |
| 行间距/字间距 | ❌ | ✅ |
| 自动缩小字号 | ❌ | ✅ (AutoSizeEnabled) |
| 跑马灯/自动滚动 | ❌ | ✅ |
| 溢出策略 | ❌ | ✅ (OverflowPolicy) |

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Text | String | 显示文本 |
| TextColor | Color | 文本颜色 |
| Font | TextFontType | 字体 |
| FontSize | Int | 字体大小 |
| ItalicEnabled | Bool | 开启斜体 |
| TextHorizontalAlignment | Int | 水平对齐 (0=左, 1=中, 2=右) |
| TextVerticalAlignment | Int | 垂直对齐 (0=上, 1=中, 2=下) |
| ArrangeMode | Int | 排列模式 (1=单行, 2=自动换行) |
| LineSpacing | Int | 行间距 |
| TextSpacing | Int | 字间距 |
| WrapWidth | Int | 换行宽度 |
| WrapMinHeight | Int | 换行最小高度 |
| WrapMaxHeight | Int | 换行最大高度 |
| SingleLineMaxWidth | Int | 单行最大宽度 |
| SingleLineMinWidth | Int | 单行最小宽度 |
| AutoSizeEnabled | Bool | 是否自动缩小字号 |
| MinFontSize | Int | 最小字号（AutoSize 时） |
| ShrinkFontSizeStep | Float | 字体缩小步长 |
| EnableMaxWidth | Bool | 启用最大宽度限制 |
| EnableMaxHeight | Bool | 启用最大高度限制 |
| OverflowPolicy | Int | 溢出策略 (1=裁剪, 2=省略, 3=跑马灯) |
| AutoScrollSpeed | Float | 自动滚动速度 |
| AutoScrollProgress | Float | 自动滚动循环间距 |
| OutlineEnabled | Bool | 开启描边 |
| OutlineColor | Color | 描边颜色 |
| OutlineOpacity | Float | 描边透明度 |
| OutlineWidth | Int | 描边宽度 |
| ShadowEnabled | Bool | 开启阴影 |
| ShadowColor | Color | 阴影颜色 |
| ShadowOffset | Vector2 | 阴影偏移 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件（OnClicked、OnTouchBegan、OnTouchEnded、OnTouchMoved）和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

## 专属方法

当前官方类型页面没有公开 EUIRichTextLabel 专属函数；文本与排版样式均通过公开属性直接读写。

## 溢出策略枚举

| OverflowPolicy | 值 | 含义 |
|----------------|-----|------|
| 裁剪 | 1 | 超出范围直接裁剪 |
| 省略 | 2 | 超出范围显示省略号 |
| 跑马灯 | 3 | 超出范围自动滚动 |

## 排列模式枚举

| ArrangeMode | 值 | 含义 |
|-------------|-----|------|
| 单行排列 | 1 | 文本不换行 |
| 自动换行 | 2 | 文本自动换行 |

## ⚠️ 注意事项

### Text 字段不支持内联富文本标签

`EUIRichTextLabel` 的 `Text` 属性**不支持**在文本内容中嵌入 HTML / BBCode 风格的内联标签，以下写法均**无效**：

```lua
-- ❌ 无效写法——标签会被当作普通字符串显示，不会生效
Text = "<color=#FFE478FF>标题</color>"
Text = "<b>加粗</b>"
Text = "<color=#FFE478FF><b>v1.0.3 更新</b></color>"
```

**正确做法**：需要不同颜色或样式的文本块，应拆分为**多个独立的 `EUIRichTextLabel` 或 `EUITextLabel` 节点**，每个节点通过 `TextColor`、`ItalicEnabled` 等属性设置样式：

```lua
-- ✅ 正确：拆分为多个节点，各自设置颜色
-- 版本标题（金色）
local titleLabel = game:GetService("World"):CreateUnit("EUIRichTextLabel", { Parent = panel,
    Text      = "v1.0.3 更新",
    FontSize  = 26,
    TextColor = Color.New(255, 228, 120, 255),
    Position  = Vector2.New(PANEL_W / 2, startY),
    Size      = Vector2.New(contentW, 36),
    ArrangeMode = 1,
    TextHorizontalAlignment = 0,
})

-- 正文内容（白色）
local contentLabel = game:GetService("World"):CreateUnit("EUIRichTextLabel", { Parent = panel,
    Text        = " - 新增地图：星空遗迹\n - 优化了角色跳跃手感\n - 修复若干已知 Bug",
    FontSize    = 22,
    TextColor   = Color.New(238, 255, 255, 255),
    Position    = Vector2.New(PANEL_W / 2, startY - 40),
    Size        = Vector2.New(contentW, 90),
    ArrangeMode = 2,  -- 自动换行
    LineSpacing = 6,
    TextHorizontalAlignment = 0,
})
```

> **实现多段彩色更新日志的推荐方式**：循环遍历数据表，按版本分组，每组创建一个金色标题节点 + 一个白色内容节点，动态计算 Y 坐标累加排列。

---

## 使用示例

### 使用快捷方法创建
```lua
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 快捷创建：自动换行富文本
local richText = game:GetService("World"):CreateUnit("EUIRichTextLabel", { Parent = rootNode,
    Text         = "This is a RichTextLabel created with shortcut method.",
    FontSize     = 24,
    TextColor    = Color.New(255, 255, 255, 255),
    Position     = Vector2.New(100, 100),
    Size         = Vector2.New(400, 200),
    ArrangeMode  = 2,      -- auto wrap
    LineSpacing  = 4,
    TextSpacing  = 1,
    TextHorizontalAlignment = 0,  -- left align
})
```

### 使用通用方法创建
```lua
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- auto wrap rich text
local richText = game:GetService("World"):CreateUnit("EUIRichTextLabel", {
        Parent       = rootNode,
        Position     = Vector2.New(100, 100),
        Size         = Vector2.New(400, 200),
        Text         = "This is a long text that will auto wrap. Supports line spacing and text spacing.",
        FontSize     = 24,
        TextColor    = Color.New(255, 255, 255, 255),
        ArrangeMode  = 2,      -- auto wrap
        LineSpacing  = 4,      -- 4px line spacing
        TextSpacing  = 1,      -- 1px text spacing
        TextHorizontalAlignment = 0,  -- left align
})

-- marquee effect
local marquee = game:GetService("World"):CreateUnit("EUIRichTextLabel", {
        Parent            = rootNode,
        Position          = Vector2.New(100, 350),
        Size              = Vector2.New(300, 40),
        Text              = "This is a long announcement, auto scrolls when overflowing...",
        FontSize          = 20,
        TextColor         = Color.New(255, 255, 0, 255),
        ArrangeMode       = 1,     -- single line
        OverflowPolicy    = 3,     -- marquee
        AutoScrollSpeed   = 50.0,  -- scroll speed
        AutoScrollProgress = 100.0, -- loop gap
})

-- auto shrink font size (fit container)
local autoShrink = game:GetService("World"):CreateUnit("EUIRichTextLabel", {
        Parent          = rootNode,
        Position        = Vector2.New(100, 420),
        Size            = Vector2.New(200, 40),
        Text            = "Auto shrink to fit width",
        FontSize        = 30,
        MinFontSize     = 14,
        AutoSizeEnabled = true,
        ShrinkFontSizeStep = 2.0,
})
```
