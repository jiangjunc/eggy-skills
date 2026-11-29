---
name: eggy-se-qa-eui
description: |
  EggyUI 自动化测试助手。当用户需要为 EggyUI Lua 代码生成自动化测试、
  运行测试并分析结果、或根据测试失败自动修复代码时启用本技能。
  适用场景包括：为已有 UI 模块生成测试文件、运行测试后分析日志和截图、
  发现问题后自动修复 UI 代码或测试代码。
  也适用于涉及服务端触发 UI、游戏事件触发弹窗等跨端 UI 需求场景，
  只要最终产物需要 UI 测试验证，都应激活本技能。
  支持 testspec 快速路径：当 dev skill 生成了 testspec 文件时，跳过代码分析
  直接设计测试场景，大幅缩短测试生成时间。
  无 testspec 时自动从代码反推生成 testspec，统一测试构建流程。
  内置基础检查（语法/API合规），在运行前拦截致命问题。
---

# EggyUI 自动化测试助手

读 testspec(或读代码并生成 testspec) → 基础检查 → 按功能场景写测试 → 运行+截图 → 看日志+截图分析 → 修代码重试。**整个流程一气呵成，不在步骤间暂停询问用户。**

## 工作流程

```
构建测试 ──> 执行测试 ──> 审查修复(最多5轮)
   │             │             │
   ▼             ▼             ▼
 testspec驱动  editor-cli    日志+截图分析
 基础检查       截图          修代码→重跑
 编写测试代码   AI轮询日志stop
```

### 构建测试

**必须读取**：[`references/test-guide.md`](references/test-guide.md)

- **快速路径**：`test/testspec_{模块名}.md` 存在 → 读取，跳过代码分析/Name注入/生成
- **完整路径**：读代码 → 注入 Name → 生成 testspec → 汇合
- **汇合后**：基础检查 → 按功能场景编写测试 → 自检
- 确保 `test/test_framework.lua` 存在（从 `references/test_framework.lua` 复制）

### 执行测试

**必须读取**：[`references/run-and-review-guide.md`](references/run-and-review-guide.md)

通过 `$CLI exec` 注入测试代码，AI 轮询日志等待完成。测试代码用 `TF.screenshot()` 输出稳定视觉检查点，外部再用 `$CLI screenshot game` 获取图片；运行时没有直接截图 API。

### 审查修复

**必须读取**：[`references/run-and-review-guide.md`](references/run-and-review-guide.md)

日志 + 截图综合分析 → 修 UI 代码或测试代码 → 重跑。最多 5 轮，第 4~5 轮强制换修复方向。

> **节点树可离线核对**：需要确认节点增减、父子层级、名称与 id 时，用技能包 `bin/eui.exe export` 导出 `UITree.md` / `UIData.json` 做静态比对；快照来自已保存的存档，改过 UI 后必须重新导出（见 [EUI 离线导出](../../../../_shared/eui-export.md)）。

## 全局约束

1. **绝不修改 `client/main.lua`** — 测试通过 `$CLI exec --platform client` 动态注入
2. **exec 内部统一单引号** — 每轮 stop/restart 保证全新环境
3. **testspec 驱动** — 无 testspec 时自动生成，所有路径统一由 testspec 驱动测试编写
4. **截图是主力验证** — 布局/居中/美观通过截图分析，代码断言验证逻辑状态
5. **自动修复不问用户** — 发现报错直接修改代码，连续两轮相同错误必须切换方向
6. **修改 UI 代码后必须同步 testspec** — 修复阶段若修改了 UI 代码的节点结构（增删节点、改变节点类型、改变父子层级）或交互逻辑（属性变化、事件行为、常量值），必须立即更新对应的 `test/testspec_{模块名}.md`，保持 testspec 与代码一致

## Reference 文件索引

| 阶段 | 文件 |
|------|------|
| 构建测试 | [`test-guide.md`](references/test-guide.md) |
| 构建测试 | [`test_framework.lua`](references/test_framework.lua) |
| 执行+审查 | [`run-and-review-guide.md`](references/run-and-review-guide.md) |
