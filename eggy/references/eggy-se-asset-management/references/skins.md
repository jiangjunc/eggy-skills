# 皮肤资产管理

用于识别、盘点、读取、创建、复制和授权皮肤资产。皮肤是 `UnitType = Skin` 的独立资产类型；单位挂载、槽位应用和画面验收不属于资产盘点结论。

## 来源与作用域

| 标识 | 作用域 | 使用要点 |
| --- | --- | --- |
| `official://skin/<id>` | 官方皮肤 | 仅已上架条目可见；需要改字段时先复制成地图皮肤 |
| `map://skin/<uuid>` | 当前地图存档 | 随地图保存；不能作为其他地图的资产标识 |
| `custom://<aid>` | 作者账号云端 | 账号级资产；单位挂载与地图引用另做验收 |

资产类型不能从显示名或 URI 数字推断。确认 `type` 或 `UnitType = Skin` 后，再按皮肤方式读取字段和检查依赖。

## 资产字段

| 字段 | 类型 | 语义 | 使用要点 |
| --- | --- | --- | --- |
| `Name` | String | 皮肤名 | 新建时使用输入名称；存为皮肤预设默认沿用源皮肤名 |
| `MtgID` | String | 模板 mtg id | 形如 `56294_0`；空白皮肤默认 `0_361` |
| `Icon` | String | 预览图资源 | 官方皮多为空或数字形态 |
| `SkinType` | Int | 1=通用，2=模型专属 | 决定 `UsableModelId` 是否参与过滤 |
| `UsableModelId` | String | 可使用模型 | 仅 `SkinType=2` 有值；通用皮为空 |
| `ModelColor1..4` | Color3 | 四个染色区颜色 | 落库存整型；传 `{r,g,b}` 会存成数组，渲染只认整型 |
| `MaterialParam` | MaterialParam | 材质参数覆盖 | 可写键集见 `EditableMaterialAttr` |
| `EditableMaterialAttr` | String[] | 可编辑材质参数名 | 官方皮多为空，云端皮有内容 |
| `EditableMaterialProp` | String[] | 可编辑材质属性名 | 同上 |
| `UsableSubMesh` | Int[] | 绑定皮肤插槽下标 | 空/缺失 = 全槽可用；按模型子网格数定义上界 |
| `TexParam` | `{Tex0,Tex1,Tex2}` | 贴图资源 id | 云端皮常把 `Tex0` 指向 `custom://` 贴图；皮肤换图本质是换这里 |

`SkinId`、`UseSkinList`、`SkinSlots` 和 `MaterialParamList` 是组件挂载侧字段，不属于皮肤资产元数据。引用检查可以读取它们，但只能证明组件引用了该 id，不能证明资产字段完整或能在目标环境加载。

### 候选列表过滤口径

通用桶恒可用；模型专属桶按 `UsableModelId` 匹配；槽位模式下只留单 Submesh 皮肤，再按 `UsableSubMesh` 叠加槽位过滤。API 直写不经过这些规则，资产可用性和画面效果仍需单独验证。

## 检索与读取

- **官方皮肤**：用 `AssetService:ListOfficialAssets("Skin")` 列出当前开放的官方皮肤，核对完整 `official://skin/<id>`、名称和类型。
- **地图皮肤**：遍历 `PrefabService:GetAllPrefabIds()`，按 `map://skin/` 前缀筛选；用 `GetPrefabValue(id, field)` 逐字段读取 `SkinType`、`UsableModelId`、`TexParam`、`MaterialParam` 等。
- **云端皮肤**：`ListCustomAssets("Skin")` 查询本机账号的资产元数据缓存，未登录时返回 0，不代表账号没有皮肤。
- `ListUploadedFolders("Skin")` 不能用于皮肤目录过滤；需要按目录筛选时，读取返回项的 `path` 字段自行处理。
- `GetPrefabValue` 和 `GetAssetById` 读不到云端皮肤的字段内容。编辑器 Lua 侧使用 `AssetService:ExportCustomAsset(裸id, path)` 导出 JSON，再由宿主读取。

云端皮肤导出结构（节选）：

```json
{
  "extra_info": {
    "data": {
      "AssetData": {
        "<AssetRoot>": {
          "Name": "...",
          "SkinType": 1,
          "UsableModelId": "",
          "MtgID": "...",
          "TexParam": {},
          "MaterialParam": {}
        }
      }
    },
    "dependencies": ["custom://<贴图 aid>"]
  }
}
```

`ExportCustomAsset` 只接受裸 id；传入 `custom://<aid>` 会返回失败。`extra_info.dependencies` 是连带授权或预下载要用的依赖清单；编辑器 SDK 没有读文件接口，纯 Lua 拿到的是导出成功与否。

## 创建与复制

