# EUIListView API 参考

> `EUIListView` 继承 `EUINodeBase`，通过 `World:CreateUnit("EUIListView", config)` 创建。

## 专属属性

| 属性 | 类型 | 官方默认值 | 说明 |
|------|------|------------|------|
| `BackgroundOpacity` | Float | `1.0` | 背景不透明度 |
| `BackgroundImage` | String | `""` | 背景图片 URI |
| `ClippingEnabled` | Bool | `true` | 是否裁切超出区域的内容 |
| `BounceEnabled` | Bool | `true` | 是否启用弹性滚动 |
| `ItemsMargin` | Int | `0` | 列表项间距 |
| `ScrollDirection` | Int | `0` | 滚动方向 |
| `ListviewGravity` | Int | `0 (Left)` | 列表对齐方式 |
| `ScrollEnabled` | Bool | `true` | 是否允许玩家滚动 |

当前公开类型页没有完整列出 `ScrollDirection` / `ListviewGravity` 的整数映射。不要仅凭旧本地表猜枚举；使用官方示例中的已验证值，或在目标编辑器版本先做最小探针。

## 专属函数

| 函数 | 说明 |
|------|------|
| `ScrollToPercent(percent: Float, time: Float, attenuated: Bool)` | 滚动到 `0~100` 的百分比位置 |
| `ScrollToItem(itemIndex: Int, time: Float)` | 滚动到指定子项；索引从 `0` 开始 |

## 使用示例

```lua
local players = game:GetService("Players")
local world = game:GetService("World")
local localPlayer = players.LocalPlayer
if localPlayer == nil then return end

local rootNode = localPlayer.PlayerGui.EuiManager:GetRootNode()
local listView = world:CreateUnit("EUIListView", {
    Parent = rootNode,
    Position = Vector2.New(20, 20),
    Size = Vector2.New(280, 320),
    BackgroundImage = "official://image/11017",
    ScrollDirection = 1, -- 当前官方示例使用值 1
    BounceEnabled = true,
    ClippingEnabled = true,
})

for i = 1, 10 do
    world:CreateUnit("EUIImage", {
        Parent = listView,
        Name = "Item_" .. i,
        Size = Vector2.New(240, 56),
        Image = "official://image/11017",
    })
end

listView:ScrollToPercent(50, 0.3, true)
listView:ScrollToItem(0, 0.5)
listView.ScrollEnabled = false
```

## 注意事项

- `BackgroundImage` 是 URI 字符串，不要使用裸数字或 `"default"`。
- `ScrollToPercent` 的百分比范围是 `0~100`，不是 `0~1`。
- `ScrollToItem` 使用从 `0` 开始的索引。
- 创建节点使用 `World:CreateUnit`；不要使用当前官网未公开的 `EUIManager:CreateListView` / `CreateEUINode`。
