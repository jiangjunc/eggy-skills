# 编辑器操作

直接编辑、批量创建、预设和验收的可复用操作。所有命令优先使用 `--json`，所有示例中的 `<...>` 换成当前任务的值。

## CLI 定位与状态

Windows：

```powershell
$CLI = "$env:USERPROFILE\.eggitor\cli\editor-cli.exe"
```

macOS / Linux：

```bash
CLI="$HOME/.eggitor/cli/editor-cli"
```

开始前用 CLI 的 `status` 核对目标实例和地图，确认处于空闲编辑态。多实例时通过 `--editor-instance` 指定目标。

## CLI 直接编辑

少量组件的增删改优先用 `editor-unit`。先用 `editor-unit capabilities --json` 确认当前后端能力，具体参数查对应子命令的 `--help`。写入前用当前地图的组件标识 `UnitID` 核对名称、类型和层级；切换或重载地图、切换试玩状态后重新查询，不持久化 `UnitID`。

支持预演的 CLI 写入先加 `--dry-run --json`，核准目标、参数和范围后，保持同一组目标和参数改用 `--yes --json`；写后回读。直接操作多个目标时分小批检查；需要在编辑器内部循环的构建走 [脚本化搭建](../visual/scripted-scene-build.md)，不逐件调用 CLI。

普通公有属性可用 `editor-unit set-property`，只写目标键，不整份回写 `values` 或 `Attributes`。复合字段或自定义键值只通过已核实的专用入口修改；无法核实签名和类型时不写入。

用已核对的预设放置单件时，先预演再创建：

```powershell
& $CLI editor-unit create <preset-asset-id> --position <x>,<y>,<z> --dry-run --json
& $CLI editor-unit create <preset-asset-id> --position <x>,<y>,<z> --yes --json
```

## 选择预设与检索资源

- 先复用地图已有对象和已校准的预设；需要新建基础形体时，按用途、尺寸、可见性和放置基准从 [geometry-calibration.md](../visual/geometry-calibration.md) 的编辑器预设表选。
- 未知官方资源用 `$CLI docs search "<用途>" --docset asset --json` 或编辑态 `AssetService:ListOfficialAssets(assetType)` 查；自定义资源用 `ListCustomAssets`、`ListUploadedFolders` 和 `GetAssetById` 查，记录标识、类型和完整资源标识。
- 只有预设可直接作为 `AssetId` 放置；网格、图片和音频由组件属性引用。`official://preset/<id>` 与 `official://mesh/<id>` 不能互换，`custom://<id>` 先查 `type` 再决定用法。
- 资产列表不等于地图引用。用代表组件验证外观和类型后再批量使用；已有资源满足需求时不重复上传。

## 查询场景树

