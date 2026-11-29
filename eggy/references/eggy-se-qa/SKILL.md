---
name: eggy-se-qa
description: |
  蛋仔派对状态同步地图相关功能测试指南。

  使用场景：现有功能的回归测试、功能添加与修后的测试验证。
---

# 质量保证测试指南

## 专业的测试流程

1. **分析测试目标**：梳理功能特征——逻辑是否依赖运行时、是否涉及 UI 交互、是否有多阶段状态流转、是否需要主观感受
2. **选择测试手段**：根据目标特征匹配手段，可组合使用
3. **制作测试用例**：正常路径 → 边界条件 → 回归验证
4. **执行与审查**：运行测试，分析日志与截图，发现问题后修复重跑

## 测试手段

| 目标特征 | 推荐手段 | 说明 |
|---|---|---|
| 纯逻辑，不依赖运行时 | 代码审查 + [单元测试](references/features/eggy-se-qa-unit-test/SKILL.md) | 直接构造简单测试用例断言验证代码逻辑，简单高效 |
| 运行时行为、状态流转、跨端协同等 | [集成测试](references/features/eggy-se-qa-integration-test/SKILL.md) | GM API 编排流程，真实运行时验证 |
| 视觉效果 | （如果可以）截图验证 | 试玩中截 `$CLI screenshot game`，编辑器窗口 / 面板截 `eggy-shot`（`--region` 取单个面板，见 [截屏规范](../eggy-se-editor-cli/references/capture.md)），再配合读图工具识别 |
| 人工调试辅助（GM/调试面板） | [GM 面板](references/features/eggy-se-qa-gm-panel/SKILL.md) | 编写「配置即用」的 GM/调试面板脚手架，试玩时快速触发指令、改变状态辅助定位问题，`BindCommand(key, handler)` 接入业务回调；与集成测试的 GM 指令 API 构成手动/自动闭环 |

## 测试用例构造

1. **正常路径**：验证主流程能走通，覆盖核心功能链路
2. **边界条件**：满额、空值、重复操作、非法状态等极端场景
3. **回归验证**：改代码后重跑已有用例，确保未引入新问题

自动化测试擅长覆盖正常路径和回归验证——可重复、可批量执行。边界条件部分可自动化，但需要人工补充意料之外的场景。表现层面始终需要人工判断。

## 具体功能模块可参考

- [UI界面（EUI）](references/features/eggy-se-qa-eui/SKILL.md)
- [GM面板（辅助人工调试）](references/features/eggy-se-qa-gm-panel/SKILL.md)
