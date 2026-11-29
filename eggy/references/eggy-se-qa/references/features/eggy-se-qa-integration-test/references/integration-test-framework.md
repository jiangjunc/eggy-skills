# 自动化测试框架

## 架构总览

服务端和客户端各自暴露 GM 指令 API，测试驱动器通过 API 编排游戏流程，两端通过 `TestNotify` 事件双向通信。游戏主逻辑零侵入。

| 角色 | 职责 |
|---|---|
| 服务端 GM API | 状态查询、自动操作、阶段跳转等 |
| 客户端 GM API | 模拟用户输入、UI 状态检查等 |
| 测试驱动器 | 编排多轮流程，调用 GM API 并协调两端 |
| TestNotify 事件 | 双向测试通信通道 |

数据流：CLI → 驱动器调用 GM API 操作游戏 → TestNotify 通知客户端 → 客户端验证 → 日志输出结果。

## 优势与局限

**优势**：零侵入游戏逻辑、双端协同、CLI 一行命令可重复执行、真实运行时验证。

**局限**：无帧级精度、不覆盖真实输入的物理细节（瞄准位置、触摸时序、网络延迟）、不验证视觉表现、时序敏感场景需人工补充。

## 适用场景

面向**游戏运行时行为验证**——需要"跑起来、做操作、看状态对不对"的场景：多阶段状态流转、多步骤编排、跨端协同、依赖引擎服务的逻辑。

不适合帧级时序、物理碰撞、视觉渲染等需人眼或高精度验证的场景。

## 框架接入

**原则**：

- **最小侵入**：GM API 仅在入口末尾暴露，不修改游戏主逻辑。移除测试文件后游戏正常运行
- **按需加载**：测试脚本通过 `require` 加载，不加载不执行
- **生产环境保护**：GM API 暴露和测试模块加载必须用环境判断包裹：

```lua
if IsTestMode() then
    _G.GM = { ... }
    require("client.integration_test")
end
```

> 运行时暂无 `IsTestMode()` API，可用全局 Flag 代替，发布前手动关闭：

```lua
_G.IS_TEST = true  -- 发布前改为 false

if _G.IS_TEST then
    _G.GM = { ... }
    require("client.integration_test")
end
```

### 1. 定义通知事件

```lua
TestNotify = RemoteEvent.New("TestNotify")
-- action: "start" | "stop" | "verify" | "simulate"
```

### 2. 暴露 GM API

在入口脚本初始化末尾，将游戏操作封装为指令暴露到全局表：

```lua
_G.GM = {
    getState = function() ... end,        -- 获取当前游戏状态
    autoAction = function() ... end,      -- 自动执行某项游戏操作
    skipToNext = function() ... end,      -- 强制跳转到下一阶段
    notifyClients = function(action, data)
        TestNotify:FireAllClients({ action = action, data = data })
    end,
}
```

客户端同理，可暴露模拟输入、UI 检查等指令。

## 编写测试代码

### 测试驱动器

用定时器链按时间编排多轮流程，每步调用 GM API 并通过 `TestNotify` 协调两端。驱动器可在服务端或客户端运行。

用例编排思路：

1. **正常路径**：按主流程顺序调用 GM API，验证每步状态
2. **边界条件**：替换为极端场景（满额、空值、非法状态等）
3. **多轮回归**：循环 N 轮，验证跨轮状态累积

### 客户端测试模块

监听 `TestNotify`，收到 `"start"` 初始化、`"simulate"` 模拟操作、`"verify"` 执行检查、`"stop"` 输出汇总。

客户端测试模块**不修改游戏代码**，通过 CLI 在运行时手动 `require` 接入，与 GM API 保持同样的零侵入原则。

### 断言与结果判定

采用**日志断言**模式——通过 GM API 获取状态，与期望值比对，以 ✅/❌ 标记输出：

```lua
local function checkEqual(actual, expected, label)
    if actual == expected then
        print("[AutoTest] ✅ " .. label .. ": 通过 (" .. tostring(actual) .. ")")
    else
        print("[AutoTest] ❌ " .. label .. ": 失败 (期望=" .. tostring(expected) .. " 实际=" .. tostring(actual) .. ")")
    end
end

local state = GM.getState()
checkEqual(state.phase, "SELECT", "建造后阶段切换")
checkEqual(state.buildCount, 5, "建造数量")
```

客户端收到 `"verify"` 通知后执行检查并输出 `[ClientTest]` 标记日志。每步操作后调用 `notifyClients("verify", { check = "xxx" })` 触发客户端验证。

## 运行跑测

0. **代码同步判脏**：若工作区的 Lua 由编辑器插件自动同步（编辑即生效），跳过本步。否则试玩运行的是编辑器内存中的代码，启动前先 `$CLI --json code diff`——干净直接启动；脏且为 AI 本会话所改则 `$CLI code push` 后启动（完整约定见根技能 `SKILL.md`《通用约定》）
1. 启动试玩，**轮询确认试玩已进入**（每 5 秒 `$CLI status` 一次，最多 10 次，直到 `In Game Runtime: True`；仍为 `False` 说明还在加载继续等；超时报错退出），并记下 `$CLI play start` 返回的 `session`
2. CLI 接入客户端测试模块：

```bash
$CLI exec --platform client "require('客户端测试模块路径')"
```

3. CLI 启动服务端测试驱动器：

```bash
$CLI exec --platform server "require('测试驱动器模块路径').Run()"
```

4. 用 `$CLI log grep "AutoTest|ClientTest|✅|❌" --play-session <session>` 读取日志，检查 ✅/❌ 标记
5. 如需回归，改代码后重复 1~4
