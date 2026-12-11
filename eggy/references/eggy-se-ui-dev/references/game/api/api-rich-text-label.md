# EUIRichTextLabel API 参考

> `ui.eui.node.EUIRichTextLabel` 继承自 `EUINodeBase`。

**目录**

- 创建方式
- 与 EUITextLabel 的区别
- 专属属性
- 溢出策略枚举（EUIOverflowPolicy）
- 排列模式枚举（EUIArrangeMode）
- 原生内联富文本语法
- ⚠️ 注意事项
- 使用示例
- 节点样式补充
- 排版与溢出配置
- 完整生命周期示例
- 使用边界与验证

## 创建方式

```lua
local world = game:GetService("World")
local rtxt = world:CreateUnit("EUIRichTextLabel", {
    Parent   = parentNode,
    Position = Vector2.New(x, y),
    Size     = Vector2.New(w, h),
    -- 专属属性见下方
})
```

## 与 EUITextLabel 的区别

| 特性 | TextLabel | RichTextLabel |
|------|-----------|---------------|
| 创建方法 | game:GetService("World"):CreateUnit("EUITextLabel", ...) | game:GetService("World"):CreateUnit("EUIRichTextLabel", ...) |
| 自动换行 | ❌ | ✅ (ArrangeMode = AutoWrap) |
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
| TextHorizontalAlignment | EUITextHorizontalAlignment | 水平对齐 (0=左, 1=中, 2=右) |
| TextVerticalAlignment | EUITextVerticalAlignment | 垂直对齐 (0=上, 1=中, 2=下) |
| ArrangeMode | EUIArrangeMode | 排列模式 (1=单行, 2=自动换行) |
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
| OverflowPolicy | EUIOverflowPolicy | 溢出策略 (1=裁剪, 2=省略, 3=跑马灯) |
| AutoScrollSpeed | Float | 自动滚动速度 |
| AutoScrollProgress | Float | 自动滚动循环间距 |
| OutlineEnabled | Bool | 开启描边 |
| OutlineColor | Color | 描边颜色 |
| OutlineOpacity | Float | 描边透明度 |
| OutlineWidth | Int | 描边宽度 |
| ShadowEnabled | Bool | 开启阴影 |
| ShadowColor | Color | 阴影颜色 |
| ShadowOffset | Vector2 | 阴影偏移 |

> `AutoScrollProgress` 表中说明沿用 SDK 注释；当前构建实测未见循环间距差异，不作为可用间距控制推荐。下方原示例保留该字段的赋值写法。

> 专属属性一律**直读直写**：写用 `rtxt.Text = "..."`、`rtxt.ArrangeMode = Enums.EUIArrangeMode.AutoWrap`、`rtxt.OverflowPolicy = Enums.EUIOverflowPolicy.AutoScroll`、`rtxt.TextColor = Color.New(255,255,255,255)`；读用 `local t = rtxt.Text`、`local mode = rtxt.ArrangeMode`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件（OnClicked、OnTouchBegan、OnTouchEnded、OnTouchMoved）和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

### 继承自 EUINodeBase 的方法

> 节点树与坐标（`RemoveFromParent` / `GetWorldPosition` / `ConvertToLocal·WorldPosition` / `HitTest` / `Retain` / `Release`）、自定义事件通道（`ClickEvent` / `LongtouchEvent` / `TouchbeginEvent` / `TouchendEvent` / `ShowEvent` / `HideEvent`）**全部继承自 `EUINodeBase`**，完整签名与参数见 `api-cheatsheet.md`「EUINodeBase 通用方法」，此处不重复列举。
>
> 💡 速记：显隐用 `node.Visible = true/false`；挂载/摘除子节点用 `child.Parent = parentNode` / `= nil`；读父节点用 `local p = node.Parent`；自定义事件通道给事件属性赋值；立即缩放或旋转用 `node.Scale = ...` / `node.Rotation = ...`。

## 溢出策略枚举（EUIOverflowPolicy）

> `OverflowPolicy` 的取值。赋值用 `Enums.EUIOverflowPolicy.<名称>`，不写裸数值。

| 值 | 名称 | 描述 |
|----|------|------|
| 1 | Culling | 超出范围直接裁剪 |
| 2 | Ellipsis | 超出范围显示省略号 |
| 3 | AutoScroll | 超出范围自动滚动（跑马灯） |

## 排列模式枚举（EUIArrangeMode）

> `ArrangeMode` 的取值。赋值用 `Enums.EUIArrangeMode.<名称>`，不写裸数值。

| 值 | 名称 | 描述 |
|----|------|------|
| 1 | SingleLine | 单行排列，文本不换行 |
| 2 | AutoWrap | 自动换行 |

## 原生内联富文本语法

