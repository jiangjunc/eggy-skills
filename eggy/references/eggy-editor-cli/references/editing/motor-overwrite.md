# 运动器 MotorList 覆盖式编辑（FS）

运动器使用**全量覆盖**：读整个 `MotorList`，改完整列表，再一次性写回。服务端会校验、diff、映射到原生马达指令，并分组回滚；Agent 不需要操作 index。

## 读

- `get_unit_json(unit_id)`：`values.MotorList` 是当前完整数组。
- `get_unit_attr_schema(unit_id, '["MotorList"]')`：
  - `motor_schema`：每个运动器字段的 `title / type / default / constraints / enum`。
  - `effect_summary`：全局运动效果摘要，`motors[].index / MotorType / IsActive / IsCycle / BackTracking / T0 / ActiveCDTime`，用于先理解再改。

## 写

```json
{"MotorList": [
  {"MotorType": 0, "IsActive": true, "IsCycle": true, "BackTracking": true,
   "HalfCycleTime": 1.5, "LinearVelocity": [3, 0, 2], "T0": 0}
]}
```

调用：

```lua
EditorAPI.edit_unit_attrs(unit_id, '{"MotorList":[...]}')
```

返回 `applied[].final` 是写后实际完整列表，可自检。

## 常用字段

| 字段 | 含义 |
|---|---|
| `MotorType` | 运动类型：0=匀速直线，1=匀速圆周，2=单摆，3=Linear Speed Alteration，4=Follow Path |
| `IsActive` | 是否激活 |
| `IsCycle` | 是否周期运动 |
| `BackTracking` | 到达后是否返程 |
| `HalfCycleTime` | 单程时长 |
| `LinearVelocity` | 直线运动速度向量 |
| `AngularVelocity` | 角速度向量 |
| `CoordType` | 坐标系：0=局部空间，1=世界空间 |
| `PathPoints` | Follow Path 的路径点（列表） |
| `ActiveEventName / PauseEventName / BackEventName` | 事件驱动开启/暂停/返程 |

## 复杂运动示例：来回往复 + 周期循环

```json
{"MotorList": [
  {"MotorType": 0, "IsActive": true, "IsCycle": true, "BackTracking": true,
   "CoordType": 0, "HalfCycleTime": 1.2, "LinearVelocity": [0, 0, 4], "T0": 0}
]}
```

> 规则：Agent 必须先从 `motor_schema` 取字段名/枚举/范围；写 `MotorList` 时允许省略字段，服务端用默认值补齐；未知字段会整体拒绝。
