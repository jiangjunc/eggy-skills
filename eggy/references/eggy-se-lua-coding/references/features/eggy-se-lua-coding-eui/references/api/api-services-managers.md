# 服务与管理器 API 参考

## 核心服务获取

```lua
-- ═══ 客户端标准写法 ═══
local localPlayer = game:GetService("Players").LocalPlayer
local world       = game:GetService("World")
local playerGui   = localPlayer.PlayerGui              -- PlayerGui 对象
local euiManager  = playerGui.EuiManager               -- ⚠️ 大小写：EuiManager
local rootNode    = euiManager:GetRootNode()            -- 屏幕根节点
local resolution  = euiManager:GetDeviceResolution()    -- Vector2

-- ═══ 场景 3D UI ═══
local sceneGui = game:GetService("SceneGui")
```

> ❌ `game:GetService("EUIManager")` — 不存在  
> ❌ `game:GetService("PlayerGui")` — 不存在  
> ❌ 客户端通过 `StarterGui.EuiManager` 获取管理器 — 客户端获取 EuiManager 必须用 `localPlayer.PlayerGui.EuiManager`
>
> ✅ 客户端**可以**用 `game:GetService("StarterGui")` 调用 `StarterGui:SetCoreGuiEnabled` / `StarterGui:GetCoreGuiEnabled` 控制核心控件

---

## EUIManager (ui.eui.EUIManager)

> 通过 `localPlayer.PlayerGui.EuiManager` 获取 `EUIManager`，用于查询 UI 根节点、分辨率、类型节点，以及创建 Package / Scene UI。普通 EUI 节点由 `World:CreateUnit` 创建。

### 普通 EUI 节点创建

```lua
local world = game:GetService("World")
local button = world:CreateUnit("EUIButton", {
    Parent = rootNode,
    Name = "btn_确认",
    Position = Vector2.New(100, 200),
    Size = Vector2.New(200, 60),
    NormalImage = "official://image/30001",
})
```

常用 `NodeType`（必须使用完整类名）：
`"EUIButton"`, `"EUIImage"`, `"EUITextLabel"`, `"EUIRichTextLabel"`, `"EUIInputField"`, `"EUIListView"`, `"EUILoadingBar"`, `"EUIProgressTimer"`, `"EUILayout"`, `"EUIClippingNode"`, `"EUIEffect"`

> `EUIManager:CreateButton`、`CreateImage`、`CreateTextLabel`、`CreateEUINode` 等旧快捷构造器不在当前官方公开 API 中，不得使用。所有公开可写字段放入 `CreateUnit` 的 config，或创建后以 `node.Property = value` 赋值。

### 场景 UI 创建

| 方法 | 参数 | 返回类型 | 说明 |
|------|------|----------|------|
| CreateSceneNodeAtPosition(position, nodeInfo) | Vector3, any | EUISceneNode\|nil | 在世界坐标创建场景 UI |
| CreateSceneNodeAttachUnit(Unit, Socket, Offset, InheritVisible, nodeInfo) | Unit, string, Vector3, boolean, any | EUISceneNode\|nil | 挂接到单位的场景 UI |
| CreateSceneUIByPrefabKeyAtPosition(prefabKey, position) | integer, Vector3 | EUISceneNode\|nil | 按预设 Key 创建场景 UI |
| CreateSceneUIByPrefabKeyAttachUnit(prefabKey, Unit, Socket, Offset, InheritVisible) | integer, Unit, string, Vector3, boolean | EUISceneNode\|nil | 按预设 Key 挂接场景 UI |

### Package UI 模块

| 方法 | 参数 | 返回类型 | 说明 |
|------|------|----------|------|
| CreatePackageUIModuleNode(packageName, uiModule) | string, string | EUINodeBase\|nil | 创建包 UI 模块节点 |
| GetAllPackageNodes(packageName, uiModule) | string, string | table | 获取包 UI 模块所有节点 |

### 查询方法

| 方法 | 参数 | 返回类型 | 说明 |
|------|------|----------|------|
| GetRootNode() | — | EUINodeBase | 获取根节点 |
| GetNodesByType(unitType) | string | EUINodeBase[] | 按完整 UnitType 获取节点 |
| GetDeviceResolution() | — | Vector2 | 获取设备屏幕分辨率 |

按名称查找已存在节点：`euiManager:GetRootNode():FindFirstChild("节点名", true)`。当前公开契约没有 `GetNodeByID` / `GetNodes` / 服务端代理节点 / `LoadCustomUIData`；不要调用。

---

## PlayerGui

> 通过 `localPlayer.PlayerGui` 访问（不是 GetService）。

```lua
-- @runtime client
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
```

