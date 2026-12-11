# 编辑器详细状态检测

## 基础：CLI 连接状态，编辑时/试玩时

```bash
$CLI status
```

- 如需指定目标实例，可在 `status` 前加 `--editor-instance <地图名|map_id|pid|http port>`；`--server` 只是隐藏兼容别名、`--host`/`--port` 是指定端点的诊断用法（不参与实例身份选择）
- `--timeout` 默认 5 秒；`--json` 可取结构化结果
- `log` 子命令离线读文件，不受这些全局选项影响

- `Running`：CLI 与编辑器连接状态
- `Edit Mode`：是否在编辑模式
- `In Game Runtime`：是否在试玩模式

`status --json` 的关键字段如下：

| 字段 | 用途 |
|---|---|
| `editor_mode` | 编辑器模式：状态同步编辑器为 `"se"`，帧同步编辑器为 `"fs"` |
| `is_se_mode` | 是否为状态同步模式 |
| `editor_state` | 当前编辑器阶段；场景写操作要求为 `"idle"` |
| `edit_mode` | 是否处于可编辑状态 |
| `in_game_runtime` | 是否存在正在运行的试玩环境；这是判断当前试玩状态的权威字段 |
| `play_session` | 最近一次或当前试玩会话 ID，可在停止试玩后继续保留 |

不要根据 `play_session` 是否为空推断试玩状态；开始、重启或停止试玩后都应轮询 `in_game_runtime`，并结合 `edit_mode`、`editor_state` 判断下一步是否可执行。

## 空闲编辑态检查

对目标实例读取 `status --json`。在编辑器执行编辑态操作前，同时核对 `running=true`、`editor_mode="se"`、`is_se_mode=true`、`edit_mode=true`、`in_game_runtime=false`、`editor_state="idle"`；操作涉及地图时，还要核对当前地图身份。多实例环境显式指定 `--editor-instance`，不要因默认连接可用就假定目标正确。

## 连接失败与超时

### 触发条件（命中任一即认定为失败）

执行 `$CLI status` 时，出现以下任一情形即判定为「连接失败」：

- CLI 退出码非 0（exit code ≠ 0）
- 输出未包含健康的 `Running` 字段，或 `Running` 不为 `True`
- 输出包含连接类关键字：`Connection timed out` / `Connection refused` / `Cannot connect to ws://localhost` / `WS connect failed`
- 输出为空，或 CLI 进程异常退出

> 不论命中哪条，都**只**按下述流程输出给开发者，**禁止**自行补充其他推测。

### 行为约束（强制）

1. 见到失败，立即按下述 Tips 输出，**不得**先做「我会帮你…/可能是…/建议检查…」等展开性推测
2. **禁止**自行归纳失败原因，典型禁止项：端口被占用 / 地图未加载 / 防火墙拦截 / 网络繁忙 等
3. 在二次 `$CLI status` 复测前，不得在 Tips 之外追加额外动作建议
4. 已完成重启仍失败时，按 §「重试仍失败」处理，**禁止**在补充信息到位前继续猜测

### Tips（直接输出给开发者）

请尝试按以下顺序操作：

1. 关闭编辑器
2. 关闭 VSCode
3. 重新打开编辑器并加载地图
4. 重新打开 VSCode 并加载项目
5. 重试 `$CLI status`，确认 `Running: True`

### 重试仍失败

若上述 5 步完成后再测 `$CLI status` 仍失败，才请开发者补充：

- `$CLI --help` 的退出码与输出（验证 CLI 进程本身是否健康）
- 最近是否切换网络 / 休眠 / 更新编辑器

补充信息到位后再处理，**禁止**在补充信息到位前进一步猜测或建议。
