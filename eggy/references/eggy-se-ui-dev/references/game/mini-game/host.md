# 3D 宿主隔离

纯 EUI 游戏仍运行在 3D 地图中。全屏 UI 不代表场景已停用；角色锁定、触摸隔离、原生控件输入是三件独立的事。

## 三种输入布局

| 方案 | 保留内容 | 吞触摸设计 | 适用 |
|------|----------|------------|------|
| A 原生即输入 | 原生摇杆、所需动作按钮 | 拦截场景空白区，不覆盖需要的控件 | 单次动作、方向输入且组合已验证 |
| B 自绘输入 | 键鼠 + EUI 操作区；按需隐藏原生控件 | UI 内全屏接管，自绘控件在遮挡层上方 | 长按、松开、特殊布局 |
| C 混合 | 原生摇杆 + EUI 长按按钮 | 两类控件都留有效命中路径 | 方向用原生、动作用完整生命周期 |

不要默认隐藏所有 CoreGui；未使用的复位、抓举、翻滚按需求处理，聊天/设置尽量保留。

## 进入步骤

1. 建立会话标识与环境所有权；重复进入不覆盖最初快照。
2. 逐项快照实际要改的 CoreGui、控制器状态/属性、相机字段，只属于被修改对象。
3. 锁本地 3D 角色自主操作；对已存在角色和 `CharacterAdded` 都应用。
4. 建立遮挡层与 UI 根，初始化期间也阻止场景误操作。
5. 按 A/B/C 配置原生控件，再启用游戏动作输入。
6. 验证角色、触摸、镜头隔离后进入运行态。

## 吞触摸层

[文档] EUI 节点有 `TouchEnabled`、`SwallowTouchEnabled`。全屏方案可用无背景 `EUILayout` 接管（`parent`、`sw`、`sh` 由调用方提供）：

```lua
local blocker = game:GetService("World"):CreateUnit("EUILayout", {
	Parent = parent,
	Name = "mask_场景输入",
	Anchor = Vector2.New(0, 0),
	Position = Vector2.New(0, 0),
	Size = Vector2.New(sw, sh),
	TouchEnabled = true,
	SwallowTouchEnabled = true,
})
```

不要用 `Opacity = 0` 或 `Visible = false` 做“隐藏又拦截”。跨 CoreGui 的命中顺序未验证，`LocalZOrder` 只解决已知 EUI 同父层级。

游戏画面层不抢触摸；自绘按钮/手势区放在有明确顺序的输入层。A/C 下全屏 blocker 截断原生输入时按实测调整区域，不假设能改原生控件父节点/矩形/层级。

## 画面遮盖

吞触摸层不产生像素，界面之下始终是 3D 场景，容器铺满只是范围。

- 全屏玩法最底层铺覆盖整屏的底图：纯色块 `"official://image/11017"` + `Color`，或背景图；`LocalZOrder` 最小，随玩法层显隐同步。
- `EUILayout` 没有背景属性，不能充当画面底。
- 不通过改宿主相机“关掉场景”；相机快照属于角色/镜头需求。
- 人工清单：全屏逐区检查，屏幕边角、地表以下、地块间隙都不应出现宿主内容。

坑：只建玩法节点不铺底图，边角和地块间隙透出地图/天空盒。

## 角色与控制器

```lua
local player = game:GetService("Players").LocalPlayer
local character = player.Character
local controller = character and character.Controller
```

`Player.CharacterAdded` / `CharacterRemoving` 是信号。初始化时角色可能未创建或已存在：先连信号再处理当前角色，按对象身份去重，只处理本地玩家。

| 成员 | 类型 | 说明 |
|------|------|------|
| `GetState()` | `ControllerStateType` | 当前状态 |
| `GetStateEnabled(state)` | `Bool` | 某状态是否允许 |
| `SetStateEnabled(state, enabled)` | — | 改状态可用性 |
| `ChangeState(state, force?)` | — | 切换当前状态 |
| `Move(dir, relativeToCamera)` | `Vector3, Bool` | 持续移动 |
| `WalkSpeed` / `JumpPower` | `Float` | 速度 / 跳跃速度 |
| `AutoRotate` / `GravityEnabled` | `Bool` | 自动转向 / 重力 |
| `SetPhysicsActive(active)` | `Bool` | 物理开关，无配对 getter |