```text
#f(修饰词:参数|另一修饰词:参数)内容#l默认样式内容
```

- `|` 是 ASCII 竖线，组合多个参数；修饰词区分大小写。
- `#l` 是井号加小写字母 **l**，恢复节点默认样式，包括颜色、字号及默认描边/阴影。
- 颜色使用不带 `#` 的六位 RGB，如 `00ff00`；预设色见下文。参数示例不代表合法范围或极值。
- 每段显式写出所需样式并以 `#l` 结束；不依赖未验证的嵌套、继承或字面标记转义。

基础对照建议设 `FontSize = 30`、`AutoSizeEnabled = false`、`OutlineEnabled = false`、`ShadowEnabled = false`。

| 修饰词 | 可复制字符串 | 预期效果 |
|---|---|---|
| `c` 颜色 | `#f(c:00ff00)文字#l` | 绿色文字 |
| `s` 字号 | `#f(s:20)小号 Small#l` | 20 号字 |
| `o/O` 描边颜色/宽度 | `#f(o:ff7621\|O:1)描边#l` | 橙色描边 |
| `g/G` 发光颜色/大小 | `#f(g:00aaff\|G:0.5)发光#l` | 蓝色发光 |
| `y/Y` 投影颜色/偏移 | `#f(y:ff7621\|Y:2,-2)投影#l` | 橙色偏移投影 |
| `h` 中划线颜色 | `#f(h:ff7621)中划线#l` | 橙色中划线 |
| `u` 下划线颜色 | `#f(u:00aaff)下划线#l` | 蓝色下划线 |

描边与发光分开使用，原生参考注明二者互斥。`Y` 的逗号仅分隔 x、y；组合修饰词仍用 `|`。未设置 `c` 时，装饰不会改变文字本身的默认颜色。

```lua
label.Text = "#f(c:00ff00|s:20)内容#l 默认样式"
label.Text = "#f(c:ff7621)橙色 Orange#l#f(c:00aaff|s:20)蓝色 Blue#l 默认"
label.Text = "#f(c:00ff00|s:20|u:00ff00)绿色小字#l 恢复默认"
label.Text = "第一行 Line 1\n第二行 Line 2"  -- Lua 换行
label.Text = "第一段 Paragraph 1#r第二段 Paragraph 2"  -- 原生换段
```

`\n` 与 `#r` 不保证相同间距；多行内容使用 `AutoWrap` 并留足高度。当前 EUI Text 设置路径也会把字面反斜杠+n 转为换行，不能靠 Lua 长字符串原样展示它。

### 预设色与快捷色

大写预设：`R` 红、`G` 绿、`B` 蓝、`Y` 黄、`W` 白、`K` 黑、`U` 紫、`O` 橙、`P` 粉、`D` 金。需要固定 RGB 时使用六位色码，不假定预设名称的精确色值。

```lua
label.Text = "#f(c:R)红#l #f(c:G)绿#l #f(c:B)蓝#l #f(c:Y)黄#l #f(c:W)白#l\n" ..
             "#f(c:K)黑#l #f(c:U)紫#l #f(c:O)橙#l #f(c:P)粉#l #f(c:D)金#l"
label.Text = "#R红色#l 默认 / #c00ff00绿色#l 默认"
```

快捷写法已实测 `#R` 和 `#c`；不要将大写 `#R` 与小写换段 `#r` 混淆。多属性组合使用 `#f(c:R|s:28)文字#l`。

### 片段字体与行内图片

```lua
label.Text = "默认 / #f(f:font/u5_font_brush.ttf|s:32)毛笔字体#l / 默认"
label.Text = "获得 #p(f:activity/activity_custom/ai_music_gift/icon/img_idea.png|s:36,36) 灵感"
```

`#f` 内的 `f` 是字体资源路径，不是 `TextFontType` 枚举或整数 ID；`#p` 的 `s:宽,高` 是图片尺寸，不是字号，图片标签自身无需 `#l`。

以上内置路径已实测，但依赖客户端资源版本；字体可能异步加载。不要写开发机绝对路径。行内图片不推荐直接资产 URI：本地 `official://` 显示原文，预加载后也无效，`custom://` 未验证；需要 URI 图片时使用独立 `EUIImage`。

## ⚠️ 注意事项

### Text 字段不支持 HTML / BBCode 标签

`EUIRichTextLabel` 的 `Text` 属性**不支持**在文本内容中嵌入 HTML / BBCode 风格的内联标签，以下写法均**无效**：

```lua
-- ❌ 无效写法——标签会被当作普通字符串显示，不会生效
Text = "<color=#FFE478FF>标题</color>"
Text = "<b>加粗</b>"
Text = "<color=#FFE478FF><b>v1.0.3 更新</b></color>"
```

