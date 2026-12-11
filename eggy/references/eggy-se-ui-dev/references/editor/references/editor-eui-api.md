# 编辑器 EUI 接口参考

**目录**

- EUIService
- EUINode
- 常用示例
- 截图

## EUIService

通过 `editor:GetService("EUIService")` 获取。

| 方法 | 参数 | 返回值 | 说明 |
|---|---|---|---|
| `FindFirstChild` | `name: String` | `EUINode\|nil` | 跨当前 EUI 场景按名取第一个匹配；不用于重名消歧（见[按名称查询候选并消歧](#按名称查询候选并消歧)） |
| `GetDescendants` | 无 | `EUINode[]` | 获取全部非原生 EUI 节点；EUI 编辑器未打开时返回空表 |
| `CreateEUINode` | `unitType: String, parent: EUINode, pos?: Vector2, size?: Vector2, name?: String` | `EUINode\|nil` | 创建普通节点；位置/尺寸传 `Vector2.New(x, y)`，传 nil 分别使用默认 (0, 0) / (100, 100) |
| `CreateEUICanvasLayer` | `name?: String` | `EUINode\|nil` | 创建普通画布层 |
| `CreateEUISceneCanvasLayer` | 无 | `EUINode\|nil` | 创建场景界面画布层 |
| `OpenEUIEditor` | 无 | `Bool` | 打开 EUI 编辑器 |
| `ExitEUIEditor` | 无 | `Bool` | 退出 EUI 编辑器，回到场景编辑状态；未处于 UI 编辑模式时直接返回 `true` |
| `IsInEUIEditMode` | 无 | `Bool` | 查询是否处于 EUI 编辑模式 |
| `SetResolution` | `resolutionIndex: Int` | `Bool` | 设置整个 EUI 场景的 UI 分辨率预设（0至5）；需打开 EUI 编辑器，支持撤销，不修改游戏窗口分辨率 |
| `SwitchCanvas` | `canvas: EUINode` | `Bool` | 传入普通画布节点；需处于普通画布编辑模式，目标画布在当前关卡可见；不进入撤销栈 |
| `SwitchCanvasByName` | `name: String` | `Bool` | 按名称切换普通画布；同名取 `FindFirstChild` 返回的第一个节点，找不到或目标不是普通画布时返回 `false` |
| `SwitchToSceneUICanvasEditMode` | `layer: EUINode` | `Bool` | 切换到指定场景界面画布 |
| `SwitchToNormalCanvasEditMode` | 无 | `Bool` | 切回普通画布模式 |
| `IsInSceneUICanvasEditMode` | 无 | `Bool` | 查询是否处于场景界面画布模式 |

## EUI 分辨率预设

`SetResolution(resolutionIndex)` 对应 Python `EditorAPIEUI.set_eui_resolution`，通过现有 UI 分辨率命令执行，支持 Undo/Redo。只修改 EUI 场景分辨率，不修改游戏窗口分辨率；不是单个画布节点的尺寸设置。

| 索引 | UI 分辨率 |
|---|---|
| 0 | 当前设备适配后的 UI 分辨率 |
| 1 | 1920×1080 |
| 2 | 2532×1170 |
| 3 | 2340×1080 |
| 4 | 2160×1620 |
| 5 | 1920×1200 |

```lua
local eui = editor:GetService('EUIService')
if not eui:OpenEUIEditor() then return false end
return eui:SetResolution(1)
```

索引必须为 0 至 5 的整数，无效参数或未打开 EUI 编辑器返回 `false`。操作可能退出预览、清空选择、重置视口；启用简化缩放时会调整节点布局及动画数据，不只是改变画布边框。非共建时还保存本地 UI 分辨率偏好；窗口变化或进入预览可能重新适配设备 UI 分辨率。

## EUINode

`EUINode` 由 EUIService 查询或创建接口返回。

| 方法 | 参数 | 返回值 | 说明 |
|---|---|---|---|
| `GetUnitType` | 无 | `String\|nil` | 获取控件类型名 |
| `GetName` | 无 | `String\|nil` | 获取节点名称 |
| `SetName` | `name: String` | `Bool` | 修改名称；写后重新查询确认 |
| `GetFullPath` | 无 | `String` | 获取从顶层祖先到自身的点分路径（含自身名称），用于跨调用定位和重名消歧；同父同名节点路径相同 |
| `GetEditableProperties` | 无 | `String[]` | 获取支持的 PascalCase 属性名，不含类型、枚举和当前值 |
| `GetProperty` | `name: String, default?: Any` | `Any` | 用 PascalCase 名称读取属性；先判空，Vector2 用 `[1]/[2]`，Color 用 `[1]` 至 `[4]` |
| `SetProperty` | `name: String, value: Any` | `Bool` | 用 PascalCase 名称设置属性 |
| `GetParent` | 无 | `EUINode\|nil` | 获取父节点 |
| `SetParent` | `parent?: EUINode` | `Bool` | 设置父节点；`nil` 表示根层级 |
| `GetChildren` | 无 | `EUINode[]` | 获取直接子节点 |
| `GetDescendants` | 无 | `EUINode[]` | 递归获取后代节点 |
| `FindFirstChild` | `name: String, recursive?: Bool` | `EUINode\|nil` | 默认只查直接子节点；true 时查后代，与服务的全场景按名查询不同 |
| `Destroy` | 无 | `Bool` | 删除节点及其子节点 |

## 常用示例

### 列出所有节点的名称和类型

**功能**：遍历当前 EUI 树，将 `EUINode` 转成可直接返回的普通 table。

**使用场景**：接手陌生地图、确认节点名称和类型，或在修改前检查当前节点树。

```lua
local eui = editor:GetService("EUIService")
if not eui:OpenEUIEditor() then return false end
local nodes = eui:GetDescendants()
local result = {}
for i, node in ipairs(nodes) do
    result[i] = {
        path = node:GetFullPath(),
        name = node:GetName(),
        unitType = node:GetUnitType(),
    }
end
return result
```

### 按名称查询候选并消歧

**功能**：列出全部同名候选的完整路径、类型和父节点名称；确认目标后，按完整路径与类型定位唯一节点，并在同一次 `exec` 内操作该节点对象。

**使用场景**：创建前检查名称是否已被占用、修改前确认目标唯一，或 `FindFirstChild` 可能命中错误的同名节点时。

`GetDescendants()` 需先打开 EUI 编辑器，否则返回空表，会被误判为"无候选"。

```lua
local eui = editor:GetService("EUIService")
if not eui:OpenEUIEditor() then return nil end
local name = "按钮1"
local result = {}
for _, node in ipairs(eui:GetDescendants()) do
    if node:GetName() == name then
        local parent = node:GetParent()
        result[#result + 1] = {
            path = node:GetFullPath(),
            unitType = node:GetUnitType(),
            parent = parent and parent:GetName() or nil,
        }
    end
end
return result
```

候选恰好一个且类型、父节点符合预期时才复用。多个候选时，用上面返回的完整路径和类型定位：

```lua
local eui = editor:GetService("EUIService")
if not eui:OpenEUIEditor() then return nil end
local targetPath = "主画布.面板.按钮1"
local targetType = "EUIButton"
local matches = {}
for _, node in ipairs(eui:GetDescendants()) do
    if node:GetFullPath() == targetPath and node:GetUnitType() == targetType then
        matches[#matches + 1] = node
    end
end
if #matches ~= 1 then return {count = #matches} end

local node = matches[1]
node:SetProperty("Visible", true)
return {path = node:GetFullPath(), visible = node:GetProperty("Visible")}
```

`count` 不为 1 时不修改：为 0 说明路径或类型不符，重新查询候选；大于 1 说明存在同父同名节点，完整路径无法区分，停止并请用户在编辑器中改名或指定目标。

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

### 切换普通画布

`SwitchCanvas(canvas)` 接收 `EUINode` 画布对象，内部提取节点 ID 调用 Python `EditorAPIEUI.switch_eui_canvas`；不直接接收字符串 ID 或画布索引。`SwitchCanvasByName(name)` 按名称查找后切换，同名取 `FindFirstChild` 返回的第一个节点。

```lua
local eui = editor:GetService('EUIService')
if not eui:OpenEUIEditor() then return false end
if eui:IsInSceneUICanvasEditMode() then
    if not eui:SwitchToNormalCanvasEditMode() then return false end
end
local canvas = eui:FindFirstChild('主画布')
return eui:SwitchCanvas(canvas)
```

也可直接按名称切换（同样需要先打开编辑器并退出 3D 编辑模式）：

```lua
return editor:GetService('EUIService'):SwitchCanvasByName('主画布')
```

将「主画布」替换为当前关卡可见的普通画布名称。成功或重复切换当前画布返回 `true`。未处于 UI 编辑模式、仍处于 3D 编辑模式、节点失效或目标画布在当前关卡不可见时返回 `false`。按名称查找无匹配或首个同名节点不是普通画布时返回 `false`，不继续尝试后续同名节点。切换会清空选中节点；仅改变编辑状态，不修改地图数据，不支持撤销/重做。`SwitchToNormalCanvasEditMode()` 只切回普通画布模式，不能替代选择具体画布。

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
    Vector2.New(0.0, 0.0),
    Vector2.New(400.0, 240.0),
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
    Vector2.New(160.0, 80.0),
    Vector2.New(274.0, 122.0),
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

### 创建场景界面画布（当前版本兼容流程）

**功能**：创建一个场景界面画布，并在返回值不可靠时按完整路径计数差集确认新增节点。

**使用场景**：当前核对版本的 `CreateEUISceneCanvasLayer()` 可能创建成功却返回 `nil`，不能凭返回值判断成败，也不能因返回 `nil` 重复调用。

```lua
local eui = editor:GetService("EUIService")
if not eui:OpenEUIEditor() then return {ok = false, reason = "editor_not_open"} end

local function countScenePaths()
    local counts = {}
    for _, node in ipairs(eui:GetDescendants()) do
        if node:GetUnitType() == "EUISceneNode" then
            local path = node:GetFullPath()
            counts[path] = (counts[path] or 0) + 1
        end
    end
    return counts
end

local before = countScenePaths()
eui:CreateEUISceneCanvasLayer()
local after = countScenePaths()

local added = {}
for path, n in pairs(after) do
    local delta = n - (before[path] or 0)
    if delta > 0 then
        added[#added + 1] = {path = path, delta = delta, total = n}
    end
end
if #added ~= 1 or added[1].delta ~= 1 then return {ok = false, added = added} end
if added[1].total ~= 1 then return {ok = false, reason = "ambiguous_name", path = added[1].path} end
return {ok = true, path = added[1].path}
```

- `ok = true`：新增节点完整路径唯一。后续改名在下一次 `exec` 中按[按名称查询候选并消歧](#按名称查询候选并消歧)的路径定位写法找到该节点，`SetName` 后用 `GetName()` / `GetFullPath()` 回读。
- `added` 为空：未创建成功，先确认编辑器状态，再决定是否重试一次。
- `added` 多于一项或 `delta` 大于 1：期间有其他改动，停止并请用户确认。
- `reason = "ambiguous_name"`：新节点与已有场景画布同名，无法区分，停止并请用户在编辑器中处理。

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

## 截图

在编辑状态下打开 UI 编辑器，并确认进入 UI 编辑模式后截图：

```bash
$CLI --editor-instance <地图名|pid> --json status
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):OpenEUIEditor()"
$CLI --editor-instance <地图名|pid> --json exec "return editor:GetService('EUIService'):IsInEUIEditMode()"
$CLI --editor-instance <地图名|pid> --json screenshot game
```

`EUIService:IsInEUIEditMode()` 必须返回 `true`，否则 `screenshot game` 截取的是关卡内容，而不是 UI 画布内容。命令成功时从 JSON 读取 `path`，并确认 `validation.valid == true`、`validation.reason_code == "FRAME_VALID"` 后再分析 PNG。失败时读取顶层 `error` 及 `error.details.reason_code`；若为 `FRAME_NEAR_BLACK`，确认 UI 画布可见后最多重试 2 次；仍失败则报告原因，跳过基于截图的验收，并将该项标为未验证。
