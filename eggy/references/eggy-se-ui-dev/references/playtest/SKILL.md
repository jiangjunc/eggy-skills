---
name: eggy-se-eui-playtest
description: |
  EggyUI 试玩自测助手。当用户需要为 EggyUI Lua 代码准备试玩自测、注入自测脚本、
  执行试玩并通过日志断言 + 截图审查验证 UI 效果、或在发现问题后自动修复代码时启用本技能。
  适用场景包括：已有 UI 模块检查、跨端 UI（服务端触发 UI、游戏事件触发弹窗）验证、
  定时器/CD/弹窗等交互效果验证、以及根据失败结果自动修复 UI 代码或自测脚本。
  支持 testspec 快速路径：存在 `client/test/ui/testspec_{模块名}.md` 时跳过代码分析直接设计场景；
  没有 testspec 时自动从代码反推生成，统一由 testspec 驱动。
  运行前执行基础检查（语法 / API 合规），拦截致命问题；自测资产统一放在 `client/test/ui/`，
  不注册到公共 unit/integration/E2E 入口。
---

# EggyUI 试玩自测助手

读 testspec（或读代码并生成 testspec）→ 基础检查 → 写自测脚本 → 启动试玩并注入 → 看日志断言 + 截图审查 → 修代码重试。**整个流程一气呵成，不在步骤间暂停询问用户。**

## 执行边界与人工判断

- **可自动执行**：启动试玩、注入自测脚本、轮询日志、断言节点结构与状态、触发 CLI 截图。
- **需要人工判断**：截图的布局、可读性、颜色、遮挡和视觉风格（AI 负责逐项审查并给出 PASS/FAIL）。
- **可沉淀的 case**：截图步骤可以整理成可重复执行的 E2E 风格 case；视觉结论仍属于试玩自测，不由脚本断言替代。

## 工作流程

```
准备自测 ──> 启动试玩并执行 ──> 截图审查与修复(最多5轮)
   │             │             │
   ▼             ▼             ▼
 testspec驱动  editor-cli    日志+截图分析
 基础检查       外部截图      修代码→重跑
 编写自测脚本   AI轮询日志stop
```

### 准备自测

**必须读取**：[`references/test-guide.md`](references/test-guide.md)

- **快速路径**：`client/test/ui/testspec_{模块名}.md` 存在 → 读取，跳过代码分析、Name 注入和 testspec 生成
- **完整路径**：读代码 → 注入 Name → 生成 testspec
- **汇合后**：基础检查 → 按功能场景编写自测脚本 → 自检
- 确保 `client/test/ui/ui_playtest_framework.lua` 存在，从 [`references/ui-playtest-framework.lua`](references/ui-playtest-framework.lua) 复制
- 自测脚本写入 `client/test/ui/{模块名}_playtest.lua`，通过 `require("client.test.ui.{模块名}_playtest")` 注入

### 启动试玩并执行

**必须读取**：[`references/run-and-review-guide.md`](references/run-and-review-guide.md)

`$CLI play start` → 轮询 `$CLI status` 直到 `In Game Runtime: True` → `log trace` 检查启动错误 → `$CLI exec --platform client` 注入 → AI 定点轮询 `[TEST:END]`。截图由 `$CLI --json screenshot game` 在稳定状态完成，Lua 内只输出 `[TEST:SCREENSHOT_REQUEST]` 检查点。

### 截图审查与修复

**必须读取**：[`references/run-and-review-guide.md`](references/run-and-review-guide.md)

日志 + 截图综合分析 → 修 UI 代码或自测脚本 → 重跑。最多 5 轮，第 4~5 轮强制换修复方向。

## 全局约束

1. **只在 Studio 运行**：自测脚本和框架入口都使用 `RunService:IsStudio()` 守卫；非 Studio 直接返回，不创建节点、不启动计时器、不注册事件
2. **绝不修改 `client/main.lua`**：自测脚本通过 `$CLI exec --platform client` 动态注入
3. **每轮 stop/restart**：保证全新环境（引号等 CLI 约束见下文「editor-cli 通用约束」）
4. **testspec 驱动**：没有 testspec 时自动生成，所有路径统一由 testspec 驱动自测脚本编写
5. **截图是主力验证**：布局、居中、美观通过截图分析，代码断言验证逻辑状态
6. **自动修复不问用户**：发现报错直接修改代码，连续两轮相同错误必须切换方向
7. **修改 UI 代码后同步 testspec**：修复阶段若修改节点结构（增删节点、改变节点类型、改变父子层级）或交互逻辑（属性变化、事件行为、常量值），必须立即更新对应的 `client/test/ui/testspec_{模块名}.md`
8. **目录固定**：testspec、自测脚本和框架都放在 `client/test/ui/`，不注册到公共测试入口
9. **每次运行只留一个最终视觉检查点**：需要审查多个状态 → 拆成多次独立运行，每次在目标状态结束并截图
10. **测试结束后清理本次截图**：审查完成（全部 PASS 或 5 轮耗尽）后，用 `$CLI log grep "\[TEST:SCREENSHOT\]" --play-session <id>` / `log grep "\[TEST:SCREENSHOT_REQUEST\]" --play-session <id>` 确认本次会话的截图，删除本次运行产生的图片，不动历史文件

## editor-cli 通用约束

> CLI 定位与通用约束见仓库常驻的 editor-cli 规则；命令全集与选项见 CLI 使用手册。

> 下文命令中的 `$CLI` 均指用户目录下的 editor-cli（Windows `%USERPROFILE%\.eggitor\cli\editor-cli.exe`、macOS `~/.eggitor/cli/editor-cli`）；调用时附 `--editor-instance <地图名|pid>` 指定目标实例。

## Reference 文件索引

| 阶段 | 文件 |
|------|------|
| 准备自测 | [`test-guide.md`](references/test-guide.md) |
| 准备自测 | [`ui-playtest-framework.lua`](references/ui-playtest-framework.lua) |
| 执行 + 审查修复 | [`run-and-review-guide.md`](references/run-and-review-guide.md) |
