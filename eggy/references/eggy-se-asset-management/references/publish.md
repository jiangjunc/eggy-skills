# 资产发布

## 1. 前置条件

1. 按 [空闲编辑态检查](state-awareness.md#空闲编辑态检查) 确认目标实例和编辑状态。
2. 确认编辑器登录账号具备上传权限，并确认已有资源不能满足本次需求。
3. 文件路径使用绝对路径；通过 CLI 内联 Lua 时，Windows 路径优先写正斜杠。
4. 上传会产生云端资产。只在用户明确授权发布时执行，并核对文件、名称、标签和目标账号。能力、参数和返回值以目标版本的公开合同为准。

## 2. CLI 使用异步上传

CLI 或 MCP 的 `exec` 中使用编辑态 `PublishService` 的 `PublishAsync(filePath, info?, callback?)`。按文件后缀分派：`png/jpg/jpeg` 为图片，`mp3/wav` 为音频，`fbx` 为模型，`efx` 为特效。

普通文件可传 `Name`、`Description`、`Tags`；特效仅使用 `Name`。`Alias` 会将映射写入地图数据，只在用户需要地图别名时传递。

比如，一张已确认用于 UI 的本地图片尚未发布，只上传这一张且不登记地图别名。在编辑器内执行：

```lua
local publish = editor:GetService("PublishService")
publish:PublishAsync(
    "C:/assets/avatar.png",
    { Name = "avatar", Tags = { "ui" } },
    function(success, result)
        if success then
            print("PUBLISH_AVATAR_01", result.AssetId, result.Uri, result.Width, result.Height)
        else
            print("PUBLISH_AVATAR_01", result.Operation, result.ErrorCode, result.ErrorMessage)
        end
    end
)
```

每次发布使用本次唯一的日志标记。成功回调返回 `AssetId` 和 `Uri`，图片另含 `Width`、`Height`；失败返回 `Operation`、`ErrorCode`、`ErrorMessage`。CLI 返回执行回包只说明调用已执行，不代表上传完成；可用 `log grep` 查询回调标记。

FBX 会打开模型导入对话框。同一时间只发起一个 FBX 上传，等回调完成后再处理下一个。

## 3. 批量发布与同步限制

在 CLI 或 MCP 的 `exec` 中，不调用 `PublishSync(...)` 或 `PublishAssetsBatch(...)`；同步等待会重入执行通道，当前合同对该上下文返回 `ErrorCode = -4`。从 CLI 批量发布时核对清单、逐项提交异步任务并收齐回执。

仅在支持同步发布的编辑器调用上下文使用 `PublishSync(...)` 或 `PublishAssetsBatch(items)`。批量项用 `Type`、`LocalPath`、`Info`，已导入的网格用 `Type = "mesh"` 与 `MeshName`。批量回执与输入同序，每项包含 `Success` 和 `Result`。超时 `-3` 或回调未到时先查进度、回执及资产列表，不立即重发；部分成功只处理明确失败的项。

## 4. 已导入 mesh

已有明确 `MeshName` 的编辑器网格，使用编辑器提供的发布操作，或在支持同步批量发布的编辑器上下文使用 `PublishAssetsBatch(...)` 的 `mesh` 项。`MeshName` 是已导入资源的目录名，不是 FBX 文件路径。若输入是首次上传的本地 FBX，在 CLI 中按文件走 `PublishAsync(...)`。没有当前公开的 CLI 入口时，不用内部网格上传方法绕过限制。

## 5. 进度与错误

```lua
local publish = editor:GetService("PublishService")
local progress = publish:GetPublishProgress()
print(progress.Progress, progress.StepName, progress.IsPublishing)
print(publish:GetLastPublishError())
```

`GetPublishProgress()` 返回 `{Progress, StepName, IsPublishing}`；`GetLastPublishError()` 在无失败时返回空字符串。

## 6. 验收回执

记录本地文件或 `MeshName`、目标账号、回调状态及实际返回的 `custom://` URI；批量同时保留未完成与失败项。进度结束不等于资源可用，用 [自定义资产盘点](catalog-and-transfer.md#检索与盘点) 核对类型及标识。需要在地图使用时，再验证目标地图能读取资源且代表对象表现正确；不要自行拼接 URI。
