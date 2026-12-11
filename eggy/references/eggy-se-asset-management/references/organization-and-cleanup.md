# 自定义资产整理与清理

## 先核对资产与引用

- 用 [资产盘点](catalog-and-transfer.md#检索与盘点) 固定实际 ID、类型、名称、目录和当前账号。显示名称和目录不能代替资产 ID。
- 在当前编辑器上下文用 `AssetService` 的 `ListReferencedAssets()` 获取引用 URI 列表；结果只作已检查上下文的证据。涉及多张图时逐张检查用户指定的地图，保留未覆盖的地图、预设或运行时引用等不确定项。不把「当前列表没有」当作「所有项目都没用」。
- 只要求清理建议时输出候选清单和理由，不实际重命名、迁移或删除。

## 整理目录和名称

已上传目录按资产类型区分，由账号或服务器共享，不随地图保存。使用 `AssetService` 的 `ListUploadedFolders(resType, callback)` 确认当前目录，成功回调的 `Folders` 项含 `TagId`、`TagName`。

| 操作 | 编辑态 `AssetService` 入口 | 变更后核对 |
| --- | --- | --- |
| 重命名自定义资产 | `RenameAsset(assetId, newName, callback)` | 成功回调的 `AssetId`、`Name`，以及重新查询后的名称 |
| 将资产移入指定目录 | `MoveAssetsToUploadedFolder(resType, folderName, assetIds, callback)` | 目录不存在时会创建；检查回调的 `Moved` 并重新查目录及资产 |

改名和移目录改变的是共享资产元数据，不替换地图引用。不要为了清理目录而改变账号资源的公开权限。

## 处理不可逆的删除

`AssetService` 的 `DeleteAsset(assetId, callback)` 和 `DeleteAssets(assetIds, callback)` 会删除云端和本地自定义资产，不能撤销。仅在已核对引用范围、已列出确切 ID 和影响、且用户明确授权这些目标后执行。不能排除其他地图仍在使用时，只给清理建议或先完成用户批准的替换，不删源资产。导出的 JSON 元数据不作为可恢复备份。

保留回调里的 `Succeeded` 和 `Failed`，逐项复查；回执未到时先盘点实际状态，不盲目重试。不要用「删除目录及资源」代替对选定资产的清理。
