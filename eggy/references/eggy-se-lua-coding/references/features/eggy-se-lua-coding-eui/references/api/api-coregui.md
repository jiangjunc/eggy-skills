# CoreGui 核心控件 API 参考

CoreGui 用于管理游戏中核心 UI 元素（摇杆、跳跃按钮、技能按钮等）的显隐状态和配置。当前官方示例要求在客户端调用。

---

## 获取方式

```lua
local starterGui = game:GetService("StarterGui")
```

> ⚠️ CoreGui 功能通过 **StarterGui** 服务调用，不需要单独获取 CoreGui 实例。

---

## CoreGuiType 枚举

通过 `Enums.CoreGuiType` 访问。

### 特殊值

| 枚举值 | 说明 |
|--------|------|
| `Enums.CoreGuiType.All` | 所有 CoreGui 元素（批量控制用） |

### 控件枚举

| 枚举值 | 说明 |
|--------|------|
| `Enums.CoreGuiType.Joystick` | 虚拟摇杆 |
| `Enums.CoreGuiType.JumpButton` | 跳跃按钮 |
| `Enums.CoreGuiType.RollButton` | 翻滚按钮 |
| `Enums.CoreGuiType.RushButton` | 前扑按钮 |
| `Enums.CoreGuiType.LiftButton` | 举起按钮 |
| `Enums.CoreGuiType.BattleButton` | 决战技按钮 |
| `Enums.CoreGuiType.ResetButton` | 复位按钮 |
| `Enums.CoreGuiType.CommunicateButton` | 沟通按钮 |
| `Enums.CoreGuiType.EmojiButton` | 表情按钮 |
| `Enums.CoreGuiType.PlayerList` | 玩家列表 |
| `Enums.CoreGuiType.Health` | 生命值界面 |
| `Enums.CoreGuiType.Backpack` | 背包 |
| `Enums.CoreGuiType.Chat` | 聊天框 |
| `Enums.CoreGuiType.TopbarContainer` | 顶部栏容器 |
| `Enums.CoreGuiType.EscapeMenu` | 退出菜单 |
| `Enums.CoreGuiType.ControlBar` | 控制栏 |
| `Enums.CoreGuiType.EmotesMenu` | 表情菜单 |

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

-- 隐藏摇杆
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.Joystick, false)

-- 隐藏跳跃按钮
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.JumpButton, false)

-- 隐藏所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.All, false)

-- 重新显示所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.All, true)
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
-- @api-type starterGui StarterGui
local isJoystickEnabled = starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.Joystick)
print("摇杆状态:", isJoystickEnabled)

-- 查询 All 状态（当任意元素被禁用时返回 false）
local allEnabled = starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.All)
```

> 💡 `Enums.CoreGuiType.All` 的查询结果会根据所有元素的状态自动计算——只有全部元素都启用时才返回 `true`。

---

## 使用样例

### 观看模式（隐藏操作控件）

```lua
local starterGui = game:GetService("StarterGui")

function enterWatchMode()
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.Joystick, false)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.JumpButton, false)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.BattleButton, false)
    -- 保留沟通和表情功能
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.CommunicateButton, true)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.EmojiButton, true)
end
```

### 基础移动模式（只保留摇杆和跳跃）

```lua
-- @api-type starterGui StarterGui
function setBasicControlsOnly()
    -- 禁用所有技能按钮
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.RollButton, false)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.RushButton, false)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.LiftButton, false)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.BattleButton, false)
    -- 保留基础移动和跳跃
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.Joystick, true)
    starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.JumpButton, true)
end
```

### 批量控制

```lua
-- @api-type starterGui StarterGui
-- 禁用所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.All, false)

-- 检查各元素状态
print("摇杆:", starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.Joystick))       -- false
print("跳跃按钮:", starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.JumpButton)) -- false

-- 重新启用所有 CoreGui 元素
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.All, true)
```

### 逐个控件禁用与恢复

```lua
local starterGui = game:GetService("StarterGui")

-- 逐个禁用
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.Joystick, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.JumpButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.RollButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.RushButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.LiftButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.BattleButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.ResetButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.CommunicateButton, false)
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.EmojiButton, false)

-- 此时 All 应为 false
print("All状态:", starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.All)) -- false

-- 单独恢复摇杆
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.Joystick, true)
print("摇杆:", starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.Joystick)) -- true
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
2. **状态一致性**：`Enums.CoreGuiType.All` 的状态会根据所有元素的状态自动更新——设置 `All` 为 `false` 会禁用所有元素，设置为 `true` 会启用所有元素。
3. **参数验证**：所有参数都会进行严格的类型和值验证，传入无效值会抛出错误。