**多节点布局**：需要独立布局、交互或单独控制的文本块时，可拆分为多个 `EUIRichTextLabel` 或 `EUITextLabel` 节点，分别通过 `TextColor`、`ItalicEnabled` 等属性设置样式。仅需分段变色或字号混排时，一个节点使用上面的原生修饰符即可；下面保留多节点示例：

```lua
-- ✅ 正确：拆分为多个节点，各自设置颜色
-- 版本标题（金色）
local titleLabel = world:CreateUnit("EUIRichTextLabel", { Parent = panel,
    Text      = "v1.0.3 更新",
    FontSize  = 26,
    TextColor = Color.New(255, 228, 120, 255),
    Position  = Vector2.New(PANEL_W / 2, startY),
    Size      = Vector2.New(contentW, 36),
    ArrangeMode = Enums.EUIArrangeMode.SingleLine,
    TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,
})

-- 正文内容（白色）
local contentLabel = world:CreateUnit("EUIRichTextLabel", { Parent = panel,
    Text        = " - 新增地图：星空遗迹\n - 优化了角色跳跃手感\n - 修复若干已知 Bug",
    FontSize    = 22,
    TextColor   = Color.New(238, 255, 255, 255),
    Position    = Vector2.New(PANEL_W / 2, startY - 40),
    Size        = Vector2.New(contentW, 90),
    ArrangeMode = Enums.EUIArrangeMode.AutoWrap,  -- 自动换行
    LineSpacing = 6,
    TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,
})
```

> **实现多段彩色更新日志的推荐方式**：循环遍历数据表，按版本分组，每组创建一个金色标题节点 + 一个白色内容节点，动态计算 Y 坐标累加排列。
>
> 上述方式适合按块独立排版；只需同一文本流内分段着色时，可直接使用原生 `#f(...)内容#l`。

---

## 使用示例

### 使用快捷方法创建
```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 自动换行富文本
local richText = world:CreateUnit("EUIRichTextLabel", {
    Parent    = rootNode,
    Text         = "This is a RichTextLabel created with shortcut method.",
    FontSize     = 24,
    TextColor    = Color.New(255, 255, 255, 255),
    Position     = Vector2.New(100, 100),
    Size         = Vector2.New(400, 200),
    ArrangeMode  = Enums.EUIArrangeMode.AutoWrap,      -- auto wrap
    LineSpacing  = 4,
    TextSpacing  = 1,
    TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,  -- left align
})
```

### 自动换行 / 跑马灯 / 自适应

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- auto wrap rich text
local richText = world:CreateUnit("EUIRichTextLabel", {
    Parent       = rootNode,
    Position     = Vector2.New(100, 100),
    Size         = Vector2.New(400, 200),
    Text         = "This is a long text that will auto wrap. Supports line spacing and text spacing.",
    FontSize     = 24,
    TextColor    = Color.New(255, 255, 255, 255),
    ArrangeMode  = Enums.EUIArrangeMode.AutoWrap,
    LineSpacing  = 4,
    TextSpacing  = 1,
    TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,
})

-- marquee effect
local marquee = world:CreateUnit("EUIRichTextLabel", {
    Parent            = rootNode,
    Position          = Vector2.New(100, 350),
    Size              = Vector2.New(300, 40),
    Text              = "This is a long announcement, auto scrolls when overflowing...",
    FontSize          = 20,
    TextColor         = Color.New(255, 255, 0, 255),
    ArrangeMode       = Enums.EUIArrangeMode.SingleLine,
    SingleLineMinWidth = 300,
    SingleLineMaxWidth = 300,
    EnableMaxWidth    = true,
    EnableMaxHeight   = false,
    AutoSizeEnabled   = false,
    OverflowPolicy    = Enums.EUIOverflowPolicy.AutoScroll,
    AutoScrollSpeed   = 50.0,
    AutoScrollProgress = 100.0,
})

