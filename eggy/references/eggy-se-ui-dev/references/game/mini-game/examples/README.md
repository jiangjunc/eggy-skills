# 最小样例

只复制需要的部分，不加载游戏、不改用户 `client/main.lua`，不要发展成通用引擎。

| 文件 | 内容 | 边界 |
|------|------|------|
| [GameKernel.lua](GameKernel.lua) | 来源聚合、动作边沿、暂停释放锁存、固定步长与补步上限、顿帧 | 纯 Lua，不创建 EUI，不含品类规则 |
| [EuiView.lua](EuiView.lua) | 显式 Init/Render/Destroy、脚底投影、节点缓存写入 | 仅视图，不含宿主隔离、输入、循环 |

`GameKernel.New(step, frameCap, maxSteps)` 后每帧 `Advance(rawDt, fixedUpdate, render)`；`SetButton(action, source, down)` 用稳定来源名（如 `keyboard:Space`），`Pulse(action)` 是一次脉冲，不给 held/released。暂停 `SetRunning(false)`，重开 `Reset()`，顿帧 `AddHitStop(seconds)`。`Reset()` 清空输入及 `blocked` 释放锁存，保留当前 running 状态；需要恢复推进时调用 `SetRunning(true)`。调用方拥有帧连接。

`Advance` 返回本帧执行的固定步数，回调签名如下：

| 回调 | 参数与约定 |
|------|------------|
| `fixedUpdate(step, input)` | `step` 为固定逻辑秒数；`input = {held, pressed, released}`，各表以动作名映射 `true`；每子步消费一次边沿，held 为独立副本；不使用返回值 |
| `render(alpha, uiDt)` | `alpha` 为剩余累加时间 / step；`uiDt = min(rawDt, frameCap)`，单位秒；暂停、timeScale 为 0 或顿帧时仍调用，alpha 为 0；不使用返回值 |

`EuiView` 不接收回调，由调用方在上述回调中调用其公开方法：

| 方法 | 参数与约定 |
|------|------------|
| `EuiView.Init(parent)` | 创建并挂载到 parent；已初始化时保留原挂载点，更换 parent 需先 `Destroy()` |
| `EuiView.SetCamera(x, y)` | 与逻辑状态同单位的相机左下角坐标 |
| `EuiView.Render(state)` | `state = {x, y, facing}` 为纯逻辑状态，facing < 0 时水平翻转 |
| `EuiView.Destroy()` | 移除自有节点并清空引用，可重复调用 |

这些视图方法均无返回值；未初始化或销毁后 `Render` / `SetCamera` 直接返回。`Init(parent)` 的挂载点可用 `localPlayer.PlayerGui.EuiManager:GetRootNode()`。舞台 16×9，角色为纯色占位图。它没有碰撞、地形、HUD、输入或场景挡触摸。

本次未执行 Lua 样例；复制后按 [游戏规范入口](../README.md) 的离线校验交付，并检查目标环境的 Lua 工具可用性。
