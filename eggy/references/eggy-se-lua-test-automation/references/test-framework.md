# 测试框架代码参考与接入

## 先复用，再补齐

测试类型选择与具体流程见 [统一测试指南](testing-guide.md)：[单元测试](testing-guide.md#单元测试)、[集成测试](testing-guide.md#集成测试)、[正式跨端 E2E](testing-guide.md#正式跨端-e2e)。

先检查工程的测试入口、断言、夹具、锁和结果格式；已有等价能力时扩展现有实现，不覆盖文件、不并行安装第二套框架。以下文件是无业务依赖的参考实现，需要适配当前工程路径并完成验证。

| 参考文件 | 工程落点 | 职责 |
|---|---|---|
| [framework.lua](framework/common/test/framework.lua) | `common/test/framework.lua` | run/case/assertion、日志、清理、恢复汇总、显式测试通信通道 |
| [fixtures.lua](framework/common/test/fixtures.lua) | `common/test/fixtures.lua` | 资源登记、有界等待、普通表比较、调用方指定的基线核验 |
| [runner.lua](framework/common/test/runner.lua) | `common/test/runner.lua` | 本端串行锁、静态枚举、选择与执行、终结后的遗留阻断 |
| [framework_test.lua](framework/common/test/framework_test.lua) | `common/test/framework_test.lua` | 不依赖玩法的失败路径自测，不能计入玩法覆盖 |

复制后的 require 路径是 `common.test.*`，不能直接从 Skill 目录 require。不要把业务覆盖清单、固定场景数或项目经理接口加入这些公共模块。

## 测试目录与职责

新建 unit/integration/E2E 测试采用以下组织：`server/test/`、`client/test/` 顶层放稳定入口，具体用例放对应测试类型的子目录，本端专用夹具和适配放 `utility/`。这是工程落地目录，不是 Skill 内参考文件的加载路径。

```text
common/test/
├─ framework.lua              # 公共断言、生命周期和结果
├─ fixtures.lua               # 双端通用夹具工具
├─ runner.lua                 # 本端调度与互斥
└─ framework_test.lua          # 可选框架自测，不属于玩法用例

server/test/
├─ unit_test.lua              # 单元测试入口
├─ integration_test.lua       # 集成测试入口
├─ e2e_test.lua               # E2E 根运行入口
├─ unit/
│  └─ <domain>_test.lua        # 单元领域用例
├─ integration/
│  └─ <domain>_test.lua        # 集成领域用例
├─ e2e/
│  └─ <scenario>_test.lua      # E2E 服务端场景与权威断言
└─ utility/
   └─ <adapter>.lua           # 服务端专用上下文、夹具和覆盖聚合

client/test/
├─ unit_test.lua              # 按需：客户端单元测试入口
├─ integration_test.lua       # 客户端集成入口
├─ e2e_client.lua             # E2E 客户端执行器入口
├─ unit/
│  └─ <domain>_test.lua        # 按需：客户端单元领域用例
├─ integration/
│  └─ <domain>_test.lua        # 客户端集成领域用例
├─ e2e/
│  └─ <scenario>_test.lua      # 客户端场景动作与消费断言
└─ utility/
   └─ <adapter>.lua           # 客户端专用绑定、夹具和诊断适配
```

- 仅创建实际需要的入口、子目录与模块，不为对齐目录树创建空壳。示例占位名称需替换成实际领域/场景名。
- **入口薄、用例下沉**：入口负责环境/参数校验、静态套件注册、互斥、运行编排与结果汇总，不堆积领域断言或复制业务逻辑。新增用例优先扩展对应子目录，并在入口注册。
- **用例模块**负责具体操作、断言及本 case 的资源登记，接收入口传入的 ctx 和显式业务上下文；不反向 require 入口、不自行启动整套测试。领域模块使用 `CaseCountForTest()` / `RunForTest(ctx, ...)` 契约；E2E 客户端动作模块按执行器的具名步骤协议接入，不强求相同签名。
- **utility 模块**只提供本端支撑；需求覆盖聚合只读证据，不隐式执行用例。可跨端复用且无各端依赖的工具才提到 `common/test/`。
- require 使用完整端前缀，例如 `server.test.unit.rules_test`、`client.test.integration.view_test`，不能使用缺少端目录的 `test.unit.*`。
- 已有工程优先复用等价入口与分层，不仅为统一命名强制搬迁。

## 分层与依赖方向

稳定入口 → 对应子目录中的领域用例及本端 utility → common 测试工具。

- `common` 不 require `server` 或 `client`；服务端不 require 客户端，反之亦然。
- `common/test/runner.lua` 的锁是每端各自的进程内状态；E2E 需要额外就绪/占用协议，不能用服务端锁代替客户端锁。
- 领域模块提供 `CaseCountForTest()` 和 `RunForTest(ctx, ...)`；稳定 caseId 在一个 run 内唯一，参数样本使用稳定 assertionId。
- 入口提供 `ListSuitesForTest()`，静态返回 id/name/realm/kind/fixtures/evidence/status，不加载领域实现或创建资源。
- nil 选择全部；空串/非字符串为 `INVALID_SUITE_NAME`；未知字符串为 `UNKNOWN_SUITE`；未实现为 `BLOCKED/NOT_IMPLEMENTED`。校验失败不能写业务世界。
- require 不连接事件、不创建单位/计时器。模块加载和执行入口均以 `RunService:IsStudio()` 保护；在非 Studio 中不安装测试能力。

## Fixtures：哪些放 common

| common 通用夹具 | server/client 项目夹具 |
|---|---|
| `NewForTest(ctx, {scope})`，默认 case | 服务端真实玩家、管理器、正式局前置校验 |
| `OwnForTest(label, destroy)`、`TrackForTest(label, cleanup)` | 服务端局接管、重新分配、路由/待清理集合验证 |
| `WaitForTest(predicate, label, attempts, interval)` | 客户端 Session/HUD/preview 绑定、角色和相机恢复 |
| `CaptureForTest(id, read, equal)`、`Assert*ForTest` | 引擎对象销毁方法、单位/Tween/连接/计时器诊断 |
| `CopyForTest/SameForTest` 仅用于无环普通表 | 引擎对象、元表、循环引用的专用快照策略 |

`CaptureForTest` 在资源创建之前登记，逆序清理时最后核验；资源取得后立即登记销毁，在后续可失败操作之前完成。读取函数返回独立标量或普通表快照；必要时传专用比较器。世界集合只能证明可枚举对象集合一致，不能证明连接、计时器和内部状态已恢复。多人/客户端动态场景优先检查测试拥有资源，不默认要求整个 World 完全静止。

### 正式上下文的回收与恢复

1. 由调用方显式传入可恢复的业务上下文，不自动选第一个玩家、不读取隐藏默认局。
2. 写入前校验允许接管的状态，并捕获必要配置引用/值、路由和资源基线。
3. 在当前 case 内先登记恢复回调，再登记其依赖资源的销毁；清理按登记逆序执行。
4. 恢复回调先检查 `ReclaimVerdictForTest(ctx)` 及项目资源诊断，任何必要回收失败都不能创建新局或重新绑定业务。
5. 调用 `RequireRestoreForTest(ctx)` 提出要求；实际恢复且验证通过后才 `MarkRestoreForTest(ctx, true)`。失败标 false，后续成功不抹掉失败。
6. case 内的恢复要求属于该 case；case 外属于 run。二者分别记账，不能用另一 case 或全部 case 成功替代独立 run 的恢复。

## 框架接口与执行方式

- `WithRunForTest(metadata, execute)`：metadata 包含 kind、realm、scope、selection，以及可选 parent、coverageStatus、requireCompleteCoverage；execute 接收 ctx。
- `CaseForTest(ctx, suiteId, caseId, name, body, options)`：body 同步执行但可 yield；options 可记录 scope/fixtureOverrides。不要嵌套 case。
- `AssertForTest(ctx, assertionId, label, ok, detail)`、`AssertEqualForTest(...)`：只记录实际执行证据。普通断言失败不自动抛错；若后续操作依赖该前置，应显式停止该 case，不能失败后继续破坏现场。
- `OnCleanupForTest(ctx, 'case'|'run', label, fn)`：逆序清理，抛错、返回 false 或失败断言增量均使清理失败；清理期间不再登记新资源。
- `Runner.WithLockForTest(metadata, execute, validate)`：validate 可选、只读，返回 true 或 false/原因码。锁保持到框架终结后，检查最终 cleanup/restore，再决定解锁或保留阻断。
- `Runner.RunSelectionForTest(ctx, suites, selection, ...)`：在已有锁内调度；全量入口取子运行证据时不要再次调用带锁外层入口。
- 父运行必须校验所有必要子报告。子清理/恢复有遗留时调用 `Runner.BlockForTest('CHILD_EVIDENCE_LEFTOVER')`，停止写资源；不能用父未创建资源覆盖子遗留。
- `ClearBlockedForTest(reason)` 不执行恢复，只解除匹配原因；仅在独立检查证明实际遗留已清除后调用。

## 结果与日志

测试自有日志统一由 framework 的 `EmitForTest(kind, event, fields)` 输出，一次 print 一个完整字符串。固定标识由模块内 `LOG_PREFIX = "[TEST]"` 定义，kind 来自运行 metadata 的 UNIT/INTEGRATION/E2E，与文件名、套件名及 realm 无关。正文前缀为 `[TEST][UNIT]`、`[TEST][INTEGRATION]` 或 `[TEST][E2E]`。事件为 BEGIN/CASE/ASSERT/CLEANUP/RESTORE/COVERAGE/DETAIL/RESULT；框架负责 BEGIN 和 RESULT，领域用例不自行拼接前缀或输出运行级结果。

日志检索应按字面量匹配完整前缀；正则需转义方括号。解析器先从日志正文匹配 `^\[TEST\]\[(UNIT|INTEGRATION|E2E)\] ([A-Z]+) `，再解析后面的 key=value；前缀和 kind 不参与字段百分号编码。

- 同一次正常终结的尝试恰好一个 BEGIN、一个最终 RESULT。限定 `play-session + realm + run`，父子 run 用 parent 关联。
- 标量使用空格分隔的 key=value；字符串按 UTF-8 字节百分号编码，仅 ASCII 字母数字及 `._:-` 保留。来源字段用 `source_run/source_realm`，禁止重复 run/realm 等元数据键。
- RESULT 包含 v/run/parent/realm/selection/scope/status、cases_total/passed/failed/not_run、assertions_passed/failed、cleanup/restore/coverage、requirements_total/passed/failed/not_run/not_applicable、reason/message。
- PASS 表示所选范围的 case、断言、必要清理和恢复通过。空运行、计划 case 缺失不能 PASS。FAIL、BLOCKED、REJECTED 分开记录，已有执行失败不能被后续阻断掩盖。
- 定向运行允许 PASS/PARTIAL；声明完整覆盖时传 `requireCompleteCoverage=true`，缺覆盖为 FAIL。无需求覆盖请求用 NOT_REQUESTED，不填虚构 COMPLETE。
- CLI exec 成功不代表测试完成；强停、崩溃或无限等待可能只有 BEGIN，外部应标未完成，不补伪 RESULT。

## 覆盖证据与收尾

覆盖聚合只处理本轮已执行证据，不调用业务、不补跑测试。必要要求绑定具体 caseId/assertionId，参数循环列出期望集合，缺任何样本均为缺证据；不要用同名 case、通配前缀存在一条或总断言数代替齐全性。N/A 需要明确依据，不算执行通过。完整验收门禁由项目定义，不固定场景数或 N/A 数量。

`CoverForTest(ctx, status, counts, detail)` 的 counts 使用 `requirementsTotal/requirementsPassed/requirementsFailed/requirementsNotRun/requirementsNotApplicable`。聚合器将每项需求归为互斥类别：证据齐全且通过、实际失败、证据缺失或未执行、经确认不适用；总数等于这四类之和，计数均为非负整数。未请求需求覆盖时默认全零且状态为 NOT_REQUESTED；COMPLETE 需所有适用需求证据齐全且通过。框架记录聚合器提供的状态与计数，不根据用例数量自动推断需求覆盖。项目专用统计或迁移信息可放 detail，返回于 `report.coverageDetail`，不进入公共 RESULT 固定字段，也不替代必要需求证据。

重复回归后检查业务状态、测试拥有资源、连接/计时器、错误缓冲、完整日志和停止后 idle。外层 pcall 不捕获未来异步回调异常：回调需要独立保护、错误队列、运行代际校验及有界完成等待，不能在必要任务完成前打印 PASS。

框架接入后执行 `require('common.test.framework_test').RunForTest()`；其中预期失败子 run 由外层观察断言验证。另验生产模块适配、真实 Studio/非 Studio、引擎资源、真实跨端事件与视觉表现；离线 Lua 自测不能替代这些验收。
