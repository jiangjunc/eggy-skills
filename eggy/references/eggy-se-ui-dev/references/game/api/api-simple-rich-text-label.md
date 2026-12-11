# EUISimpleRichTextLabel API 参考

> `ui.eui.node.EUISimpleRichTextLabel` 继承自 `EUINodeBase`。通过 `game:GetService("World"):CreateUnit("EUISimpleRichTextLabel", {Parent=..., ...})` 创建。

> **与 `EUIRichTextLabel` 的分工**：本控件是**打包版**，只暴露高层字段（超框策略 / 爆框策略 / 自动缩字号 / 间距 + 文本描边投影斜体）；分段富文本拼接、打字机、渐变色由 `EUIRichTextLabel` 提供（见 `api-rich-text-label.md`）。

**目录**

- 专属属性
- 超框策略枚举（EUIOverflowStrategy）
- 爆框策略枚举（EUIResetSizePolicy）
- 水平对齐枚举（EUITextHorizontalAlignment）
- 垂直对齐枚举（EUITextVerticalAlignment）
- 坑位
- 使用示例

## 专属属性

| 属性 | 类型 | 默认 | 说明 |
|------|------|------|------|
| Text | String | `"SimpleRichText"` | 文本 |
| TextColor | Color | (255,255,255,255) | 文本颜色 |
| FontSize | Int | 42 | 字体大小 |
| Font | TextFontType | `hkxzyt_w9_gb.ttf` | 字体 |
| OutlineEnabled | Bool | false | 开启描边 |
| OutlineColor | Color | (0,0,0,**0**) | 描边颜色 |
| OutlineWidth | Int | 1 | 描边宽度 |
| OutlineOpacity | Float | 1.0 | 描边透明度 |
| ShadowEnabled | Bool | false | 开启阴影 |
| ShadowColor | Color | (0,0,0,**0**) | 阴影颜色 |
| ShadowOffset | Vector2 | (1,1) | 阴影偏移 `Vector2.New(x, y)` |
| ItalicEnabled | Bool | false | 开启斜体 |
| TextHorizontalAlignment | EUITextHorizontalAlignment | Left(0) | 水平对齐方式 |
| TextVerticalAlignment | EUITextVerticalAlignment | Top(0) | 垂直对齐方式 |
| TextSpacing | Int | 0 | 字间距 |
| LineSpacing | Int | 未设置 | 行间距。默认 `nil` = 跟随字体行高 |
| AutoSizeEnabled | Bool | false | 是否自动缩小字号（配合 `MinFontSize`） |
| MinFontSize | Int | 12 | 自动缩字号的下限 |
| OverflowStrategy | EUIOverflowStrategy | AutoScroll(3) | 超框策略 |
| ResetSizePolicy | EUIResetSizePolicy | AutoScroll(0) | 爆框（重设大小）策略 |

> 专属属性一律**直读直写**：写用 `label.Text = "开局提示"`、`label.OverflowStrategy = Enums.EUIOverflowStrategy.Ellipsis`；读用 `local t = label.Text`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）、事件（`OnClicked` / `OnTouchBegan` / `OnTouchMoved` / `OnTouchEnded`，用法与触摸参数见 `api-cheatsheet.md`「事件绑定」）和动画方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。
>
> 下列枚举属性赋值一律用 `Enums.<类型>.<名称>` 常量（名称列即常量键），不写裸数值。

## 超框策略枚举（EUIOverflowStrategy）

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | None | 截断 |
| 1 | AutoWrap | 强制换行 |
| 2 | Ellipsis | 省略号 |
| 3 | AutoScroll | 走马灯 |
| 4 | HorizontalScroll | 横向走马灯 |

## 爆框策略枚举（EUIResetSizePolicy）

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | AutoScroll | 自动滚动 |
| 1 | FitWidth | 按宽自适应 |
| 2 | FitHeight | 按高自适应 |

## 水平对齐枚举（EUITextHorizontalAlignment）

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | Left | 左对齐 |
| 1 | Center | 居中对齐 |
| 2 | Right | 右对齐 |

## 垂直对齐枚举（EUITextVerticalAlignment）

| 值 | 名称 | 描述 |
|----|------|------|
| 0 | Top | 顶部对齐 |
| 1 | Center | 居中对齐 |
| 2 | Bottom | 底部对齐 |

## 坑位

⛔ **开了描边/阴影却看不见**：`OutlineColor` / `ShadowColor` 默认 alpha 为 **0**（全透明）。置 `OutlineEnabled = true` 后必须同时给一个不透明的颜色，否则毫无变化。

⛔ **`OverflowStrategy` 与 `ResetSizePolicy` 会互相盖**：爆框策略在超框策略**之后**应用，`FitWidth` / `FitHeight` 会改写排版与滚动状态。两者不要"各设一个指望叠加"——先定 `ResetSizePolicy`，再看是否还需要 `OverflowStrategy`。

⛔ **垂直对齐要求有固定高度区域**：`ResetSizePolicy = AutoScroll(0)` 时控件才按 `Size.y` 锁定高度、`TextVerticalAlignment` 才生效。选了 `FitHeight` 后高度随内容走，垂直对齐失去意义。

⛔ **`Size` 就是换行宽度**：换行宽 / 单行最大宽 / 走马灯可视区全部由根节点 `Size` 驱动，没有独立的 wrapWidth 字段。文字不换行先查 `Size.x`。

⛔ **`ShadowOffset` 必须是 `Vector2`**：传数字或两元素表不会生效（内部按 `.x` / `.y` 取值）。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 单行走马灯公告（超长文本自动横向滚动）
local notice = world:CreateUnit("EUISimpleRichTextLabel", {
    Parent                  = rootNode,
    Text                    = "欢迎来到蛋仔岛，本局限时 3 分钟，抢分开始！",
    Position                = Vector2.New(480, 40),
    Size                    = Vector2.New(400, 32),
    FontSize                = 24,
    TextColor               = Color.New(255, 255, 255, 255),
    OverflowStrategy        = Enums.EUIOverflowStrategy.HorizontalScroll,   -- 横向走马灯
    TextVerticalAlignment   = Enums.EUITextVerticalAlignment.Center,
})

-- 多行说明文本，按高自适应 + 描边
local desc = world:CreateUnit("EUISimpleRichTextLabel", {
    Parent           = rootNode,
    Text             = "规则：踩中对手弹开即得分\n掉出场地扣分",
    Position         = Vector2.New(480, 300),
    Size             = Vector2.New(320, 120),
    FontSize         = 22,
    LineSpacing      = 8,
    OverflowStrategy = Enums.EUIOverflowStrategy.AutoWrap,       -- 强制换行
    ResetSizePolicy  = Enums.EUIResetSizePolicy.FitHeight,       -- 按高自适应
    OutlineEnabled   = true,
    OutlineColor     = Color.New(0, 0, 0, 255),         -- 必须给不透明色，默认 alpha=0
    OutlineWidth     = 2,
})

-- 窄框长标题：自动缩字号，缩到 14 为止
local title = world:CreateUnit("EUISimpleRichTextLabel", {
    Parent          = rootNode,
    Text            = "超级加倍连胜挑战赛",
    Position        = Vector2.New(480, 120),
    Size            = Vector2.New(200, 40),
    FontSize        = 32,
    AutoSizeEnabled = true,
    MinFontSize     = 14,
})

-- 运行时直读直写
notice.Text = "第 2 回合开始"
notice.TextColor = Color.New(255, 200, 0, 255)
```