常用状态：`Moving`、`Jumping`、`Idle`、`EggyRoll`、`EggyRush`、`EggyLiftStart`、`EggyLiftThrow`、`PlatformStanding`、`ResumeControl`。

`PlatformStanding` 语义是“自主移动禁用、外力可推、跳跃不退出”，不保证位置冻结，也不证明蛋形角色在所有地图都能进入/退出。

锁定做法：

- 保存并逐项禁用 `Moving/Jumping`；不代表翻滚/前扑/抓举也被禁。
- 需要时保存并修改 `WalkSpeed`、`JumpPower`、`AutoRotate`；速度设 0 不抵抗外力或服务端驱动。
- 禁用进入某状态不一定中断当前状态；`PlatformStanding` 是可验证候选，不是通用一行锁定。
- 不靠杀死角色、每帧传送、删控制器代替输入隔离；`HumanController` 专属字段不能用于 `EggyController`。
- 服务端强制移动、地图机关、其他玩家推动时，另需服务端锁定/安全停放点。

## 宿主相机

```lua
local cameraService = game:GetService("CameraService")
local camera = cameraService.LiveCamera
```

| 对象 | 成员 |
|------|------|
| `CameraService` | `LiveCamera` / `MainCamera`（当前展示可能为空）、`ManualRefresh()` |
| `CameraUnit` | `Mode`、`CFrame`、`Position`、`Rotation`、`Pitch`、`Yaw`、`TrackingUnit`、`ProjectionType`、`FieldOfView`、`AfterUpdateState(delta)` |

`CameraMode`：`NONE`、`EGGY`、`SCRIPTABLE`、`FOLLOW`、`BIND`、`SCREEN_ZONE`、`ORBIT`。`SCREEN_ZONE` 注释里的“横板游戏”指 3D 相机跟随，不是 EUI 滚动。

没有需求就不改相机；有需求只快照并恢复实际改的属性，不同时混写 `CameraType` 与 `Mode`，不每帧抢写。`Mode = NONE` 是否完全阻断拖动需实测。

`cameraService:ShakeCamera(player, shakeType, maxAmplitude, shakeTime, shakeCurve)` 只作用于 3D 相机；`CameraShakeType` 取 `FRONT_AND_BACK / UP_AND_DOWN / ROTATE`，曲线取 `SINE / NOISE`。不能据此说屏幕 EUI 会震；UI 抖屏用渲染偏移，见 [polish.md](polish.md)。

## CoreGui 与退出

[文档] `StarterGui:GetCoreGuiEnabled(type)` / `SetCoreGuiEnabled(type, enabled)`，类型含 `All`、`Joystick`、`JumpButton`、`RollButton`、`RushButton`、`LiftButton`、`BattleButton`、`ResetButton`、`CommunicateButton`、`EmojiButton`。

只保存实际改动的控件原值，不要只存 `All` 再统一恢复 `All = true`；`SetSpectatorControlsHidden` 是观战专用。

退出顺序：关闭动作入口 → 清 held/脉冲/触摸归属 → 断帧与输入/角色事件 → 旧会话回调失效 → 移除本游戏节点和池 → 恢复控制器/相机/CoreGui 快照 → 释放引用。

- 暂停只停 2D 逻辑，不解除 3D 锁定与触摸隔离。
- 重开只重置会话，不重复快照已改的环境值。
- 角色重生重新锁新对象；旧角色已销毁则不写恢复值。
- 多接管者并存时用项目已有所有权机制，不各自无条件恢复。
- `Destroy` 可重复；初始化中途失败也能清理。

坑：退出后角色不能动——覆盖了原快照、漏恢复某状态，或把旧对象快照套给新角色。按对象快照对称清理，并验证进入/退出两轮、暂停退出、重生退出。
