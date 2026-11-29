---
name: eggy-se-editor-cli-publish
description: |
  蛋仔编辑器资产发布技能。通过当前公开的 Publish Service 上传本地图片、音频、FBX、已导入 mesh 或特效，并取得 custom:// URI。
---

# 编辑器资产发布（Publish）

## 1. 前置条件

1. 用 `$CLI status --json` 确认编辑器在线、`edit_mode=true`、`in_game_runtime=false`。
2. 已登录并具备上传权限。
3. 文件路径使用绝对路径；通过 CLI 内联 Lua 时，Windows 路径优先写正斜杠。
4. 上传会产生云端资产，是外部写操作；执行前确认文件、名称、标签和目标账号。

```lua
local Publish = editor:GetService("PublishService")
```

## 2. 统一上传入口

### PublishAsync

`PublishAsync(filePath, info, callback)` 按后缀分派：

- `png/jpg/jpeg`：图片
- `mp3/wav`：音频
- `fbx`：FBX 导入并上传

`info` 使用 PascalCase 字段：`Name`、`Description`、`Tags`。`Name` 省略时默认取文件名（不含后缀）。

```lua
editor:GetService("PublishService"):PublishAsync(
    "C:/assets/avatar.png",
    { Name = "avatar", Tags = {"ui"} },
    function(ok, result)
        if ok then
            print(result.AssetId, result.Uri)
            if result.data then
                print(result.data.Width, result.data.Height)
            end
        else
            print(result.Operation, result.ErrorCode, result.ErrorMessage)
        end
    end
)
```

成功结果为 `{AssetId, Uri, data}`。仅图片的 `data` 含 `{Width, Height}`；不要读取旧写法 `result.Width` / `result.Height`。

FBX 会弹出 ModelFileDialog 完成截图，并占用全局 FBX 上传标记。同一时间只发起一个 FBX 上传；回调完成后再处理下一个。图片和音频不受该 FBX 守卫限制。

### PublishSync

`PublishSync(filePath, info?)` 同样支持图片、音频和 FBX，并同步返回结果。

```powershell
$CLI exec "local r=editor:GetService('PublishService'):PublishSync('C:/assets/a.png', {Name='a'}); if r.AssetId then print(r.Uri, r.data and r.data.Width) else print(r.ErrorCode, r.ErrorMessage) end"
```

```lua
local result = editor:GetService("PublishService"):PublishSync(
    "C:/assets/model.fbx",
    { Name = "model" }
)

if result.AssetId then
    print(result.Uri)
else
    print(result.Operation, result.ErrorCode, result.ErrorMessage)
end
```

失败结果为 `{Operation, ErrorCode, ErrorMessage}`；同步超时的 `ErrorCode` 为 `-3`。

CLI 单次操作优先 `PublishSync`，因为返回值直接位于本次执行中。长耗时任务或需要进度/UI 响应时使用异步版，并在回调打印唯一标记后通过 `$CLI log grep` 查询。

## 3. 批量发布

当前官方概述提到 `PublishAssetsBatch`，当前目标 Editor 实例也能探测到该函数，但公开方法正文没有给出稳定签名。因此新自动化默认逐项调用已完整公开的 `PublishSync`，并逐项保留结果：

```lua
local Publish = editor:GetService("PublishService")
local items = {
    { FilePath = "C:/assets/a.png", Info = {Name = "a"} },
    { FilePath = "C:/assets/b.mp3", Info = {Name = "b"} },
}

local results = {}
for index, item in ipairs(items) do
    results[index] = Publish:PublishSync(item.FilePath, item.Info)
    local result = results[index]
    print("PUBLISH_ITEM", index, result.Uri or result.ErrorMessage)
end
```

只有在目标版本完成签名验证后，才可把 `PublishAssetsBatch` 当作版本绑定扩展使用；不得仅凭旧文档中的 `{{FilePath, Info}, ...}` 签名生成代码。

## 4. 已导入 mesh

已通过编辑器导入、且有明确 `meshName` 的资产可使用：

- `PublishMesh(meshName, info, callback)`
- `PublishMeshSync(meshName, info?)`

```lua
local result = editor:GetService("PublishService"):PublishMeshSync(
    "my_mesh",
    { Name = "my_mesh", Tags = {"environment"} }
)
print(result.Uri or result.ErrorMessage)
```

这两个入口按 `meshName` 工作，不接收 FBX 文件路径。首次从 FBX 导入并上传使用 `PublishAsync` 或 `PublishSync`。

## 5. 进度与错误

```lua
local Publish = editor:GetService("PublishService")
local progress = Publish:GetPublishProgress()
print(progress.Progress, progress.StepName, progress.IsPublishing)
print(Publish:GetLastPublishError())
```

`GetPublishProgress()` 返回 `{Progress, StepName, IsPublishing}`；`GetLastPublishError()` 在无失败时返回空字符串。不要再把进度接口描述成“仅图片子服务”。

## 6. 特效与自定义资产

特效上传属于 `PublishService`；自定义资产的导入、导出和列表属于 `AssetService`：

- `PublishService:UploadEffect(filePath, nickName?, callback?)`
- `AssetService:ExportCustomAsset(assetId, exportPath)`
- `AssetService:ImportCustomAsset(jsonPath)`
- `AssetService:ListCustomAssets(assetType)`

```lua
editor:GetService("PublishService"):UploadEffect(
    "C:/assets/hit.efx",
    "hit",
    function(ok, message)
        print(ok, message)
    end
)
```

`UploadEffect` 成功时回调的 `message` 是 assetId，失败时是错误信息；它不是 `{AssetId, Uri}` 结果表。

```lua
local Asset = editor:GetService("AssetService")
for _, item in ipairs(Asset:ListCustomAssets("picture")) do
    print(item.asset_id, item.name)
end
```

`ListCustomAssets` 项使用 snake_case 元数据字段，例如 `asset_id`、`asset_type`、`name`、`file_url`。

## 7. 验收清单

1. 服务名为 `editor:GetService("PublishService")`，方法在当前公开页存在。
2. 文件路径为已确认的绝对路径，扩展名受目标入口支持。
3. `info` 使用 PascalCase：`Name` / `Description` / `Tags`。
4. 统一上传成功结果按 `{AssetId, Uri, data}` 读取；图片尺寸位于 `data`。
5. 同步与异步失败均检查 `ErrorCode` 和 `ErrorMessage`。
6. FBX 串行执行，等待上一项完成；不再声称同步入口不支持 FBX。
7. 已导入 mesh 使用 `meshName`，不把文件路径传给 `PublishMesh*`。
8. 批量默认逐项走公开接口；版本绑定扩展先做目标实例能力和签名验证。
9. 上传后保存实际返回的 `custom://` URI，不自行拼接或猜测资产 ID。
