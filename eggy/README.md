# eggy-skills

蛋仔派对编辑器（EggyParty Editor）全链路开发技能包，供 AI Agent（豆包 / Claude Code / Codex 等支持 `SKILL.md` 的技能目录）直接加载使用。

覆盖两条引擎线：**FS 帧同步** 与 **SE 状态同步**，从玩法设计一直到跑测、报错排查、性能优化、UGC 插件开发。

## 这个包里有什么

| 分类 | 内容 |
| --- | --- |
| 根路由 | `SKILL.md`：先判引擎线 → 再按职责加载子技能；含 8 条通用约定（官方规则、工具定位、EUI 快照、代码同步闸门、截屏通道、资源预览、API 台账） |
| FS 子技能 | `eggy-design` `eggy-dev-plan` `eggy-editor-cli` `eggy-lua-coding` `eggy-dev-debug` `eggy-log-triage` `eggy-playtest` `eggy-qa` `eggy-shot` |
| SE 子技能 | `eggy-se-lua-coding` `eggy-se-ui-dev` `eggy-se-scene-building` `eggy-se-asset-management` `eggy-se-editor-cli` `eggy-se-lua-test-automation` `eggy-se-perf` `eggy-se-plugin-dev` |
| 公共资料 | `references/_shared/`：官方全局规则（`rules/eggy-fs.mdc`、`rules/eggy-se.mdc`）、API 变更台账（`official-api-changelog.md`）、工具定位、EUI 导出、资源目录 |
| 官方资产索引 | `official-assets/`：世界单位 / 特效 / 模型 / 图片 / 时装的编号 → 预览图与 CSV，选资源前先看图 |
| 便携工具 | `bin/`：`eggy-shot.exe`（窗口 / 模块截图、录屏）、`eui.exe`（EUI 导出与查字段），均为 MIT 许可 |

## 安装

克隆到 Agent 的技能目录即可，目录名保持 `eggy`：

```bash
git clone https://github.com/jiangjunc/eggy-skills.git eggy
```

常见落位：

- 豆包办公 / 工作模式：`<用户目录>/.doubao/agent_mode/workspace/.user_skills/eggy`
- Claude Code / 其它支持 SKILL.md 的框架：对应 `skills/eggy`
- 想同时给多个项目用：放任意路径，再把该路径加入框架的技能搜索目录

装好后 Agent 看到 `eggy` 技能即会先读 `SKILL.md`，由它决定加载哪条线的子技能。

## 更新

```bash
cd <技能目录>/eggy && git pull
```

`references/` 下是官方随编辑器分发的 skills 的**原样镜像**，升级时整目录覆盖，因此**不要手改** `references/<子技能>/` 里的官方文件；本地补充写在根 `SKILL.md` 或 `references/_shared/`。

## 数据来源与许可

- `references/` 与 `official-assets/` 整理自蛋仔派对编辑器随附的官方 skills 与官方资源索引（本机快照 2026-11-28，最近同步 2026-12-11）。官方文档与素材版权归网易所有，本仓库仅做本地聚合与索引，便于离线检索；以官方在线文档为准：<https://ugc.163.com/manual/>。
- `bin/eggy-shot.exe`、`bin/eui.exe` 为 MIT 许可，许可证原文见同目录 `*-LICENSE.txt`。
- 根 `SKILL.md`、`references/_shared/` 下的增补内容（规则整理、API 台账、工具定位等）为本仓库维护部分。

## 维护约定

1. 官方文件只在同步时整体覆盖，不做逐字修补。
2. 新增 API / 踩坑记录进 `references/_shared/official-api-changelog.md`，不散落到子技能。
3. 改完在真实工程里跑一遍对应线的试玩 / 跑测再提交。
