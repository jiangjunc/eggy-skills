---
name: eggy-se-lua-test-automation
description: |
  面向蛋仔状态同步（SE）编辑器的 Lua 地图测试自动化指南。
  使用场景：单元测试、运行时集成测试、正式跨端 E2E、测试框架接入及功能修改后的验证。
---

# Lua 测试自动化指南

## 专业的测试流程

1. **发现现有测试体系**：检查入口、领域用例、公共框架、夹具和日志格式；优先复用，不覆盖已有实现或安装第二套等价框架。
2. **分析目标与证据范围**：区分逻辑组件、真实运行时、模拟客户端、正式跨端链路和视觉表现，按下表选手段。
3. **制作测试用例**：覆盖正常、边界、重复回归；涉及资源/绑定时同时设计失败回收与恢复证明。
4. **执行与审查**：核对实际运行结果、清理恢复、覆盖缺口和完整日志；需要视觉判断时进入截图流程。CLI 提交成功不等于测试通过。

## 测试手段

| 测试方式 | 适用场景 | 简单例子 | 证据边界 |
|---|---|---|---|
| [单元测试](references/testing-guide.md#单元测试) | 逻辑接口、独立数据组件、纯函数、数据规则、逻辑分支、独立实例和快速回归 | 配置表数值校验、结算公式、背包容量边界 | 优先复用框架；用独立实例或可证明的快照恢复隔离；受控依赖注明范围，不宣称真实引擎或网络 |
| [集成测试](references/testing-guide.md#集成测试) | 真实 Game、单位、资源、状态机、生命周期，或受控 Session/快照驱动实际客户端组件 | 创建真实单位后验证状态流转、HUD 会话绑定、失败回收与恢复 | 区分真实与模拟范围；正式请求和状态传输的完整链路走 E2E |
| [正式跨端 E2E](references/testing-guide.md#正式跨端-e2e) | 实际客户端操作 → 正式请求 → 服务端权威处理 → 正式下发 → 目标客户端消费 | 点击购买后，另一客户端收到权威状态；断线或迟到报告被正确回收 | 双端就绪、run/epoch/parent、清理恢复都要有证据；缺实现明确阻断 |

> 视觉结果另用截图验收；代码断言不能替代视觉判断。

## 测试用例构造

1. **正常路径**：验证主流程能走通，覆盖核心功能链路
2. **边界条件**：满额、空值、重复操作、非法状态等极端场景
3. **回归验证**：改代码后重跑已有用例，确保未引入新问题

自动化测试擅长覆盖正常路径和回归验证——可重复、可批量执行。边界条件部分可自动化，但需要人工补充意料之外的场景。表现层面始终需要人工判断。

## 公共框架参考

三类测试的编写与执行统一阅读 [单元、集成与 E2E 测试指南](references/testing-guide.md)。

编写或接入 unit/integration/E2E 时读取 [测试框架接入](references/test-framework.md)，遵循其中的 [测试目录与职责](references/test-framework.md#测试目录与职责)：`server/test/`、`client/test/` 顶层放稳定入口，具体用例放 `unit/`、`integration/`、`e2e/`，本端专用支撑放 `utility/`，通用框架放 `common/test/`；目录按需创建，已有等价分层优先复用。需要代码时按需读取：

- [framework.lua](references/framework/common/test/framework.lua)：统一 run/case/assertion、单行日志和最终结果；日志由唯一出口拼接 `[TEST][UNIT|INTEGRATION|E2E]`，具体格式与解析见 [结果与日志](references/test-framework.md#结果与日志)。
- [fixtures.lua](references/framework/common/test/fixtures.lua)：可放在 common 的拥有权、等待和基线工具；正式局/Session 适配仍在各端。
- [runner.lua](references/framework/common/test/runner.lua)：本端调度和遗留阻断，不替代 E2E 跨端占用协议。
- [framework_test.lua](references/framework/common/test/framework_test.lua)：框架失败路径自测，不计入玩法覆盖。

没有必要证据不判 PASS；未实现、被占用、非法选择、实际失败分别记录。定向通过不等于全量覆盖，模拟证据不等于正式链路，Studio 守卫不等于已做生产验收。测试模块按需加载，环境保护采用 `RunService:IsStudio()`。

## 相关技能与指南

- [单元、集成与 E2E 测试指南](references/testing-guide.md)
- [测试框架接入](references/test-framework.md)
