# 创建 Unit 与加载资产

Unit 类型、属性和资源 URI 必须先确认：用当前环境的知识库检索工具查询 `eggy_se_game_api` / `eggy_se_official_presets`，没有检索工具时用 `$CLI docs search "<关键词>" --docset game-api` / `--docset asset`。不要根据旧示例补造接口或资源 ID。

选用官方资源（单位 / 模型 / 特效 / 图片 / 时装）时，先按编号到技能包内 `official-assets/` 的对应 CSV 取预览图并打开确认外观，再落到代码里的 ID；预览为空时说明官方无图，不要凭名称猜。清单与流程见 [官方资产目录 official-assets](../../_shared/asset-catalog.md)。

## 1. 先按目标选接口

| 目标 | 当前接口 | 结果与注意事项 |
|---|---|---|
| 创建一个 Unit | `World:CreateUnit(unitType, values)` | 返回一个 Unit；未传 `Parent` 时挂到当前 `World` |
| 创建一个 Unit 并显式控制归属 | `game:CreateUnit(unitType, values)` | 返回一个 Unit；创建时显式传 `Parent`，避免生成游离对象 |
| 实例化一组预制 Unit | `World:CreateAsset(assetId)` | 返回 Unit 数组；适合已确认的 Unit 资产 URI |
| 同步加载 Unit 资产 | `AssetService:LoadUnitAsset(uri)` | 返回 Unit 数组，`units[1]` 为根；根默认游离 |
| 异步加载 Unit 资产 | `AssetService:LoadUnitAssetAsync(uri, callback)` | 回调参数为 `(ok, units)`；根默认游离 |
| 加载数据资产 | `AssetService:LoadDataAsset*` | 用于数据资源，不创建场景 Unit |
| 提前下载资源 | `AssetService:PreloadAsync(uriList, callback)` | 只预加载，不创建 Unit |

公开文档中没有 `World:CreateUnitAsync`。`custom://` URI 并不改变 `World:CreateUnit` 的接口名称；是否需要预加载或使用 `LoadUnitAssetAsync`，取决于资源类型与加载目标，而不是仅凭 URI 前缀判断。`game:CreateUnit` 也是当前公开入口，适合需要显式指定 `Parent` 的场景；常规场景创建优先使用语义更明确的 `World:CreateUnit`。

## 2. 创建单个 Unit

`World:CreateUnit(unitType, values)` 的 `values` 是初始化属性表。属性名、类型和读写权限必须以目标 Unit 的当前 API 页为准。

```lua
local World = game:GetService("World")

local box = World:CreateUnit("WorldUnit", {
    Name = "Box",
    Position = Vector3.New(0, 10, 0),
    RenderMeshId = "official://mesh/59268",
})
```

- 未指定 `Parent` 时，`World:CreateUnit` 会把 Unit 放进当前 `World`。
- 要挂到某个场景节点，创建时显式传 `Parent = parentUnit`。
- `Position`、`Rotation`、`CFrame`、`RenderMeshId` 等并非所有 Unit 都有；先查具体类型。
- `BodyType = Static` 的物体不适合运行时移动；脚本驱动移动应选当前 API 支持的可移动 BodyType。

## 3. 加载 Unit 资产

`LoadUnitAsset*` 返回资产内所有 Unit，`units[1]` 是根。根 Unit 初始不在场景树中；需要显示、同步或参与物理时，必须设置根的 `Parent`。

```lua
local AssetService = game:GetService("AssetService")
local World = game:GetService("World")

local units = AssetService:LoadUnitAsset("official://preset/20001")
local root = units[1]
root.Position = Vector3.New(0, 10, 0)
root.Parent = World
```

异步版本通过回调交付结果，不要求调用方位于协程：

```lua
AssetService:LoadUnitAssetAsync(customPresetUri, function(ok, units)
    if not ok or not units or not units[1] then
        return
    end

    local root = units[1]
    root.Position = Vector3.New(0, 10, 0)
    root.Parent = World
end)
```

`customPresetUri` 必须来自已查询、已选择或由上层配置传入的真实资源 URI，不能在生成代码时编造。

## 4. 预加载资源

若玩法需要提前下载一组资源，用 `PreloadAsync`；它不会返回或创建 Unit：

```lua
AssetService:PreloadAsync(resourceUris, function(ok)
    if not ok then
        warn("资源预加载失败")
    end
end)
```

需要在预加载完成后继续执行的逻辑，应放在回调中或由回调更新明确的加载状态。

## 5. EffectUnit

当前公开创建方式是 `World:CreateUnit("EffectUnit", values)`，不存在公开的 `World:CreateEffect`。`EffectId` 是字符串 URI；位置、旋转、缩放和显示状态使用 `EffectUnit` 当前公开属性或方法。

```lua
local function PlayEffect(effectUri, position, duration)
    local effect = World:CreateUnit("EffectUnit", {
        EffectId = effectUri,
        Position = position,
        Duration = duration,
        Visible = true,
    })

    -- Duration 只控制特效时长，不要假设它一定销毁 Unit。
    Task:Delay(duration, function()
        if effect and effect.Parent then
            effect:Destroy()
        end
    end)
    return effect
end
```

优先复用编辑器中已配置好的 `EffectUnit`。若必须动态创建，`effectUri` 应由已验证配置传入；不要把 `preset` URI 当成 `EffectId`，也不要写裸数字。

## 6. 验收清单

1. 只使用当前公开的 `game:CreateUnit`、`World:CreateUnit`、`World:CreateAsset` 和 `AssetService:Load*` / `PreloadAsync`。
2. 不生成当前公开文档不存在的 `World:CreateUnitAsync` 或 `World:CreateEffect`。
3. `LoadUnitAsset*` 的结果按数组处理，并确保根 Unit 挂入需要的容器。
4. `custom://` / `official://` URI 均来自查询结果、编辑器选择或上层配置，不编造 ID。
5. 初始化属性与后续方法均在目标 Unit 的当前 API 页存在，类型完全匹配。
6. 临时 Unit、事件连接和预加载失败分支都有明确的生命周期处理。
