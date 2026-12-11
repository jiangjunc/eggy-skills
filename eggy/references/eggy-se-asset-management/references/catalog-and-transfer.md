# 资产检索、盘点与迁移

## 检索与盘点

资产有类型，使用方式由类型决定。只有预设可以作为资产直接放置到场景中；网格、图片、音频等由相应的组件或属性引用。例如，`official://preset/<id>` 是预设标识，`official://mesh/<id>` 是网格标识，不能互换。

自定义资产统一使用 `custom://<id>`，URI 只包含资产 ID，不编码类型。拿到 URI 后，先从编辑器查询结果的 `type` 字段确认类型，再选择对应的使用方式；盘点时将类型与 ID 或 URI 一起记录。

- **官方资产**：按用途和类型查资产知识库。CLI 查 `asset` 文档集，提供知识检索工具的环境也可使用 `retrieve_knowledge` 查询编辑器官方预设。编辑态 `AssetService` 的 `ListOfficialAssets(assetType)` 可按类型列出已开放的官方资源，例如 `Image`、`Audio` 或 `Mesh`。核对名称、类型和完整 `official://` 标识；资产是否已用于场景，以实际引用回读为准。
- **自定义资产**：先确认编辑器所用账号与资产类型。编辑态 `AssetService` 的 `ListCustomAssets(assetType?, folder?)` 列出当前用户上传的资产，返回项包含 `id`、`name`、`type`、`url`、`path`、`permission`。按目录筛选前先用 `ListUploadedFolders(...)` 加载对应类型的目录缓存。已知 ID 时，用 `GetAssetById(assetId)` 定位，查不到返回 `nil`。`url` 是资源地址，不当作地图中的引用 URI。

```powershell
$CLI docs search "树木" --docset asset --json
```

```lua
local assets = editor:GetService("AssetService")
for _, item in ipairs(assets:ListCustomAssets("Image")) do
    print(item.id, item.type, item.name)
end
```

盘点时至少记录来源、ID 或实际 URI、资产类型、是否看过目标地图中的引用；同名项保留为独立候选。没有检查过的依赖或地图标为待验证，不用资产列表代替引用检查。

皮肤是独立资产类型，来源、字段、云端导出、创建复制和授权按 [皮肤资产管理](skins.md) 处理。

核对已有场景引用时，在[空闲编辑态](state-awareness.md#空闲编辑态检查)用 `editor-unit search` 定位代表组件，再用 `editor-unit get` 核对当前 UnitID、类型和层级，按该类型支持的资源属性回读实际值。例如网格组件可检查：

```powershell
& $CLI editor-unit get-property <unit_id> RenderMeshId --json
& $CLI editor-unit get-property <unit_id> SkinId --json
```

UnitID 只在当前会话内有效；切换或重载地图、切换试玩状态后重新查询。代表组件验证只覆盖该对象，不据此声称全图或其他地图没有引用。

## 导出、导入与跨图复用

1. **先确认是否真要迁移。** 当用户已有自定义 URI，先核对目标能否访问和使用同一资产；能复用就不导出、重传或创建重名资产。地图内 Prefab 的局部 ID 不作为跨图资产标识。
2. **校准来源和目标。** 从自定义资产列表或实际资源确定类型与 `assetId`，记录源图和需要验证的依赖。确认导出目录可写、文件不会误覆盖；导入前确认目标地图、授权范围和同名冲突处理。
3. **迁移自定义资产元数据。** `AssetService` 的 `ExportCustomAsset(assetId, exportPath)` 导出 JSON 元数据并返回是否成功；`ImportCustomAsset(jsonPath)` 导入元数据并返回实际资源 ID，失败返回空字符串。JSON 元数据不是原始文件备份，也不能代替图片、音频或 FBX 的上传。
4. **核对结果再改引用。** 另查目标资产的实际标识、类型、关联资源和权限，到目标地图检查代表对象的外观或行为。保留源 ID 与目标 ID 的对应关系，不假设导入会保持原 ID、自动带齐依赖或重写场景引用。只有用户要求替换时才逐项修改并在保存后回读。

无法确认目标能完整使用时，分别记录已导出、已导入、缺少依赖和未验收的引用。迁移或替换失败不自动删除源资产。
