# 编辑器详细状态检测

## 基础：CLI 连接状态，编辑时/试玩时

```cmd
$CLI status
```

实际输出里除基础布尔位外，还会带地图与试玩会话信息，例如：

```text
Editor Status:
  Running          True
  Edit Mode        True
  In Game Runtime  False
  Map Name         demo_map
  Map ID           1234567890abcdef
  author_id        abcdef123456
  editor_mode      fs
  play_session
```

| 字段 | 含义 |
|---|---|
| `Running` | CLI 与编辑器连接状态 |
| `Edit Mode` | 是否在编辑模式 |
| `In Game Runtime` | 是否在试玩模式 |
| `editor_mode` | 编辑器类型；实际返回 `fs` / `se` |
| `editor_state` | 当前编辑器阶段；场景写操作要求为 `idle` |
| `play_session` | 最近一次或当前试玩会话 ID；可配合 `log latest --play-session <id>` / `log trace --play-session <id>` 过滤日志 |
| `Map Name` | 当前地图名称 |
| `Map ID` | 当前地图 ID |
| `author_id` | 当前地图作者 ID |

判断当前是否在试玩时，以 `In Game Runtime` / JSON 字段 `in_game_runtime` 为准。`play_session` 在停止试玩后可能继续保留，不能用它是否为空推断当前状态。

## 编辑时详细状态

| 状态 | 指令 |
|--|--|
| UI 编辑模式 | `$CLI exec --platform editor "return EditorAPI.is_in_eui_edit_mode()"` |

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