### 属性

| 属性 | 类型 | 说明 |
|------|------|------|
| EuiManager | EUIManager | EUI 管理器实例 |
| ScreenGui | ScreenGui | 屏幕 GUI 容器 |

当前公开契约只列出上述两个只读属性；没有 `RegisterCustomEvent` / `UnregisterCustomEvent`。

---

## ScreenGui（飘字提示 / 积分面板 / 结果面板 / 观战控件）

> 通过 `localPlayer.PlayerGui.ScreenGui` 访问。管理和控制玩家本地内置 2D UI：飘字提示、游戏结果/结束面板、观战角色操作控件显隐，以及个人与团队积分面板的显示与更新。**仅客户端可用**（`realm: client`）。

```lua
-- @runtime client
local localPlayer = game:GetService("Players").LocalPlayer
local screenGui   = localPlayer.PlayerGui.ScreenGui
```

### 方法

#### ScreenGui:ShowTips(msg, duration) <!-- @runtime client -->

在屏幕上显示一条飘字消息，消息会在指定持续时间后自动消失。

| 参数 | 类型 | 说明 |
|------|------|------|
| `msg` | `string` | 要显示的消息内容 |
| `duration` | `number` | 消息持续显示时间（秒） |

**示例：**

```lua
-- @runtime client
local localPlayer = game:GetService("Players").LocalPlayer
local screenGui   = localPlayer.PlayerGui.ScreenGui

-- 显示 2 秒的提示
screenGui:ShowTips("获得道具 x1", 2)

-- 显示 3 秒的提示
screenGui:ShowTips("任务完成！", 3)
```

### 积分面板（个人 / 团队）

| 方法 | 参数 | 说明 |
|------|------|------|
| `ShowPlayerScoreBoard(score, targetScore)` | `score: Int` 当前积分，`targetScore: Int` 目标积分（0=不显示目标） | 显示个人积分面板 |
| `UpdatePlayerScore(score)` | `score: Int` 当前积分 | 更新个人积分显示 |
| `HidePlayerScoreBoard()` | — | 隐藏个人积分面板 |
| `ShowTeamScoreBoard(campScores)` | `campScores: Table` 阵营积分映射（键=阵营ID Int，值=积分 Int） | 显示团队积分面板 |
| `UpdateTeamScore(campScores)` | `campScores: Table` 阵营积分映射（全量数据） | 更新阵营积分（全量刷新） |
| `HideTeamScoreBoard()` | — | 隐藏团队积分面板 |
| `SetTeamColor(campId, color)` | `campId: Int` 阵营 ID，`color: Int` 颜色值 `0xRRGGBB` | 设置阵营颜色 |

> ⚠️ **`SetTeamColor` 时序与前置条件（实测）**
>
> - `ShowTeamScoreBoard` **异步构建**面板阵营节点（`_camp_id_2_node` 映射），调用后并非立即可用。紧接其后调用 `SetTeamColor` 会触发 readiness warning：`'UIPresetCampScore' object has no attribute '_camp_id_2_node'`，染色不生效（非致命，游戏继续）。
> - **必须延迟调用**：建议 `ShowTeamScoreBoard` 后用 `TimerService:CreateTimer(1, 2, false, function() ... end)` 延迟约 2 秒再 `SetTeamColor`，等面板节点构建完成。
> - **阵营节点依赖对局阵营配置**：单人测试 / 无阵营配置环境下面板不构建阵营节点，`SetTeamColor` 必然 warning。需在真实多人对局（双方阵营均有玩家）中方能生效。单人测试场景如需验证积分面板，仅测 `ShowTeamScoreBoard` / `UpdateTeamScore` 显示与分数刷新即可，跳过 `SetTeamColor` 断言。
> - `UpdateTeamScore` 不受此限制，可与 `ShowTeamScoreBoard` 同步调用。

```lua
-- @runtime client
local screenGui = game:GetService("Players").LocalPlayer.PlayerGui.ScreenGui
local timerService = game:GetService("TimerService")

-- 个人积分：当前 30，目标 100
screenGui:ShowPlayerScoreBoard(30, 100)
screenGui:UpdatePlayerScore(45)        -- 分数变化时更新
screenGui:HidePlayerScoreBoard()       -- 结束时隐藏

-- 团队积分：阵营 1 = 200，阵营 2 = 150
screenGui:ShowTeamScoreBoard({ [1] = 200, [2] = 150 })
screenGui:UpdateTeamScore({ [1] = 220, [2] = 150 })  -- 阵营1得分，可同步调用

-- ⚠️ SetTeamColor 必须延迟，等面板阵营节点异步构建完成
timerService:CreateTimer(1, 2, false, function()
    screenGui:SetTeamColor(1, 0xFF4444)    -- 阵营1染红
    screenGui:SetTeamColor(2, 0x4444FF)    -- 阵营2染蓝
end)
screenGui:HideTeamScoreBoard()
```

