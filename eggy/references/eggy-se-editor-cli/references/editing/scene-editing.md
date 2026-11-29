# 场景编辑

## 1. 前置检查

任何场景操作前先确认目标编辑器在线并处于空闲编辑模式：

```powershell
$CLI status --json
```

至少满足：

- `running = true`
- `editor_mode = "se"`
- `is_se_mode = true`
- `edit_mode = true`
- `in_game_runtime = false`
- `editor_state = "idle"`

多实例环境通过 `--editor-instance <地图名|map_id|pid|HTTP端口>` 明确目标。`play_session` 可能保留最近一次会话 ID，不参与编辑状态判断。

## 2. 首选操作路径

场景 Unit 的查询和写入优先使用 `editor-unit` 命令组。先读取当前编辑器实际能力：

```powershell
$CLI editor-unit capabilities --json
```

`editor-unit` 只允许在编辑模式运行。UnitID 仅在当前地图加载会话内有效；地图加载、重载以及试玩开始或重启后都必须重新查询，不得将 UnitID 持久化。

### 查询 Unit

```powershell
$CLI editor-unit list --limit 50 --json
$CLI editor-unit search "Tree" --limit 50 --json
$CLI editor-unit get <unit_id> --json
$CLI editor-unit selected --json
```

- 大场景使用 `--offset` 与 `--limit` 分页，单页最多 200 条。
- 名称可能重复；写操作前用 `get` 核对 UnitID、名称、类型和层级。
- `list` / `search` 可按 `--name`、`--type`、`--parent` 缩小范围。

### 创建 Unit

资产 ID 必须来自用户输入、编辑器结果或 `asset` docset。

选中前先看预览图：从 `docs search` 拿到候选编号后，先到技能包内 `official-assets/` 的对应 CSV（世界单位 `worldunit.csv`、特效 `effectunit.csv`、模型 `model.csv`、图片 `image.csv`、时装 `fashion_*.csv`）按编号打开 `预览` 图，确认形态、颜色、风格与尺寸感符合需求，再落 `official://` 资产 ID；预览为空说明官方无图，不要凭名称猜。清单与流程见 [官方资产目录 official-assets](../../../_shared/asset-catalog.md)。

```powershell
$CLI docs search "树木" --docset asset --json
$CLI editor-unit create official://preset/103582 --position 0,3,0 --dry-run --json
$CLI editor-unit create official://preset/103582 --position 0,3,0 --yes --json
```

SE 创建支持 `--position x,y,z`、`--rotation x,y,z,w` 与单结果 `--name`。不要在 SE 使用 `--scale`；CLI 会以 `EDITOR_UNIT_SE_SCALE_UNSAFE` 拒绝该操作。

### 修改 Unit

以下需要确认的写操作先执行 `--dry-run --json`，检查目标与计划后再改用 `--yes --json`：

```powershell
$CLI editor-unit rename <unit_id> Tree_A --dry-run --json
$CLI editor-unit rename <unit_id> Tree_A --yes --json

$CLI editor-unit transform <unit_id> --position 0,5,0 --dry-run --json
$CLI editor-unit transform <unit_id> --position 0,5,0 --yes --json

$CLI editor-unit get-property <unit_id> <property> --json
$CLI editor-unit set-property <unit_id> <property> <json_value> --dry-run --json
$CLI editor-unit set-property <unit_id> <property> <json_value> --yes --json

$CLI editor-unit reparent <unit_id> <parent_unit_id> --dry-run --json
$CLI editor-unit reparent <unit_id> root --yes --json
```

`set-property` 的值必须是合法 JSON，`UnitId` 本身不可修改。SE 的 `transform` 不支持缩放。

### 选择与删除

```powershell
$CLI editor-unit select <unit_id> --json
$CLI editor-unit select <unit_id> --mode add --json
$CLI editor-unit select --clear --json

$CLI editor-unit delete <unit_id> --dry-run --json
$CLI editor-unit delete <unit_id> --yes --json
$CLI editor-unit delete <unit_id> --recursive --yes --json
```

包含子 Unit 的 SE 目标必须显式使用 `--recursive`。删除前先展示目标层级并取得确认；删除后重新 `search` 或 `get`，确认目标已不存在。

## 3. Editor Lua 补充路径

仅在 `editor-unit capabilities --json` 明确当前操作不受支持，或需要组合只读查询时，才使用 `$CLI exec --platform editor` 调用公开 Editor Lua API。调用前通过 `editor-api` docset 核对服务、方法、属性和值类型：

```powershell
$CLI docs search "World GetDescendants" --docset editor-api --json
$CLI exec --platform editor --json "local w=editor:GetService('World'); local u=w:FindFirstChild('Tree_A'); if u then local i=u:GetUnitInfo(); return {name=i.name, unitId=i.unitId, unitType=i.unitType} end"
```

`editor` 会尝试同步求值，也可能回退到 execute-only。必须读取 JSON 中的 `execution_mode`；发生回退时，通过唯一 `print` 标记和 `log grep` 验证结果。

常用公开服务与方法：

| 服务 | 只读能力 | 写入能力 |
|---|---|---|
| `World` | `FindFirstChild`、`GetDescendants` | `CreateAsset` |
| `Unit` | `GetProperty`、`GetAttribute`、`GetName`、`GetUnitType`、`GetChildren`、`GetDescendants`、`FindFirstChild`、`GetUnitInfo` | `SetProperty`、`SetAttribute`、`SetName`、`SetParent` |
| `SelectionService` | `Get` | `Set`、`Add`、`Remove` |

`SetAttribute` 只写预设或 Unit KV 中已经定义且类型兼容的字段。位置、旋转等属性名与值类型必须以 `editor-api` 查询结果为准。

## 4. 空间、资产与批量操作

- 坐标采用左手系：X 向右、Y 向上、Z 向前。
- CLI 位置使用 `x,y,z`，旋转使用四元数 `x,y,z,w`。
- 资产 ID 来自 `asset` docset、编辑器结果或用户输入，不凭记忆填写。
- 大批操作拆成可核对的小批次；每批写入后重新查询实际状态。
- 名称和类型不能作为永久身份；每次写入都以当前加载会话查询到的 UnitID 为准。

## 5. 验收清单

1. `status --json` 证明目标实例为 SE 空闲编辑模式。
2. `editor-unit capabilities --json` 已确认当前能力边界。
3. UnitID 来自当前地图加载会话；加载、重载或试玩开始、重启后已重新查询。
4. 写操作先通过 `--dry-run --json` 审阅，再使用 `--yes --json` 执行。
5. 含子 Unit 的删除显式使用 `--recursive`，并在执行前确认目标层级。
6. 资产 ID、属性名和值类型均来自当前文档、编辑器结果或用户输入。
7. 写后重新使用 `get`、`search` 或对应只读命令验证；失败时停止后续步骤并报告已完成变更。

## 单位属性 JSON 编辑（结构化读写/批量）

属性读写/批量改/自定义 KV 的统一入口见 [unit-attr-json.md](unit-attr-json.md)。
