# EUI 高频事实核查

## fact-1 · 普通 EUI 节点的创建入口

```lua
-- @api-type euiManager EUIManager
local world = game:GetService("World")
local node = world:CreateUnit("EUIImage", {
    Parent = euiManager:GetRootNode(),
    Image = "official://image/11017",
})
```

- 使用 `World:CreateUnit(NodeType, config)`。
- 父节点放在构造参数的 `Parent` 字段。
- 不使用 `EUIManager:CreateButton`、`EUIManager:CreateImage`、`EUIManager:CreateEUINode` 等当前官网未公开的快捷构造器。

## fact-2 · 公开属性直接读写

`EUIImage` 当前公开 `Image`、`Color`、`StretchArea`、`StretchAreaPercentEnabled` 四个专属属性，没有公开专属函数：

```lua
node.Image = "official://image/15056"
node.Color = Color.New(20, 26, 42, 255)
```

不要生成 `node:SetImage(...)`、`node:SetColor(...)`。同理，通用属性使用 `node.Visible`、`node.Position`、`node.Size`、`node.Opacity` 等直接读写。

## fact-3 · 图片字段使用 URI 字符串

```lua
Image = "official://image/11017"
NormalImage = "official://image/11001"
```

图片属性类型是 `String`。不要传裸数字或 `Image = 0`；先从资产或预设文档取得已验证 ID，再组成 URI。

## fact-4 · 按钮染色与自定义色块按钮

`EUIButton` 没有通用 `Color` 属性。现有按钮图片的三态染色使用：

- `ButtonNormalColor`
- `ButtonPressColor`
- `ButtonDisableColor`

若需要自定义色块交互，可使用公开 `Color` 属性的 `EUIImage` 并启用触摸：

```lua
local button = game:GetService("World"):CreateUnit("EUIImage", {
    Parent = parent,
    Image = "official://image/11017",
    Color = Color.New(20, 26, 42, 255),
    TouchEnabled = true,
    SwallowTouchEnabled = true,
})

button.OnClicked:Connect(function(player)
    print("clicked", player)
end)
```

## fact-5 · 节点查找

当前公开契约没有 `EUIManager:GetNodeByID` / `GetNodes`。按名称递归查找现有节点：

```lua
-- @api-type euiManager EUIManager
local node = euiManager:GetRootNode():FindFirstChild("NodeName", true)
```

`GetNodesByType(type)` 只用于按类型枚举，不等价于按 ID 查询。