### 结果面板 / 游戏结束 / 观战控件

| 方法 | 参数 | 说明 |
|------|------|------|
| `ShowGameResult(result)` | `result: Bool` 胜负（true=胜，false=负） | 显示游戏结果面板 |
| `ShowGameOverPanel()` | — | 显示游戏结束面板 |
| `SetSpectatorControlsHidden(hidden)` | `hidden: Bool` true=隐藏（进入观战），false=恢复（退出观战） | 观战时隐藏/恢复角色操作控件（复位、左摇杆、跳/翻滚/冲刺、技能等） |

```lua
-- @runtime client
-- @api-type screenGui ScreenGui
-- 游戏结束：展示胜负结果
screenGui:ShowGameResult(true)   -- 胜
screenGui:ShowGameOverPanel()    -- 结束面板

-- 进入观战：隐藏角色操作控件
screenGui:SetSpectatorControlsHidden(true)
-- 退出观战：恢复
screenGui:SetSpectatorControlsHidden(false)
```

---

## StarterGui（CoreGui 控制）

> 通过 `game:GetService("StarterGui")` 获取，并在客户端控制 CoreGui。当前公开 API 仅有 `SetCoreGuiEnabled`、`GetCoreGuiEnabled`、`SetCore`、`GetCore`。
>
> ⚠️ StarterGui **不是**客户端获取 EuiManager 的入口——获取 EuiManager 必须用 `localPlayer.PlayerGui.EuiManager`。

| 方法 | 说明 |
|------|------|
| SetCoreGuiEnabled(coreGuiType, enabled) | 控制核心 GUI 显隐 |
| GetCoreGuiEnabled(coreGuiType) | 查询核心 GUI 状态 |
| SetCore(parameterName, value) | 设置运行时已公开支持的 Core 参数；不要编造键名 |
| GetCore(parameterName) | 读取运行时已公开支持的 Core 参数；不要编造键名 |

当前公开契约没有 `GetEUINodeByIDOnPlayerGUI` / `CreateEUINodeForPlayer` / `DestroyEUINode`。服务端需要驱动自定义 UI 时，通过项目 RemoteEvent 发送业务状态，由客户端创建或更新节点。

---

## CoreGui 核心控件

> 通过 StarterGui 服务控制系统默认核心 UI（摇杆、跳跃按钮等）的显隐，并确保在客户端调用。

```lua
local starterGui = game:GetService("StarterGui")

-- 隐藏摇杆
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.Joystick, false)
-- 隐藏跳跃按钮
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.JumpButton, false)
-- 隐藏所有核心UI
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.All, false)
-- 查询状态
local isEnabled = starterGui:GetCoreGuiEnabled(Enums.CoreGuiType.Joystick)
-- 恢复所有
starterGui:SetCoreGuiEnabled(Enums.CoreGuiType.All, true)
```

**CoreGuiType 枚举值：**

| 枚举值 | 说明 |
|--------|------|
| `Enums.CoreGuiType.All` | 所有核心 UI |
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
| `Enums.CoreGuiType.Health` | 血条和生命值 |
| `Enums.CoreGuiType.Backpack` | 背包 |
| `Enums.CoreGuiType.Chat` | 聊天界面 |
| `Enums.CoreGuiType.TopbarContainer` | 右上角设置按钮 |
| `Enums.CoreGuiType.EscapeMenu` | 退出菜单 |
| `Enums.CoreGuiType.ControlBar` | 移动端底部控制条 |
| `Enums.CoreGuiType.EmotesMenu` | 情感表达界面 |

---

## 标准初始化模板

```lua
-- ========================================
-- 标准 EUI 初始化（客户端脚本）
-- ========================================
local localPlayer = game:GetService("Players").LocalPlayer
local playerGui   = localPlayer.PlayerGui
local euiManager  = playerGui.EuiManager
local rootNode    = euiManager:GetRootNode()

-- 获取屏幕分辨率（用于居中计算等）
local resolution = euiManager:GetDeviceResolution()
local screenW    = resolution.x
local screenH    = resolution.y

-- ⭐ Anchor 默认 (0.5, 0.5)，Position 即为节点中心坐标
-- 居中只需将 Position 设为屏幕中心
local screenCenter = Vector2.New(screenW / 2, screenH / 2)
```

> ⚠️ 完整的核心原则、坐标系规则和自查清单见 SKILL.md；高频错误陷阱速查见 `api-cheatsheet.md`。