- `ChangePrefabValue` 用于修改已有预设，每一项是位置对 `{attrKey, attrValue}`。写成 `{attrKey=..., attrValue=...}` 可能返回 true 但字段不生效。
- 皮肤预设从场景组件生成：把源皮肤写入 `SkinUnit`（或多槽位单位的 `SkinSlots`），调整染色和材质，再在层级面板使用“存为皮肤预设”。该操作会复制源皮肤数据，生成 `map://skin/*`，并把成功处理的组件引用回指到新 id；公开 Lua API 不提供按类型创建空皮肤资产。
- 云端皮肤转地图皮肤走同一入口：先确认组件能加载云端皮肤，再使用“存为皮肤预设”生成新的 `map://skin/*`。
- 通用组件预设使用 `PrefabService:CreatePrefabFromUnit(unit)`：先把场景单位（含子单位树）配置好，再整体保存；参数是 Unit 对象，产物是 `map://preset/*`，不会生成皮肤资产。保存后可复用 `World:CreateAsset` 放置。
- 不要用 `ExportPrefab` + `ImportPrefab` 复制皮肤。同图导入会因 id 冲突重建成 `map://preset/*`，之后不再按皮肤处理。
- 修改已有地图皮肤会影响引用同一 id 的所有组件；需要局部变体时先复制，再修改副本。

通用组件预设的保存方式：

```lua
local world = editor:GetService("World")
local prefabService = editor:GetService("PrefabService")

local source = world:CreateUnit("WorldUnit", { Name = "PropSource" })
-- 配置 source 的字段和子组件
-- 保存后 source 仍留在场景中；仅作模板时按需删除
local prefabId = prefabService:CreatePrefabFromUnit(source)
```

## 云端授权

- 本机编辑器可以渲染私有、未授权的云端皮肤，只需把 id 写入组件；下载和加载由编辑器完成。
- 授权决定其他人或发布后能否看到皮肤。需要对外可见时，把皮肤及其依赖贴图一起授权到当前地图；地图身份由编辑器内部解析，不接受外部传入。
- 授权前检查 `extra_info.dependencies`，避免只授权皮肤本体而缺少贴图依赖。

## 验收

1. 记录实际皮肤 id、来源、`type` 和作用域；显示名和目录不替代 id。
2. 读取 `SkinType`、`UsableModelId`、`UsableSubMesh`、`TexParam`、`MaterialParam` 等目标字段，确认返回值和类型。
3. 云端皮肤确认登录状态、导出结果和 `dependencies`；导出成功不等于字段内容已由宿主读取成功。
4. 新建或复制后重新查询 id 和 `type`，确认仍是皮肤资产；`CreatePrefabFromUnit` 生成的是 `map://preset/*`，不能当作皮肤资产。
5. 检查地图引用时读取挂载侧 `SkinId` / `SkinSlots`，结果只证明引用关系；发布可见性、依赖授权和画面效果分别验收。

## 操作示例

以下脚本覆盖来源枚举、字段读取和皮肤预设创建后的字段写入；皮肤预设本身在层级面板创建。`<...>` 为占位符，按步骤替换后使用。

```lua
local assetService = editor:GetService("AssetService")
local prefabService = editor:GetService("PrefabService")

-- 1) 枚举官方、地图和云端皮肤
local officialSkins = assetService:ListOfficialAssets("Skin")
local mapSkins = {}
for _, id in ipairs(prefabService:GetAllPrefabIds()) do
    if string.sub(id, 1, 11) == "map://skin/" then
        mapSkins[#mapSkins + 1] = id
    end
end
local cloudSkins = assetService:ListCustomAssets("Skin")

-- 2) 读取官方或地图皮肤字段
local skinType = prefabService:GetPrefabValue(mapSkins[1], "SkinType")
local usableModel = prefabService:GetPrefabValue(mapSkins[1], "UsableModelId")
local textureParams = prefabService:GetPrefabValue(mapSkins[1], "TexParam")

-- 3) 读取云端皮肤字段：先导出 JSON，再由宿主读取
-- assetService:ExportCustomAsset("0xxxxxxxx", "D:/tmp/skin.json")

-- 4) 皮肤预设创建：把源皮肤写入 SkinUnit（或多槽位单位的 SkinSlots），
--    调整染色和材质后，在层级面板使用“存为皮肤预设”。
--    创建完成后从组件 SkinId 或资产面板取得新的 map://skin/* id。
local newSkinId = "<存为皮肤预设生成的 id>"
-- 创建后按需修改资产字段
prefabService:ChangePrefabValue(newSkinId, {
    { "Name", "Scene_Skin_01" },
    { "SkinType", 2 },
    { "UsableModelId", "official://mesh/<meshId>" },
})
```
