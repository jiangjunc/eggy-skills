# 帧循环与输入

## 时钟

| 时钟 | 用途 | 暂停/顿帧 |
|------|------|-----------|
| 原始帧时间 `rawDt` | 性能统计、后台恢复识别 | 原样采样，不直接积分 |
| UI 时间 `uiDt` | 菜单、提示、过场 | 可继续，限制单帧 |
| 游戏时间 `gameTime` | 运动、冷却、无敌、刷怪、限时 | 暂停不增长；顿帧/慢动作按约定缩放 |

计时与规则只用游戏时间，不混用系统时间、帧计数或不受暂停管理的定时器。联网超时/服务端对局时钟另定，不随本地暂停停止。

## 接入

```lua
local connection = game:GetService("RunService").Heartbeat:Connect(tick)
-- 退出：connection:Disconnect()
```

`RunService` 声明 `FrameUpdate`、`Heartbeat`、`PostFrameUpdate`（dt）与 `PreSimulation`、`PostSimulation`（物理步长），另有 `IsClient()`、`IsServer()`、`IsStudio()`。

- 一个 `Heartbeat` 作总驱动：先更新逻辑，再渲染；不同时用 `FrameUpdate` 推进同一逻辑。
- 声明未保证 `FrameUpdate` 与 `Heartbeat` 的先后、是否别名或实际频率，不套用其他平台事件顺序。
- 回合力游戏不推进规则，只在需要视图动画时接共享驱动。
- 纯 EUI 碰撞是自有逻辑，不用 3D 模拟事件代替。
- 连接在 `Init` 建立、`Destroy` 断开；暂停保留连接，关闭游戏时释放。重开只重置会话，不重复连接。

## 固定步长

[经验] 起点：`step=1/60`、单帧采纳上限 `0.10s`、最多 `6` 个子步；按项目调整，不当平台保证。

每次帧事件：

1. 采样输入，保存未消费的边沿与命令。
2. 更新 UI 动画，`uiDt` 限幅。
3. 暂停/顿帧时清累加器，不累计等待恢复的追赶时间。
4. 运行态把 `min(rawDt, frameCap) * timeScale` 加入累加器。
5. 累加器 ≥ `step` 且未达补步上限时，依次 `fixedUpdate(step)`。
6. 本步切入暂停/结算/销毁则停止后续子步并清积压。
7. 达上限丢弃多余整步，只留不足一步余量并统计丢弃量。
8. 以 `alpha = accumulator / step` 渲染一次。

丢步会让本地游戏时间慢于真实时间；计时竞技或联网同步不能直接沿用，必须按权威时间设计。固定步长不保证跨设备确定性或联网锁步。

## 更新顺序

消费输入 → 玩家/AI 意图 → 积分与碰撞 → 交互/伤害 → 收集本步事件 → 统一判定状态 → 创建/回收实体 → 更新镜头目标 → 渲染。

- 只在一个阶段决定胜负，避免同帧先胜后死弹两次结果。
- 遍历时标记回收，遍历后统一处理。
- 纯逻辑不创建节点、不调 Tween；视图消费逻辑事件。
- 规则事件只消费一次；插值渲染不再发拾取/受击。

## 渲染插值

保存上一步与当前步位置：`draw = previous + (current - previous) * alpha`。传送、重生、重开时同步重置两份位置。插值约有一步延迟；小型游戏可先不插值。像素对齐只在最终绘制取整，逻辑位置保留浮点。

## 暂停、慢动作、顿帧

- 暂停：游戏时间、运动、冷却停，UI 可继续；恢复清累加器与动作边沿。
- 慢动作：改采纳到累加器的时间比例，不改 `step`；恢复倍率的计时不能放在被减到 0 的时钟里。
- 顿帧：短暂冻结逻辑，用受限 UI 时间结束；命中后当前子步结束即截断剩余补步。
- 切后台大 dt：按策略暂停/丢弃，不一次积分数秒，不用无限补步追回；缺少焦点事件时不臆造。

## 输入分层

回调只写状态/命令，不直接移动实体、扣血或改棋盘；逻辑更新读统一动作。

| 类型 | 示例 | 保留语义 |
|------|------|----------|
| 轴 | `moveX/moveY`、瞄准 | 当前值、死区、归一化 |
| 按钮 | 跳跃、蓄力、连射 | `pressed / held / released` |
| 单次脉冲 | 原生 `ClickEggyJump`、确认 | 只出现一次，不冒充 held |
| 离散命令 | 推箱子、选牌、结束回合 | 顺序、目标、当前回合/会话 |