-- auto shrink font size (fit container)
local autoShrink = world:CreateUnit("EUIRichTextLabel", {
    Parent             = rootNode,
    Position           = Vector2.New(100, 420),
    Size               = Vector2.New(200, 40),
    ArrangeMode        = Enums.EUIArrangeMode.AutoWrap,
    WrapWidth          = 200,
    WrapMinHeight      = 40,
    WrapMaxHeight      = 40,
    EnableMaxWidth     = false,
    EnableMaxHeight    = true,
    Text               = "Auto shrink to fit width",
    FontSize           = 30,
    MinFontSize        = 14,
    AutoSizeEnabled    = true,
    ShrinkFontSizeStep = 2.0,
})
```

## 节点样式补充

- `Font` 使用 `Enums.TextFontType`，完整取值见 [字体枚举表](api-button.md)；片段字体 `f:` 使用资源路径，二者不要混用。
- 对齐使用 `Enums.EUITextHorizontalAlignment.Left / Center / Right` 和 `Enums.EUITextVerticalAlignment.Top / Center / Bottom`。
- `Color.New(r,g,b,a)` 各分量为 0～255；`Opacity`（继承）与 `OutlineOpacity` 为 0～1 的不透明度。
- 当前富文本颜色路径使用 RGB，不依靠 Color 的 alpha 控制文字、描边或阴影不透明度；没有公开 `ShadowOpacity`。

## 排版与溢出配置

先确定最终 `Size = Vector2.New(w, h)`，再在创建 descriptor 中配齐当前模式的约束：

| 模式 | 配置 |
|---|---|
| `Enums.EUIArrangeMode.SingleLine` | `SingleLineMinWidth = w`、`SingleLineMaxWidth = w`、`EnableMaxWidth = true`、`EnableMaxHeight = false` |
| `Enums.EUIArrangeMode.AutoWrap` | `WrapWidth = w`、`WrapMinHeight = h`、`WrapMaxHeight = h`、`EnableMaxWidth = false`、`EnableMaxHeight = true` |

- 只设置溢出策略不会开启边界限制；内容实际溢出才会裁剪、省略或滚动。观察溢出时关闭自动缩字。
- 横向跑马灯使用 `SingleLine + AutoScroll`，换行限高滚动使用 `AutoWrap + AutoScroll`，设置 `AutoScrollSpeed`。`AutoScrollProgress` 仅保留为参数探针。
- 缩字可在 AutoWrap 限高配置中使用 `AutoSizeEnabled = true`、`FontSize = 40`、`MinFontSize = 18`、`ShrinkFontSizeStep = 2`。先用不含内联 `s` 的文本；达到最小字号仍可能溢出。
- 动态修改 `Size` 会重写两种模式的宽高约束；同值重新赋值可能被去重。切换尺寸和排版时，推荐以最终完整配置重建自有节点。

## 完整生命周期示例

将以下模块保存为 `client/RichTextExample.lua`，在本地玩家及 `PlayerGui` 就绪后调用。`require` 不创建 UI，重复 `Init()` 不叠加节点。

```lua
local M = {}
local label

function M.Init()
    if label then return label end
    local player = game:GetService("Players").LocalPlayer
    assert(player and player.PlayerGui, "RichTextExample needs a ready local PlayerGui")
    local manager = player.PlayerGui.EuiManager
    local resolution = manager:GetDeviceResolution()
    label = game:GetService("World"):CreateUnit("EUIRichTextLabel", {
        Name = "rtxt_RichTextExample",
        Parent = manager:GetRootNode(),
        Position = Vector2.New(resolution.x / 2, resolution.y / 2),
        Size = Vector2.New(math.min(800, resolution.x - 48), 180),
        Text = "#f(c:00ff00|s:20)内容#l 默认样式 Default",
        FontSize = 30,
        TextColor = Color.New(240, 244, 255, 255),
        AutoSizeEnabled = false,
        OutlineEnabled = false,
        ShadowEnabled = false,
        ArrangeMode = Enums.EUIArrangeMode.AutoWrap,
        TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,
        TextVerticalAlignment = Enums.EUITextVerticalAlignment.Top,
    })
    return label
end

function M.SetText(text)
    assert(label, "Call RichTextExample.Init() first")
    assert(type(text) == "string", "text must be a string")
    label.Text = text  -- 再赋值同样走原生富文本渲染
end

function M.Destroy()
    if not label then return end
    label:Destroy()  -- 继承 Unit 的公开方法；销毁自己创建的节点
    label = nil
end

return M
```

```lua
local Example = require("client.RichTextExample")
Example.Init()
-- 在按钮或业务事件中修改：
-- Example.SetText("#f(c:ff7621)动态 Updated#l 默认")
-- 界面结束时：Example.Destroy()
```

同份可复用文件见 [RichTextExample.lua](../styles/rich-text-demo/client/RichTextExample.lua)。只销毁自己创建的节点；`Destroy()` 按帧处理，`RemoveFromParent()` 不能代替释放。

## 使用边界与验证

- 本页以**状态同步客户端 Lua** 的公开 API 为准。编辑器预览另有文本预处理；聊天、飘字及帧同步运行时等链路可能过滤标记，不直接套用本页结论。
- EUI 当前无公开片段命中回调与原生渐变接口；需要点击交互时使用独立按钮。Demo 不展示片段事件、渐变和图片 URI 边界。
- `Text`、`FontSize` 等回读只能证明配置，不能证明实际颜色、字形、缩字、滚动和样式恢复；这些效果需看运行截图，滚动至少比较两个时间点。
