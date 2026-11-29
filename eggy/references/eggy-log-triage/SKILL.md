---
name: eggy-log-triage
description: |
  调试报错排查技能。通过 CLI log 子命令 / log.txt 读取编辑器日志，分析错误并给出修复建议。

  使用场景：用户说"有报错/排查错误/调试失败"时。
---

# 报错排查指南

## 交互规范

1. **第一句固定回复**：`开始排查。`
2. **读取日志**：优先用 CLI `log` 子命令拉日志（结构化、可过滤，优于翻 log.txt）：
   - `$CLI log tail --level error` — 只看最近 error
   - `$CLI log grep <regex>` — 按正则过滤；默认大小写不敏感，可加 `--case-sensitive`
   - `$CLI log latest --json` — 输出原始 JSON（含 time/level/platform/message）
   - 日志带 `[level/platform]` 前缀标识来源（editor/lockstep/local），可判断报错来自哪一侧
   - CLI 连不上或要看 CLI 之外的输出时，退回读项目根目录 `log.txt`（从尾部开始）
3. **分析输出**：
   - 错误摘要（1~3 条关键 LUA_TRACE）
   - 可能原因
   - 解决方案（推荐 + 备选）
   - 验证步骤

## 输出格式

```
## 错误摘要
1. [关键错误]

## 可能原因
[分析]

## 解决方案
**推荐**：最小修复步骤
**备选**：其他方案

## 验证步骤
[如何确认修复]
```

## 日志不足时

提出 1~2 个关键补充信息请求：
- 相关 lua 文件片段
- 触发步骤
