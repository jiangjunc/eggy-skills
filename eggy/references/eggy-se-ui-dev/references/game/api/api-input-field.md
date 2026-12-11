# EUIInputField API 参考

> `ui.eui.node.EUIInputField` 继承自 `EUINodeBase`。
> ```lua
> world:CreateUnit("EUIInputField", {Parent=..., Position=..., Size=..., ...})
> ```

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Text | String | 输入框文本内容 |
| TextColor | Color | 文本颜色 |
| PlaceHolderText | String | 占位提示文本（输入为空时显示） |
| PlaceHolderTextColor | Color | 占位文本颜色 |
| Font | TextFontType | 字体（默认 `hkxzyt_w9_gb.ttf`） |
| FontSize | Int | 字体大小 |
| ItalicEnabled | Bool | 开启斜体 |
| TextHorizontalAlignment | EUITextHorizontalAlignment | 水平对齐 (0=左, 1=中, 2=右) |
| TextVerticalAlignment | EUITextVerticalAlignment | 垂直对齐 (0=上, 1=中, 2=下) |
| OutlineEnabled | Bool | 开启描边 |
| OutlineColor | Color | 描边颜色 |
| OutlineOpacity | Float | 描边透明度 |
| OutlineWidth | Int | 描边宽度 |
| ShadowEnabled | Bool | 开启阴影 |
| ShadowColor | Color | 阴影颜色 |
| ShadowOffset | Vector2 | 阴影偏移 |

> 专属属性一律**直读直写**：写用 `input.Text = "Hello World"`、`input.PlaceHolderText = "请输入…"`、`input.TextColor = Color.New(255,255,255,255)`；读用 `local t = input.Text`、`local ph = input.PlaceHolderText`。
>
> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）和通用方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。
>
> **枚举取值**：`Font` 见 `api-button.md`「字体枚举 `TextFontType`」；`TextHorizontalAlignment` / `TextVerticalAlignment` 见 `api-simple-rich-text-label.md`「水平对齐枚举」「垂直对齐枚举」。赋值一律用 `Enums.<类型>.<名称>` 常量，不写裸数值。

## 事件 (event.Signal)

| 事件 | 说明 |
|------|------|
| OnDetach | 脱离事件（本节点独有：输入框失去焦点/脱离输入态时触发）。回调参数 `text: String`，为脱离时的输入文本 |

> `OnClicked` / `OnTouchBegan` / `OnTouchEnded` / `OnTouchMoved` 继承自 `EUINodeBase`，用法与触摸参数见 `api-cheatsheet.md`「事件绑定」，此处不重复列举。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local rootNode    = localPlayer.PlayerGui.EuiManager:GetRootNode()

-- 创建输入框
local inputField = world:CreateUnit("EUIInputField", {
    Parent                 = rootNode,
    Position               = Vector2.New(200, 300),
    Size                   = Vector2.New(400, 60),
    Text                   = "",
    PlaceHolderText        = "请输入昵称…",
    PlaceHolderTextColor   = Color.New(150, 150, 150, 255),
    TextColor              = Color.New(255, 255, 255, 255),
    FontSize               = 24,
    TextHorizontalAlignment = Enums.EUITextHorizontalAlignment.Left,
    TextVerticalAlignment  = Enums.EUITextVerticalAlignment.Center,
})

-- 监听点击事件
inputField.OnClicked:Connect(function(player)
    print("InputField clicked, current text: " .. inputField.Text)
end)

-- 动态设置文本
inputField.Text = "Hello World"
```

## ⚠️ 注意事项

1. 通过 `game:GetService("World"):CreateUnit("EUIInputField", {Parent=..., ...})` 创建。
2. 输入框在移动端会自动唤起虚拟键盘。
3. 如果需要输入框有可见背景，建议在其下方叠加一个 `EUIImage` 作为背景面板。