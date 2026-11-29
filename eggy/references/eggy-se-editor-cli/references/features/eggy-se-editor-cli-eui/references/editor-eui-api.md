# EUI 接口参考（SE 编辑器）

## EUIService

通过 `editor:GetService("EUIService")` 获取。

| 方法 | 参数 | 返回值 | 说明 |
|---|---|---|---|
| `FindFirstChild` | `name: String` | `EUINode\|nil` | 按名称查找第一个节点 |
| `GetDescendants` | 无 | `EUINode[]` | 获取全部 EUI 节点 |
| `CreateEUINode` | `unitType: String, parent: EUINode, pos: Vector2, size: Vector2, name?: String` | `EUINode\|nil` | 创建普通节点；位置和尺寸显式传 `{X=...,Y=...}` |
| `CreateEUICanvasLayer` | `name?: String` | `EUINode\|nil` | 创建普通画布层 |
| `CreateEUISceneCanvasLayer` | 无 | `EUINode\|nil` | 创建场景界面画布层 |
| `OpenEUIEditor` | 无 | `Bool` | 打开 EUI 编辑器 |
| `IsInEUIEditMode` | 无 | `Bool` | 查询是否处于 EUI 编辑模式 |
| `SwitchToSceneUICanvasEditMode` | `layer: EUINode` | `Bool` | 切换到指定场景界面画布 |
| `SwitchToNormalCanvasEditMode` | 无 | `Bool` | 切回普通画布模式 |
| `IsInSceneUICanvasEditMode` | 无 | `Bool` | 查询是否处于场景界面画布模式 |

## EUINode

`EUINode` 由 EUIService 查询或创建接口返回。

| 方法 | 参数 | 返回值 | 说明 |
|---|---|---|---|
| `GetUnitType` | 无 | `String\|nil` | 获取控件类型名 |
| `GetName` | 无 | `String\|nil` | 获取节点名称 |
| `GetProperty` | `name: String, default?: Any` | `Any` | 用 PascalCase 名称读取属性 |
| `SetProperty` | `name: String, value: Any` | `Bool` | 用 PascalCase 名称设置属性 |
| `GetParent` | 无 | `EUINode\|nil` | 获取父节点 |
| `SetParent` | `parent?: EUINode` | `Bool` | 设置父节点；`nil` 表示根层级 |
| `GetChildren` | 无 | `EUINode[]` | 获取直接子节点 |
| `GetDescendants` | 无 | `EUINode[]` | 递归获取后代节点 |
| `FindFirstChild` | `name: String` | `EUINode\|nil` | 查找第一个直接子节点 |
| `Destroy` | 无 | `Bool` | 删除节点及其子节点 |

## 常用示例

### 列出所有节点的名称和类型

**功能**：遍历当前 EUI 树，将 `EUINode` 转成可直接返回的普通 table。

**使用场景**：接手陌生地图、确认节点名称和类型，或在修改前检查当前节点树。

```lua
local eui = editor:GetService("EUIService")
local nodes = eui:GetDescendants()
local result = {}
for i, node in ipairs(nodes) do
    result[i] = {
        name = node:GetName(),
        unitType = node:GetUnitType(),
    }
end
return result
```

### 按名称查询节点并读取属性

**功能**：查找指定节点，返回名称、类型、位置和尺寸。

**使用场景**：修改节点前读取当前值，或确认目标名称是否唯一且类型符合预期。

```lua
local eui = editor:GetService("EUIService")
local node = eui:FindFirstChild("按钮1")
if not node then return nil end

return {
    name = node:GetName(),
    unitType = node:GetUnitType(),
    position = node:GetProperty("Position"),
    size = node:GetProperty("Size"),
}
```

### 创建纯色图片节点

**功能**：在已有画布下创建图片节点，使用方形纯色图片 11017，并通过 `Color` 叠色。

**使用场景**：创建面板背景、遮罩、分隔块等纯色矩形区域。

```lua
local eui = editor:GetService("EUIService")
local parent = eui:FindFirstChild("主画布")
if not parent then return nil end

local image = eui:CreateEUINode(
    "EUIImage",
    parent,
    {X = 0.0, Y = 0.0},
    {X = 400.0, Y = 240.0},
    "面板背景"
)
if not image then return nil end

local ok = image:SetProperty("Image", "official://image/11017")
    and image:SetProperty("Color", {40, 45, 55, 255})
return ok and {
    name = image:GetName(),
    image = image:GetProperty("Image"),
} or nil
```

### 创建并设置按钮

**功能**：创建按钮节点，同时设置三态图片、文字和文字颜色。

**使用场景**：新增确认、取消、关闭或普通操作按钮。

```lua
local eui = editor:GetService("EUIService")
local parent = eui:FindFirstChild("主画布")
if not parent then return nil end

local button = eui:CreateEUINode(
    "EUIButton",
    parent,
    {X = 0.0, Y = -120.0},
    {X = 274.0, Y = 122.0},
    "确认按钮"
)
if not button then return nil end

local ok = button:SetProperty("NormalImage", "official://image/10066")
    and button:SetProperty("PressImage", "official://image/10066")
    and button:SetProperty("ButtonText", "确认")
    and button:SetProperty("ButtonTextColor", {255, 255, 255, 255})
return ok and {
    name = button:GetName(),
    text = button:GetProperty("ButtonText"),
} or nil
```

### 修改属性并回读最终值

**功能**：修改位置、尺寸和可见性，然后返回编辑器中的最终值。

**使用场景**：精确调整布局，并以回读结果确认写入是否真正生效。

```lua
local node = editor:GetService("EUIService"):FindFirstChild("按钮1")
if not node then return nil end

local ok = node:SetProperty("Position", {100.0, 60.0})
    and node:SetProperty("Size", {320.0, 100.0})
    and node:SetProperty("Visible", true)
if not ok then return nil end

return {
    position = node:GetProperty("Position"),
    size = node:GetProperty("Size"),
    visible = node:GetProperty("Visible"),
}
```

### 调整节点父子层级

**功能**：把目标节点移动到新的父节点下，并返回新父节点名称。

**使用场景**：把控件归入面板、布局容器或裁剪节点，重新组织 UI 层级。

```lua
local eui = editor:GetService("EUIService")
local node = eui:FindFirstChild("确认按钮")
local parent = eui:FindFirstChild("按钮区域")
if not node or not parent then return nil end
if not node:SetParent(parent) then return nil end

local newParent = node:GetParent()
return newParent and newParent:GetName() or nil
```

### 删除临时节点

**功能**：按名称查找并删除节点及其子节点。

**使用场景**：清理临时验证节点，或删除已确认不再需要的 UI 分支。

```lua
local node = editor:GetService("EUIService"):FindFirstChild("临时节点")
return node and node:Destroy() or false
```
