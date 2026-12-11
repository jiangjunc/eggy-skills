# CoreGui 核心控件 API 参考

**目录**

- 获取方式
- CoreGuiType 枚举
- API 方法
- 使用样例
- 错误处理
- 注意事项

CoreGui 用于管理游戏中核心 UI 元素（摇杆、跳跃按钮、技能按钮等）的显隐状态和配置。客户端与服务端均可调用。

---

## 获取方式

```lua
local starterGui = game:GetService("StarterGui")
local CoreGuiType = Enums.CoreGuiType
```

> ⚠️ CoreGui 功能通过 **StarterGui** 服务调用，不需要单独获取 CoreGui 实例。

---

## CoreGuiType 枚举

通过 `Enums.CoreGuiType` 访问。

### 特殊值

| 枚举值 | 说明 |
|--------|------|
| `CoreGuiType.All` | 所有 CoreGui 元素（批量控制用） |

### 控件枚举

| 枚举值 | 说明 |
|--------|------|
| `CoreGuiType.Joystick` | 虚拟摇杆 |
| `CoreGuiType.JumpButton` | 跳跃按钮 |
| `CoreGuiType.RollButton` | 翻滚按钮 |
| `CoreGuiType.RushButton` | 前扑按钮 |
| `CoreGuiType.LiftButton` | 举起按钮 |
| `CoreGuiType.BattleButton` | 决战技按钮 |
| `CoreGuiType.ResetButton` | 复位按钮 |
| `CoreGuiType.CommunicateButton` | 沟通按钮 |
| `CoreGuiType.EmojiButton` | 表情按钮 |

---

## API 方法

### StarterGui:SetCoreGuiEnabled(coreGuiType, enabled)

设置指定 CoreGui 元素的启用状态（显示/隐藏）。

**参数：**
| 参数 | 类型 | 说明 |
|------|------|------|
| `coreGuiType` | `CoreGuiType` | 要设置的 CoreGui 类型 |
| `enabled` | `boolean` | `true` 显示，`false` 隐藏 |

**示例：**
```lua
local starterGui = game:GetService("StarterGui")
local CoreGuiType = Enums.CoreGuiType

-- 隐藏摇杆
starterGui:SetCoreGuiEnabled(CoreGuiType.Joystick, false)

-- 隐藏跳跃按钮
starterGui:SetCoreGuiEnabled(CoreGuiType.JumpButton, false)

-- 隐藏所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(CoreGuiType.All, false)

-- 重新显示所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(CoreGuiType.All, true)
```

---

### StarterGui:GetCoreGuiEnabled(coreGuiType)

获取指定 CoreGui 元素的当前启用状态。

**参数：**
| 参数 | 类型 | 说明 |
|------|------|------|
| `coreGuiType` | `CoreGuiType` | 要查询的 CoreGui 类型 |

**返回值：**
| 类型 | 说明 |
|------|------|
| `boolean` | 该元素是否启用 |

**示例：**
```lua
local isJoystickEnabled = starterGui:GetCoreGuiEnabled(CoreGuiType.Joystick)
print("摇杆状态:", isJoystickEnabled)

-- 查询 All 状态（当任意元素被禁用时返回 false）
local allEnabled = starterGui:GetCoreGuiEnabled(CoreGuiType.All)
```

> 💡 `CoreGuiType.All` 的查询结果会根据所有元素的状态自动计算——只有全部元素都启用时才返回 `true`。

---

## 使用样例

### 观看模式（隐藏操作控件）

```lua
local CoreGuiType = Enums.CoreGuiType
local starterGui = game:GetService("StarterGui")

function enterWatchMode()
    starterGui:SetCoreGuiEnabled(CoreGuiType.Joystick, false)
    starterGui:SetCoreGuiEnabled(CoreGuiType.JumpButton, false)
    starterGui:SetCoreGuiEnabled(CoreGuiType.BattleButton, false)
    -- 保留沟通和表情功能
    starterGui:SetCoreGuiEnabled(CoreGuiType.CommunicateButton, true)
    starterGui:SetCoreGuiEnabled(CoreGuiType.EmojiButton, true)
end
```

### 基础移动模式（只保留摇杆和跳跃）

```lua
function setBasicControlsOnly()
    -- 禁用所有技能按钮
    starterGui:SetCoreGuiEnabled(CoreGuiType.RollButton, false)
    starterGui:SetCoreGuiEnabled(CoreGuiType.RushButton, false)
    starterGui:SetCoreGuiEnabled(CoreGuiType.LiftButton, false)
    starterGui:SetCoreGuiEnabled(CoreGuiType.BattleButton, false)
    -- 保留基础移动和跳跃
    starterGui:SetCoreGuiEnabled(CoreGuiType.Joystick, true)
    starterGui:SetCoreGuiEnabled(CoreGuiType.JumpButton, true)
end
```

### 批量控制

```lua
-- 禁用所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(CoreGuiType.All, false)

-- 检查各元素状态
print("摇杆:", starterGui:GetCoreGuiEnabled(CoreGuiType.Joystick))       -- false
print("跳跃按钮:", starterGui:GetCoreGuiEnabled(CoreGuiType.JumpButton)) -- false

-- 重新启用所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(CoreGuiType.All, true)
```

### 逐个控件禁用与恢复

```lua
local CoreGuiType = Enums.CoreGuiType
local starterGui = game:GetService("StarterGui")

-- 逐个禁用
starterGui:SetCoreGuiEnabled(CoreGuiType.Joystick, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.JumpButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.RollButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.RushButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.LiftButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.BattleButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.ResetButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.CommunicateButton, false)
starterGui:SetCoreGuiEnabled(CoreGuiType.EmojiButton, false)

-- 此时 All 应为 false
print("All状态:", starterGui:GetCoreGuiEnabled(CoreGuiType.All)) -- false

-- 单独恢复摇杆
starterGui:SetCoreGuiEnabled(CoreGuiType.Joystick, true)
print("摇杆:", starterGui:GetCoreGuiEnabled(CoreGuiType.Joystick)) -- true
```

---

## 错误处理

所有方法都包含参数验证。传入无效参数时会抛出错误，建议使用 `pcall` 进行安全调用：

```lua
-- 无效的 CoreGuiType
local success, err = pcall(function()
    starterGui:SetCoreGuiEnabled(999, true)
end)
if not success then
    print("CoreGuiType 验证错误:", err)
end
```

---

## 注意事项

1. **客户端与服务端均可调用**：通过 `game:GetService("StarterGui")` 获取后即可使用。
2. **状态一致性**：`CoreGuiType.All` 的状态会根据所有元素的状态自动更新——设置 `All` 为 `false` 会禁用所有元素，设置为 `true` 会启用所有元素。
3. **参数验证**：所有参数都会进行严格的类型和值验证，传入无效值会抛出错误。