# EUIInputField API 参考

> `EUIInputField` 继承自 `EUINodeBase`，统一通过 `World:CreateUnit` 创建：
> ```lua
> game:GetService("World"):CreateUnit("EUIInputField", { Parent = parent, Position = position, Size = size })
> ```

## 专属属性

| 属性 | 类型 | 说明 |
|------|------|------|
| Text | String | 输入框文本内容 |
| TextColor | Color | 文本颜色 |
| PlaceHolderText | String | 占位提示文本（输入为空时显示） |
| PlaceHolderTextColor | Color | 占位文本颜色 |
| Font | TextFontType | 字体枚举 |
| FontSize | Int | 字体大小 |
| ItalicEnabled | Bool | 开启斜体 |
| TextHorizontalAlignment | Int | 水平对齐 (0=左, 1=中, 2=右) |
| TextVerticalAlignment | Int | 垂直对齐 (0=上, 1=中, 2=下) |
| OutlineEnabled | Bool | 开启描边 |
| OutlineColor | Color | 描边颜色 |
| OutlineOpacity | Float | 描边透明度 |
| OutlineWidth | Int | 描边宽度 |
| ShadowEnabled | Bool | 开启阴影 |
| ShadowColor | Color | 阴影颜色 |
| ShadowOffset | Vector2 | 阴影偏移 |

> 继承自 EUINodeBase 的通用属性（Position、Size、Opacity、TouchEnabled 等）和通用方法见 `api-cheatsheet.md`「EUINodeBase 通用方法」。

## 事件 (event.Signal)

| 事件 | 说明 |
|------|------|
| OnClicked | 点击输入框 |
| OnDetach | 脱离事件（InputField 独有） |
| OnTouchBegan | 触摸开始 |
| OnTouchEnded | 触摸结束 |
| OnTouchMoved | 触摸移动 |

## 专属方法

当前官方类型页面没有公开 EUIInputField 专属函数；文本和样式均通过属性直接读写，例如 `inputField.Text` / `inputField.TextColor` / `inputField.PlaceHolderText`。不要调用 `GetText` / `SetText` 等旧方法。

## 使用示例

```lua
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 创建输入框
local inputField = game:GetService("World"):CreateUnit("EUIInputField", {
        Parent                  = rootNode,
        Position                = Vector2.New(200, 300),
        Size                    = Vector2.New(400, 60),
        Text                    = "",
        PlaceHolderText         = "请输入昵称…",
        PlaceHolderTextColor    = Color.New(150, 150, 150, 255),
        TextColor               = Color.New(255, 255, 255, 255),
        FontSize                = 24,
        TextHorizontalAlignment = 0,  -- 左对齐
        TextVerticalAlignment   = 1,  -- 垂直居中
})

-- 监听点击事件
inputField.OnClicked:Connect(function(player)
    print("InputField clicked, current text: " .. inputField.Text)
end)

-- 动态设置文本
inputField.Text = "Hello World"
```

## ⚠️ 注意事项

1. 使用 `World:CreateUnit("EUIInputField", config)`，不要使用 `CreateInputField` / `CreateEUINode`。
2. 输入框在移动端会自动唤起虚拟键盘。
3. 如果需要输入框有可见背景，建议在其下方叠加一个 `EUIImage` 作为背景面板。