常规层级查询用 [场景树查询](#查询场景树)；结果较多时用 `--offset` 和 `--limit` 分页。需要在编辑态 Lua 中组合读取时，可按当前地图范围查询：

```lua
local world = editor:GetService("World")
local all = world:GetDescendants()
print("TOTAL", #all)
```

## 直接创建组件

```lua
local world = editor:GetService("World")

local unit = world:CreateUnit("WorldUnit", {
    AssetId = "<preset-asset-id>",
    Position = Vector3.New(x, y, z),
    Scale = Vector3.New(sx, sy, sz),
    Rotation = Quaternion.New(qx, qy, qz, qw),
})

unit:SetName("<part-name>")
```

可选属性按任务添加，不要把所有开关一次性写死：

```lua
unit:SetProperty("ModelColor1", 4294967295)
unit:SetProperty("ModelAlpha", 1)
unit:SetProperty("CastShadow", true)
unit:SetProperty("IsStaticOptimization", true)
unit:SetProperty("BodyType", 1)
unit:SetProperty("CanTouch", false)
unit:SetProperty("CanCollide", true)
unit:SetProperty("PhysicsActive", true)
unit:SetParent(parentContainer)
```

`Position`、`Scale`、`Rotation` 的具体语义按 [geometry-calibration.md](../visual/geometry-calibration.md) 或模型实测确认。刚性和装饰件的物理策略按用途区分，不要默认整场同一套碰撞。

### 物理开关

物理参与、碰撞和查询分别由 `PhysicsActive`、`CanCollide` 和 `CanQuery` 控制。按组件用途成组设置，并在写入后回读：

```lua
local function setPhysics(unit, enabled)
    unit:SetProperty("PhysicsActive", enabled)
    unit:SetProperty("CanCollide", enabled)
    unit:SetProperty("CanQuery", enabled)
end

setPhysics(unit, true)   -- 开启物理、碰撞和查询
-- setPhysics(unit, false) -- 关闭物理、碰撞和查询
```

`BodyType` 决定物理类型，按静态或可移动用途单独设置，不能当作开关。`CanTouch` 只在需要触发时设置；`ModelAlpha = 0` 也不会自动关闭碰撞。只修改其中一个字段时，不要假设其他物理字段已经同步。

## 容器隔离与幂等清理

每个模块或阶段使用独立 `Folder` / `ModelUnit`：

```lua
local container = world:CreateUnit("Folder", { Name = "Build_House_A" })
```

仅清理本次构建归属明确的容器；核对内容和层级，发现其他组件混入时先停止清理。需要保留容器、只清理子组件时：

```lua
local function clearContainer(container)
    for _, child in ipairs(container:GetChildren()) do
        child:Destroy()
    end
end
```

如果需要整容器替换，先定位并核对层级。确认删除范围后，保持相同的容器标识和 `--recursive` 参数，由预演转为执行，再重新查询确认：

```powershell
& $CLI editor-unit search "Build_House_A" --limit 20 --json
& $CLI editor-unit delete <container_id> --recursive --dry-run --json
& $CLI editor-unit delete <container_id> --recursive --yes --json
```

重跑时优先按容器路径清理；容器内用确定性名称对账。名字前缀只作辅助标记，不是唯一身份。

## 创建干净的源 ModelUnit

`CreateUnit("ModelUnit")` 可能继承当前选中子树。先清空选择集，创建后清空继承子节点，再挂载目标组件：

```lua
local selection = editor:GetService("Selection")
selection:Set({})

local source = world:CreateUnit("ModelUnit", { Name = "ThingSource" })
source:DestroyChildren()

for _, part in ipairs(parts) do
    part:SetParent(source)
end
```

先清空选择集再创建，是避免继承的关键；`DestroyChildren()` 兜底清理创建时仍带入的子节点。

## 预设

预设适合把重复且结构稳定的场景片段打包成可实例化模块；脚本化搭建可按需混用，不强制使用。

保存源模块：

```lua
local prefabService = editor:GetService("PrefabService")
local ok, prefabId = pcall(function()
    return prefabService:CreatePrefabFromUnit(source)
end)
print("预设", ok, tostring(prefabId))
```

实例化并筛选根：

```lua
local okCreate, units = pcall(function()
    return world:CreateAsset(prefabId, Vector3.New(x, 0, z))
end)

local root = nil
for _, unit in ipairs(units or {}) do
    if unit:GetUnitType() == "ModelUnit" then
        root = unit
        break
    end
end
```

实例化后按当前版本支持的根变换接口设置位置和旋转，再回读。`CreateAsset` 的 `rot` / `scale` 选项不作为唯一保证；预设实例的非均匀缩放优先做变体，不要默认依赖实例缩放。

预设操作不是事务：创建、实例化、删除可能分步执行，失败后没有自动回滚。源模块创建和销毁分开执行；大型预设先小规模试。修改模板用 `{attrKey, attrValue}` 对，例如 `{{"Scale", 2}}`；已有实例是否同步要按当前编辑器能力验证，不要假设自动联动。

### 已验证的预设应用流程

1. 清空选择，创建源 `ModelUnit`。
2. 立即调用 `source:DestroyChildren()`，清理创建时可能继承的子节点。
3. 创建叶子组件，设置外观、物理和静态属性，挂到源模块。
4. 回读直接子组件数量，确认等于目标组件数。
5. 调用 `CreatePrefabFromUnit(source)` 保存，记录 `prefabId`，再销毁源模块。预设标识属于当前地图，不能跨图复用。
6. 用 `CreateAsset(prefabId, position)` 实例化，筛选 `ModelUnit` 根，设置名称、父级和旋转；位置由创建参数给出。
7. 回读实例根：当前编辑器通常会在实例根下额外生成一个 `PresetLink` 子节点，所以直接子组件数通常是源组件数 + 1；以实际回读为准，不要只按源数量断言。
8. 用 `editor-unit transform` 移动实例根，回读一个子组件的世界坐标确认整体跟随；预设实例的非均匀缩放仍需单独验证。

## ModelUnit 整体变换

确认实例根和当前后端能力后，在同一组参数上先预演再执行：

```powershell
& $CLI editor-unit transform <model_unit_id> --position <x>,<y>,<z> --dry-run --json
& $CLI editor-unit transform <model_unit_id> --position <x>,<y>,<z> --yes --json
```

旋转用 `--rotation qx,qy,qz,qw`，缩放用 `--scale sx,sy,sz`；写后检查根变换和代表子件。整体移动不要依赖 Lua `SetProperty("Position")`。需要绕任意圆心旋转时，把父 `ModelUnit` 放在圆心，子组件使用局部 `Position`。

## 脚本化搭建的一次提交

大型新场景每个模块或批次用一份编辑态 Lua，不逐件调用 CLI。构建循环放在编辑器内：

```lua
local world = editor:GetService("World")
local task = editor:GetService("Task")

editor:GetService("Selection"):Set({})
task:Defer(function()
    -- 创建、配置、回读均在编辑器内执行
end)
```

完整配方、尺寸和放置基准计算以及模板见 [scripted-scene-build.md](../visual/scripted-scene-build.md)。

## 保存、试玩和日志

```powershell
& $CLI map save --json
& $CLI play start --json
& $CLI status --json
& $CLI log trace --play-session <play_session> --text
& $CLI play stop --json
```

等待 `editor_state=playing` 和 `in_game_runtime=true` 后再做运行时检查或游戏截图。

## 截图

截图通道、机位和画面边界见 [截图与画面验收](../visual/validation.md#6-截图与画面验收)，以当前 CLI 帮助确认可用参数。场景需要看的结构和通行问题见 [视觉验收](../visual/validation.md) 与 [物理验收](../physical/validation.md)。

## API 口径

- `Quaternion.New(x, y, z, w)` 优先于普通四元数表或欧拉角字符串。
- 回读 `GetPosition()`、`GetScale()` 时优先用 `.x`、`.y`、`.z`；`Rotation` 四元数还读取 `.w`。批量模板兼容大写字段及数组形式的返回值，配方里的位置、缩放和四元数仍按数组下标读取。
- 单件视觉尺寸用 `unit:GetProperty("Size")` 回读；它等于 `Scale × ModelBaseSize`，不是配置里的 `Scale` 本身。
- 当前编辑器编辑态实测 `ModelUnit:GetBoundingBox()` 可能返回 `nil`，不要依赖它读视觉包围盒。单件尺寸用 `GetProperty("Size")`，组合体整体尺寸和中心按实测核对。
- 碰撞体尺寸用 `DebugService:GetUnitCollisionExtent(unit)` 回读，需要先确认单位有有效碰撞体。
- 编辑器 Lua 可能使用定点数；复杂旋转先确认数值类型，不兼容时使用预先计算的 Lua 数据。
