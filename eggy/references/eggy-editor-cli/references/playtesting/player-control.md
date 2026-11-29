# 调试时玩家操控指南

> ⚠️ **所有玩家操控操作必须在 `in_game_runtime == true`（试玩中）时执行。**
> `$CLI status` 确认试玩中（`in_game_runtime: True`）；编辑时无法访问游戏内玩家对象。

## 引号规则

试玩命令统一使用 `exec --platform lockstep "<lua>"`。
外层命令用双引号，Lua 内字符串统一用单引号；`lockstep` 在 FS 中是 execute-only，不返回值。需要观测结果时请 `print(...)` 后用 `$CLI log ...` 读取，不再需要旧侧信道方案里的额外嵌套引号或 `[[ ]]` 包裹规则。

```cmd
# 查询值：打印后从日志读取
$CLI exec --platform lockstep "print(GameAPI.get_all_roles())"

# 带字符串参数：外层双引号，Lua 内单引号
$CLI exec --platform lockstep "LuaAPI.global_send_custom_event('GAME_START', nil)"
```

> 说明：以下示例默认 `--platform lockstep` 上下文可直接访问 `GameAPI` / `LuaAPI` 等运行时全局对象；若实际环境不可用，需要反馈该上下文能力差异。

---

## 获取玩家状态快照

> 因 `lockstep` 不返回值，下列快照示例统一通过 `print` 输出，再配合 `$CLI log latest --play-session <id>` 或不带平台参数的 `$CLI log tail` 查看。

```cmd
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; print({pos = u.get_position(), hp = u.get_life and u.get_life() or -1, hp_max = u.get_life_max and u.get_life_max() or -1, is_dead = u.is_die_status and u.is_die_status() or false})"
```

- 输出 `NO_ROLES`：游戏中没有玩家
- 输出 `NO_UNIT`：玩家控制单位未初始化
- 正常情况：日志输出包含 `pos` / `hp` / `hp_max` / `is_dead` 的 table

---

## 玩家移动操控

| 模式 | 适用场景 | Lua API | 触发沿途碰撞 |
|------|---------|---------|:----------:|
| **瞬移** | 快速定位到测试点 | `unit.set_position(math.Vector3(x, y, z))` | ❌ |
| **物理移动** | 测试触发区域、碰撞逻辑 | `unit.cmd_move_to_pos(math.Vector3(x, y, z), duration)` ⚠️ `duration` 必须为**浮点数** | ✅ |

### 瞬移示例

```cmd
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; u.set_position(math.Vector3(10, 2, -5))"
```

### 物理移动示例

```cmd
# 让玩家物理移动到 (10, 0, 20)，持续 5 秒
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; u.cmd_move_to_pos(math.Vector3(10, 0, 20), 5)"
```

---

## 玩家动作速查表

| 动作 | Lua API | 说明 |
|------|---------|------|
| **跳跃** | `unit.jump()` | 触发跳跃，需在地面上才有效 |
| **冲刺/飞扑** | `unit.cmd_rush()` | 触发冲刺动作 |
| **抬举** | `unit.cmd_lift()` | 触发抬举动作 |

### 跳跃示例

```cmd
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; u.jump()"
```

---

## 自定义事件广播

绕过物理输入层直接触发游戏内逻辑，用于模拟触发区域进入、UI 按钮点击等场景。

### 广播无数据事件

```cmd
$CLI exec --platform lockstep "LuaAPI.global_send_custom_event('GAME_START', nil)"
```

### 广播带数据事件

```cmd
# 模拟玩家拾取金币（携带 coinId=42）
$CLI exec --platform lockstep "local d = dict(); d.set(d, 'coinId', 42); LuaAPI.global_send_custom_event('coin_picked', d)"
```

**dict 构造模板（多个键值）：**
```cmd
$CLI exec --platform lockstep "local d = dict(); d.set(d, 'key1', value1); d.set(d, 'key2', value2); LuaAPI.global_send_custom_event('EVENT_NAME', d)"
```

> ⚠️ 事件名称必须与游戏内 `LuaAPI.global_register_trigger_event({EVENT.CUSTOM_EVENT, "EVENT_NAME"}, ...)` 注册的名称完全一致。

---

## 完整操控流程示例

**场景：将玩家传送到终点并验证到达**

```cmd
# 1. 确认处于试玩模式（In Game Runtime: True）
$CLI status

# 2. 获取当前位置（确认基准值）
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; print(u.get_position())"

# 3. 瞬移到终点坐标 (100, 2, 50)
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; u.set_position(math.Vector3(100, 2, 50))"

# 4. 再次查询位置，验证已到达目标坐标
$CLI exec --platform lockstep "local roles = GameAPI.get_all_roles(); if not roles or #roles == 0 then print('NO_ROLES'); return end; local u = roles[1].get_ctrl_unit(); if not u then print('NO_UNIT'); return end; print(u.get_position())"
```
