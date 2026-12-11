# 编辑器状态检查

## 空闲编辑态检查

先用 `editor-instances list` 核对目标实例，再读取状态。`--editor-instance` 可用精确地图名、PID 或 HTTP 端口；多实例必须显式指定，不因默认连接可用就假定目标正确。执行实际操作时沿用同一实例。

```powershell
& $CLI --editor-instance <目标实例> --json status
```

在编辑器执行编辑态操作前，同时核对 `running=true`、`editor_mode="se"`、`is_se_mode=true`、`edit_mode=true`、`in_game_runtime=false`、`editor_state="idle"`；操作涉及地图时，还要核对当前地图身份。

不要根据 `play_session` 是否为空推断试玩状态；开始、重启或停止试玩后都应轮询 `in_game_runtime`，并结合 `edit_mode`、`editor_state` 判断下一步是否可执行。
