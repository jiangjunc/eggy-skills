# 单元、集成与 E2E 测试指南

## 阅读入口

本文集中说明三类测试的范围、编写、执行和验收，按目标阅读对应章节：

- [单元测试](testing-guide.md#单元测试)：生产逻辑接口、独立实例、数据规则与快速回归。
- [集成测试](testing-guide.md#集成测试)：真实 Game/资源/状态机、受控生命周期及模拟快照驱动实际客户端组件。
- [正式跨端 E2E](testing-guide.md#正式跨端-e2e)：实际客户端操作、正式请求、权威处理、正式下发和客户端消费的完整链路。

公共目录、接口与生命周期规则见 [测试框架接入](test-framework.md)，其中 [测试目录与职责](test-framework.md#测试目录与职责) 统一入口/用例/utility 布局，[结果与日志](test-framework.md#结果与日志) 统一日志解析与结果判定。先复用工程已有等价能力，不直接覆盖已有框架或安装第二套。

按需读取代码文件：[framework.lua](framework/common/test/framework.lua)、[fixtures.lua](framework/common/test/fixtures.lua)、[runner.lua](framework/common/test/runner.lua)、[framework_test.lua](framework/common/test/framework_test.lua)。这些是无业务依赖的参考实现，不是任意工程都已存在的模块。

## 公共执行约定

- 模块在加载生产依赖前执行 `RunService:IsStudio()` 守卫，执行入口再次检查环境。require/枚举不创建单位、事件、计时器或监听，不修改 main 以自动跑测。
- 使用编辑器 CLI 选择正确实例并核对当前命令语法。codemaker 自动同步；确认是 Codex 时遵守环境规则的同步门禁。启动试玩后轮询 runtime ready，记录 play-session，再显式调用项目实际存在的入口，不从示例臆造玩家、上下文或套件。
- 使用 [统一目录](test-framework.md#测试目录与职责)：各端 `test/` 顶层放稳定入口，领域用例放 `unit/`、`integration/`、`e2e/`，本端专用支撑放 `utility/`；通用工具才放 `common/test/`。按需创建，已有等价分层优先复用。
- 静态 suite 描述包含 id/name/realm/kind/fixtures/evidence/status；load 仅在运行时调用。领域模块使用 `CaseCountForTest()` / `RunForTest(ctx, ...)`，E2E 客户端动作按执行器步骤协议接入。
- 本端所有修改共享配置或业务场地的测试复用同一 runner 锁；各端锁独立，不能代替跨端占用协议。清理/恢复遗留保留阻断，仅在独立检查证明恢复后解除。
- 按 [结果与日志](test-framework.md#结果与日志) 检查 `play-session + realm + run/parent`。CLI 提交成功、0 error、执行器启动成功均不能代替实际测试结果；空运行、计划 case 缺失、缺 RESULT、必要清理/恢复失败不能 PASS。
- 框架接入先执行 [framework_test.lua](framework/common/test/framework_test.lua) 的 `RunForTest()`，再跑业务正常/边界/重复回归。自测中受控失败由外层断言判断，不能计入玩法覆盖。

## 单元测试

### 范围与目录

直接调用生产逻辑接口验证输入输出与数据状态，适用于纯函数、集合查询、配置读写、规则匹配和独立实例。不复制生产算法，不接管正式业务上下文、不连接正式业务网络、不创建真实玩法资源。

真实 Game/资源/状态机行为进入 [集成测试](testing-guide.md#集成测试)，正式请求与状态消费链路进入 [E2E](testing-guide.md#正式跨端-e2e)。帧级物理精度和视觉表现不能由普通逻辑断言证明。测试在引擎运行时执行，不因此自动成为集成测试。

| 位置 | 职责 |
|---|---|
| `server/test/unit_test.lua`、按需 `client/test/unit_test.lua` | 静态套件描述、RunForTest/ListSuitesForTest、选择与结果 |
| `server/test/unit/*_test.lua`、按需 `client/test/unit/*_test.lua` | 领域 case、生产接口调用和稳定 assertionId |
| 各端 `test/utility/*.lua` | 本端专用数据构造与隔离适配，不充当另一套入口 |
| `common/test/{framework,fixtures,runner}.lua` | 公共断言、拥有权、基线、本端锁和遗留阻断 |

### 运行环境与隔离

运行时 `require` 缓存模块，但可用模块现有构造接口创建独立对象。不要通过清 require 缓存隔离状态：`package`、`loadfile/dofile/loadstring`、`io/os` 不可用；`require`、`math/string/table`、`pcall/print` 可用。

1. 纯函数/只读规则无需恢复，不添加伪成功清理。
2. 有构造接口时创建独立逻辑实例，取得后立即登记必要清理。
3. 必须改共享配置时，先保存原引用和值并登记恢复，再改动；内容相同的新表不能替代原引用。
4. 无法完整隔离时明确覆盖限制；必要测试接口受 Studio 保护，不替换生产算法。

具名受控依赖可验证逻辑分支，但 scope 必须注明，不宣称真实引擎事件或正式网络。无法证明隔离/恢复时停止并重启试玩，不硬跑后续套件。

### 编写与接入

领域入口使用静态 suite 和 `Runner.RunSelectionForTest(ctx, suites, selection, ...)`；每个 case 调用生产同一接口。报告聚合器不补做业务断言。浮点比较使用符合需求的容差并记录 actual/expected。

以下仅演示公共框架接入，不构成业务覆盖；完整入口/用例分层见 [目录规范](test-framework.md#测试目录与职责)：

```lua
-- @runtime server
local RunService = game:GetService('RunService')
if not RunService:IsStudio() then return {} end
local F = require('common.test.framework')
local Runner = require('common.test.runner')
local M = {}
function M.RunForTest()
    if not RunService:IsStudio() then return nil, 'NOT_STUDIO' end
    return Runner.WithLockForTest({
        kind = 'UNIT', realm = 'SERVER', scope = 'FRAMEWORK_SMOKE',
    }, function(ctx)
        F.CaseForTest(ctx, 'framework', 'framework.encoding', '单行编码', function(c)
            F.AssertEqualForTest(c, 'encoding.space', '空格编码', F.EncodeForTest('a b'), 'a%20b')
        end)
    end)
end
return M
```

固定抽取/注入配置需记录受控范围，不当作自然随机验证。参数循环为每个样本使用稳定 ID，并在需求绑定中列明期望样本集合。共享配置/资源恢复失败使 case/run 失败并阻断后续；cleanup 内失败断言同样算回收失败。run 与 case 恢复分别登记、分别证明，具体规则见 [恢复约定](test-framework.md#正式上下文的回收与恢复)。

### 运行与判定

遵守 [公共执行约定](testing-guide.md#公共执行约定)，检查 `[TEST][UNIT] BEGIN/RESULT`。至少一个实际 case、计划 case 齐全、实际断言与必要 cleanup/restore 通过才 PASS。

同一试玩中的 unit/integration 使用共同本端锁。完整集成内部调用 unit 领域时，子运行以独立 runId/parent 关联，不重复取得外层锁，不把顺序依赖当正常隔离。报告区分单元范围通过、需求覆盖完整、正式 E2E 和视觉验收，不借历史结果补本轮证据。

## 集成测试

### 范围与目录

通过现有业务接口或 Studio 测试接口编排真实运行时行为，适用于多阶段状态流转、真实资源、多组件协作、生命周期、故障与恢复、可观测异步效果，以及模拟 Session/快照驱动真实组件、角色或预览资产。

纯逻辑优先 [单元测试](testing-guide.md#单元测试)，正式业务传输链路进入 [E2E](testing-guide.md#正式跨端-e2e)。GM 指令可作业务适配，但不要求全局 GM 表或修改 main 接入测试。

| 位置 | 职责 |
|---|---|
| `server/test/integration_test.lua` | 显式 player/context、领域选择、完整验收与本端锁 |
| `client/test/integration_test.lua` | 显式可恢复 Session/消费者、客户端本端锁 |
| 各端 `test/integration/*_test.lua` | 实际 Game/资源/时序、真实客户端组件或具名受控依赖用例 |
| 各端 `test/utility/*.lua` | 正式局前置、恢复、绑定、诊断和只读覆盖聚合 |
| `common/test/{framework,fixtures,runner}.lua` | 统一结果、拥有权、等待、基线与遗留阻断 |

证据范围必须分开声明：真实 Game 状态回调只证明本地业务发布；模拟快照只证明消费/交互；模拟信号不证明真实离服/死亡或生产异步；固定随机、指定测试数据和 GM 改状态不冒充自然流程。集成断言不提供帧级物理精度，也不替代截图视觉验收。

### 入口与夹具

推荐服务端 `RunForTest(player, context, suiteName)`、客户端 `RunForTest(restoreContext, suiteName)`，以项目实际接口为准。先解析选择并校验正式上下文，之后才允许业务写入；不自动选第一个玩家、不读取隐藏默认局、不跨 realm require。

common 仅放拥有权、等待、普通表快照与基线工具；服务端接管/重建正式局、路由和 pending 检查留 server，客户端 Session/HUD/preview 绑定、角色位置和输入恢复留 client。接口与逆序规则见 [夹具与适配](test-framework.md#fixtures哪些放-common) 和 [恢复约定](test-framework.md#正式上下文的回收与恢复)。

- 取得资源后立即登记销毁；共享配置保存原引用和值。
- case 内先登记恢复，再登记依赖资源清理，使逆序回收先清资源后恢复。
- 返回 false、抛错或失败断言增量都判清理失败，不吞掉 pcall 错误。
- 恢复前检查必要回收与业务诊断；失败不再分配新局或接入新 Session。
- case 与 run 的恢复要求各自实际证明，失败不能被别处成功覆盖。
- 运行终结后按最终报告决定释放锁或保留遗留阻断。

### 领域用例与异步

正常路径验证实际业务效果，不只检查适配器返回 true；边界覆盖重复、非法状态、空集合/满额、异步完成与取消。资源同时检查业务记录和实际资源/连接/计时器诊断，重复运行后正式业务仍可继续。

等待使用有界 predicate/完成信号；固定延迟只辅助画面/采样稳定，不证明完成。事件/Task/timer 回调独立保护、收集错误并校验代际；外层 pcall 不捕获未来回调异常。终结前停止本轮动作，不只禁止日志却保留副作用。

客户端模拟测试显式传可恢复正式上下文；临时 Session 销毁、订阅归零后恢复正式绑定，并实际查询状态。节点或属性通过不代表视觉通过，仍需独立截图确认。

### 定向、完整验收与收尾

- 定向 suite 只代表所选范围，覆盖可 PARTIAL，不借历史完整结果补本轮。
- 完整领域验收需要 unit 证据时，在同一锁内建立 UNIT 子 run，以 parent 关联，调度相同领域实现而不再次调用带锁入口。
- 先检查子报告必要 cleanup/restore；有遗留则父和共享 runner 保留阻断，不因父未创建资源而释放。
- 覆盖聚合只读本轮 case/assertion；必要循环绑定期望集合，完整模式传 `requireCompleteCoverage=true`，缺覆盖不能 PASS，见 [覆盖证据](test-framework.md#覆盖证据与收尾)。
- 服务端完整集成不代表客户端集成或 E2E 已执行，各范围独立列证据。

遵守 [公共执行约定](testing-guide.md#公共执行约定)，检查 `[TEST][INTEGRATION] BEGIN/RESULT` 与必要 UNIT 子报告。至少完成适用的定向和重复完整回归，核对双端正式状态、拥有资源、绑定/订阅、错误缓冲及完整日志；停止试玩后确认 idle。自测的受控失败不计玩法覆盖。

## 正式跨端 E2E

### 证据范围

```text
测试编排 → 实际客户端业务操作 → 正式请求事件 → 服务端校验/权威状态
         → 正式状态事件 → 目标客户端 Session/消费者 → 可观测事实与断言
```

控制事件只通知执行步骤/报告事实，不替代业务结果。GM、固定随机和直接服务端 API 可作明确记录的前置；自然抽取、真实输入、网络延迟需另有证据。模拟 Session、快照注入和直接服务端调用属于 [集成测试](testing-guide.md#集成测试)，不能冒充正式 E2E。Studio 正式事件 E2E 不等于公网、物理触摸或生产非 Studio 验收。

### 文件职责与项目接口

遵守 [目录规范](test-framework.md#测试目录与职责)：服务端根入口、客户端执行器放各端 test 顶层，场景放 e2e 子目录，专用适配放 utility，不把场景业务断言堆到执行器。

| 位置 | 职责 |
|---|---|
| `common/test/framework.lua` | 结果/断言/清理、显式取得 Command/Report 控制通道 |
| `common/test/fixtures.lua` | 通用拥有权、等待与基线，不调用各端业务模块 |
| `common/test/runner.lua` | 本端互斥，不承担跨端预约 |
| `server/test/e2e_test.lua` | 显式目标/上下文、根运行、握手、步骤、权威断言、报告验证 |
| `client/test/e2e_client.lua` | 显式 Start/Stop、命令校验、场景分派、事实报告、本地回收编排 |
| 各端 `test/e2e/*_test.lua` | 具体场景权威断言/具名动作/正式状态消费，接收显式上下文 |
| 各端 `test/utility/*.lua` | 本端业务适配、资源诊断和恢复，不复制算法、不反向启动入口 |

推荐项目接口（不是引擎 API）：服务端 `ListSuitesForTest()` / `RunForTest(player, context, suiteName)`；客户端 `ListSuitesForTest()` / `StartForTest(options)` / `StopForTest()` / `GetDiagnosticsForTest()`。options 明确适配、允许套件与步骤，不预设 `_G.GM`、manager 或 session 的统一接口。

require/枚举不安装监听；Start 只安装控制监听并进入可预约状态，不执行业务或输出完整 PASS。重复 Start 不叠加连接，Stop 可重试且幂等。客户端 run 由 BEGIN_RUN 建立，以服务端根 run 为 parent；本端运行体可 yield，回调错误交给运行体，不在事件回调内嵌套 Case。

缺对应实现时声明 NOT_IMPLEMENTED，有效调用返回 `BLOCKED/E2E_NOT_IMPLEMENTED`；非法参数/未知 suite 为 REJECTED。不能用空 run、成功 skip、自动降级为集成测试代替。本文规定接入契约，不包含任意玩法都可直接运行的业务执行器。

### 控制通道与消息信封

[framework.lua](framework/common/test/framework.lua) 的 `GetEventsForTest()` 显式、每端复用 `QATestCommand` / `QATestReport`。双方使用同名通道，先连接接收端再发消息，不创建/销毁/替换正式业务事件。

| 通道 | 方向 | API |
|---|---|---|
| Command | server → 指定 client | `FireClient(player, payload)`、客户端 `OnClientEvent` |
| Report | client → server | `FireServer(payload)`、服务端 `OnServerEvent(player, payload)` |

身份来自 OnServerEvent 的 player，不相信 payload 自报 playerId；不广播测试动作。控制数据只传有界可序列化事实/标识，不传 ctx、函数、资源或业务实例。正式业务 payload 继续使用项目自身校验。

| 协议字段 | 约束 |
|---|---|
| `v` | 协议版本，如整数 1 |
| `op` | 具名操作；未知命令拒绝，不动态执行 Lua 字符串 |
| `run` | 服务端根 runId，每次尝试独立，不与客户端 runId 混用 |
| `epoch` | 本会话单调递增代际，同套件重复运行不复用 |
| `suite` / `case` / `step` | 稳定标识，报告匹配当前期望步骤 |
| `request` | 每个控制请求唯一的相关 ID，响应原样关联 |
| `data` | 有界参数/实际事实，按 op 校验结构与范围 |
| `client_run` | 客户端报告的 runId，与 parent/run 关联 |

| Command op | Report op | 意义 |
|---|---|---|
| `PROBE` | `READY` / `BUSY` / `ERROR` | 就绪/本端占用，READY 不代表通过 |
| `BEGIN_RUN` | `STARTED` / `ERROR` | 预约目标客户端并启动独立 run |
| `EXECUTE` | `STEP_DONE` / `ERROR` | 预定义业务动作，正式状态后报告事实 |
| `FINISH` / `CANCEL` | `FINISHED` / `ERROR` | 停止、清理、恢复，FINISHED 携带实际客户端结果 |

握手 request/run/epoch 始终一致。服务端先装报告监听再 PROBE，客户端显式 Start 后响应。可在有界等待内重发同一 PROBE request；BEGIN_RUN/EXECUTE 不盲目重发。重复命令返回缓存或明确 DUPLICATE，不重复正式操作。

### 正常执行顺序

1. **发现与校验**：读取描述及正式请求/状态通道，解析 suite，校验显式 player/context；服务端取得本端锁，检查可恢复前置，不提前写业务或创建资源。
2. **预登记收尾**：根 run 内写入/发命令前登记停止/取消、监听清理和恢复。按逆序安排先尝试远端 FINISH/CANCEL 并等结果，再断报告监听，不到收尾时才登记资源。
3. **就绪与预约**：客户端显式 Start；服务端有界 PROBE，READY 匹配发送者/run/epoch/request/能力集。集成忙时 BUSY；BEGIN_RUN 原子检查并占用，客户端持本端锁至终结。
4. **正式操作**：EXECUTE 只调用预注册动作，经实际 UI 回调或正式 API 发送正式请求；scope 写明输入方式，回调不冒充物理触摸。
5. **等待并断言**：服务端等权威状态，客户端等正式版本与消费者完成；有界 predicate/完成信号，不以延迟证明完成，每步使用稳定 assertionId。
6. **聚合与停止**：等必要步骤与客户端收尾；客户端取消任务、回收资源/监听、恢复绑定后终结自身 run；RESULT 后通过控制通道发 FINISHED，不继续写该 run 测试日志。
7. **最终核验**：服务端校验 FINISHED、必要客户端报告与清理/恢复，检查自有资源及正式上下文后终结根 run。根 RESULT 晚于全部必要客户端结果，缺报告或失败不能 PASS。

执行器可跨轮保留控制监听，但归执行器而非已结束 run 单独记账，最终 Stop 回收；若每轮 Stop，新轮重新 Start/握手。旧 run 回调不得继续写业务或日志。

### 报告验证与隔离

服务端检查真实目标 player/业务归属、payload 类型与 v/op、run/epoch/request、suite/case/step、客户端 runId/parent；状态版本和业务身份不得回退或串局，事实必须实际观测而非 expected 回显。

必要 assertionId/样本集合、失败/执行计数、cleanup/restore 一致；单个 passed=true 不足。服务端独立查询权威状态，客户端报告不能授权跳过正式校验或改权威结果。

旧代际/其他玩家报告不采信、不污染断言，仅记有界诊断；当前轮损坏结构、错误步骤、ERROR 明确失败。按相关 ID 去重，不重复计断言或推进步骤。客户端同样校验归属及步骤白名单，禁止任意字符串执行。

### 超时、停止与错误

- 区分握手、动作、正式状态、报告和停止超时，使用稳定原因码，不仅增加 sleep。
- 事件/Task/timer 回调独立 pcall，错误放当前 epoch 队列，运行体等待时检查；WithRun 不自动捕获未来回调异常。
- 动作检查 captured epoch/取消状态；Stop 先使代际失效、禁止发请求，再取消计时器、断本轮连接、收回资源，最后核验正式绑定和错误缓冲。
- 客户端离开/报告丢失，服务端仍回收本端；远端恢复无法证明则失败/保留遗留，不把发过 CANCEL 当完成。
- 未启动时 Stop 返回一致状态；已启动时尝试所有独立清理，失败句柄保留供重试，不清空引用后假称成功。
- 本端清理失败保留本端阻断，服务端终结后保留跨端遗留；仅实际恢复检查后解除，超时不自动重跑破坏性场景。

### 运行与验收

按 [公共执行约定](testing-guide.md#公共执行约定)启动并记录会话，客户端显式 Start，再调用实际服务端入口。按 [日志协议](test-framework.md#结果与日志)检查 `[TEST][E2E] BEGIN/RESULT`、根和必要客户端报告。Start、STEP_DONE、CLI 成功或 0 error 均不单独代表通过；最后停止执行器、停止试玩并查询 idle。视觉仍需独立截图确认。

| 类别 | 必要用例 |
|---|---|
| 正常 | 正式操作、权威变化、正式下发、实际消费及双端恢复 |
| 身份/版本 | 旧 run/epoch、其他玩家、串局、过期状态不能满足本轮 |
| 协议 | 重复步骤不重复操作；未知动作、损坏报告、缺必要样本不能 PASS |
| 生命周期 | 重复 Start/Stop、Start 后 Stop、执行中取消、连续两轮无连接累积 |
| 故障 | 客户端异常、正式状态超时、报告丢失/离开、Stop 失败、下一轮阻断 |
| 互斥 | 各端 unit/integration/E2E 冲突拒绝，服务端锁不掩盖客户端忙碌 |
| 证据 | BEGIN/RESULT 成对、parent 正确、根结果最后、无晚到副作用 |

报告分别列已执行范围、模拟前置、真实正式链路、未执行/阻断项、双端恢复与日志证据；未实现 E2E 不能升级为地图整体验收通过。