分别保存每个来源：键盘松开不清掉仍按住的触屏，触屏离开也不抹掉键盘。按钮 held 是来源集合非空；轴规则（数字键相抵、最近活跃模拟轴优先等）在简报中固定，不无界相加；双轴移动通常归一化。

## pressed / held / released

- 从未按到按下生成 pressed，全释放生成 released。
- 两个逻辑步之间的快速按下并松开，仍保存一次 pressed 与必要的 released。
- 重复按下不重复生成跳跃；连射/按键重复由游戏时间控制。
- 原生脉冲与键盘/EUI 映射同一动作时定义去重，避免一次物理操作进两条通路。
- 零逻辑子步时保留边沿；第一个可用子步消费 pressed/released，后续子步只读 held/轴。
- 跳跃缓冲在规则层用游戏时间存活；离散命令每步只出队一次，缓冲有上限。

## EUI 触屏与原生控件

[文档] `OnTouchBegan/OnTouchMoved/OnTouchEnded` 首参是 `EUITouchInfo`，用 `TouchID` 区分手指，不把首参当 Player。每个手指绑定它开始的动作；一根释放不清掉其他手指；拖出按钮通常取消，摇杆可持续捕获。

菜单用 `OnClicked`；长按游戏动作用完整触摸生命周期。未声明节点外释放/取消必回原节点，全局 `InputObject` 与 `TouchID` 无已确认映射；拿不到可靠释放的路径不用于长按动作。

[文档] 全局输入（仅客户端）：

| 成员 | 说明 |
|------|------|
| `InputBegan/InputChanged/InputEnded` | `(inputObject, gameProcessedEvent)` |
| `TouchStarted/TouchMoved/TouchEnded` | `(touch, gameProcessedEvent)` |
| `TouchTap` / `TouchPinch` / `TouchRotate` | 手势，位置为屏幕坐标 |
| `JoystickStart/JoystickEnd/JoystickMove` | 摇杆开始/结束/方向与偏移 |
| `GetJoystickMoveVector/Length()` | 当前方向/偏移 |
| `ClickEggyJump/Lift/Roll/Rush` | 原生动作，仅脉冲，无已声明松开信号 |
| `IsKeyDown`、`GetKeysPressed`、`GetLastInputType`、`LastInputTypeChanged` | 键盘与设备类型 |
| `TouchEnabled()` | 方法，不是属性 |
| `ConvertScreenToUIPosition` / `ConvertUIToScreenPosition` | 左上真实像素 ↔ 左下设计坐标 |

`InputObject` 字段：`Delta: Vector3`、`KeyCode`、`Position: Vector3`（屏幕系）、`Processed`、`UserInputState`、`UserInputType`；没有 `TouchID`。

- 零向量不除零；瞄准用上次方向或不射击。
- 按下时按 UI 焦点处理 `gameProcessedEvent`，但已接管的动作必须在松开/取消时清理，即使事件被标已处理。
- 原生摇杆适合方向；4 个 `ClickEggy*` 只够单次动作。长短跳、蓄力、按住连射需要键盘或 EUI 的按下/松开。

### 触屏控件连续性经验

按当前 API 声明确认事件位置字段。按下、移动分别读取对应阶段的数据，避免新一次按下误用上一触摸留下的移动坐标；不能把合法 `(0,0)` 一律当无效，也不以“长时间没有 moved”取消静止长按。

按玩法选择独立按钮、连续触摸区或摇杆，不强制某种 D-pad 实现。明确滑动换向、拖出范围、遮挡与多指归属；不能假设独立按钮自动转交手指。按需检查二次按下、跨方向滑动、移动加动作双指、状态切换后松手。变量注入绕过触摸回调，不能当作这些操作已经实测。

## 状态切换清输入

切换状态、设备、重开、退出时清空来源集合、脉冲、手指归属、待处理命令。恢复时不自动采纳仍按住的动作，采用“等待释放后重新按下”。菜单/结果界面只收 UI 命令，同一触摸不继续传入规则。

坑：暂停回来一直移动或复活瞬间起跳——暂停期间忽略释放、held/pressed 没清。释放清理不依赖运行态，状态切换统一 Reset；测试“按住 → 暂停 → 松开 → 恢复”。

## 坑：低帧率穿墙、卡顿瞬移

按帧加固定像素、直接积分大 dt 或无限补步造成。修法：量纲统一为单位/秒，限制采纳 dt 与补步；高速碰撞另加扫掠或细分。
