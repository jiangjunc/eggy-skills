# 参与贡献

感谢你愿意一起完善「蛋仔开发 skills」。这是一个**文档型技能包**：最重要的代码就是 Markdown。改对一处 API 说明，可能比加一个新功能更能救别人的一下午。

## 可以贡献什么

- 修正 API / EUI 属性 / CLI 参数的错误或过期描述；
- 补充新的子技能或子特性（例如新的玩法模式、新的编辑器能力）；
- 改进工作流：让 Agent 少走弯路、少猜事实；
- 修错别字、坏链接、失效的命令示例；
- 报告工具问题（`eggy-shot` / `eui` 请提到各自上游仓库，见下）。

## 目录约定

```text
eggy/
├── SKILL.md                         # 总入口：路由、通用约定
├── references/
│   ├── _shared/                     # 跨子技能复用的文档
│   ├── <sub-skill>/SKILL.md         # 子技能入口
│   └── <sub-skill>/references/features/<feature>/SKILL.md   # 子特性
└── bin/                             # 随包工具，不放源码
```

新增子技能时：

1. 在 `eggy/references/<新目录>/` 下建 `SKILL.md`，YAML frontmatter 至少要有 `name` 与 `description`，描述里写清**何时使用**；
2. 在 `eggy/SKILL.md` 的「子技能目录」表里加一行，注明引擎线与加载时机；
3. 如果它跨引擎线，放到「引擎线无关」；如果只属于 FS 或 SE，放进对应表并加前缀 `eggy-` / `eggy-se-`；
4. 在「职责边界」表里写清"只负责 / 不负责"，避免和已有技能重叠；
5. 新增子特性时，由父技能的 `SKILL.md` 路由，不要单独暴露给用户。

## 三条硬规则

1. **不写死本机路径。** 文档里只用相对路径、`~/.eggitor/`、环境变量或"向用户索取"，不出现 `C:\Users\xxx`、`F:\...` 这类目录。
2. **不凭记忆写 API。** 涉及 EggyAPI / EUI 属性 / CLI 参数时，必须能指回包内的事实源（FS 线 `api-cheatsheet.md`，SE 线 `api/eui-fact-check.md`）；指不回去就先补事实源，再写用法。
3. **不跨引擎线给建议。** FS 与 SE 的写法不能互相套用；示例必须标明属于哪条线。

另外两条软规则：中文文档用简体中文，命令、路径、代码标识保持原样；示例优先给"能直接复制执行"的最小片段，不写伪代码。

## 本地验证

改完之后至少跑一遍：

```powershell
# 1) 工具自检（Windows）
& .\eggy\bin\eggy-shot.exe --self-test
& .\eggy\bin\eui.exe list --no-color

# 2) 打包，确认 zip 结构只有一个顶层 eggy/
pwsh .\scripts\build-release.ps1 -Version v0.0.0-test

# 3) 抽查相对链接（任选，仓库根执行）
Get-ChildItem eggy -Recurse -Filter *.md | ForEach-Object {
  $dir = $_.DirectoryName
  Select-String -Path $_.FullName -Pattern '\]\(([^)#]+)' -AllMatches | ForEach-Object {
    $_.Matches | ForEach-Object {
      $rel = $_.Groups[1].Value
      if ($rel -notmatch '^(http|mailto:|#)') {
        $p = Join-Path $dir $rel
        if (-not (Test-Path $p)) { "BROKEN: $($_.Path) -> $rel" }
      }
    }
  }
}
```

如果改动涉及两条引擎线，请分别用 FS 与 SE 各跑一次相关子技能的流程，不要只测一条。

## 提交与 PR

- 提交信息用 `type: summary`，例如 `docs: 修正 SE EUI 按钮染色说明`、`feat: 新增 XX 子技能`、`fix: 修复 eui 导出目录描述`；
- 一个 PR 只做一件事，文档改动与工具二进制升级分开提；
- PR 描述里写：改了什么、为什么改、依据是什么（官方文档 / 实测截图 / 日志）、验证方式；
- 不要提交 `dist/`、`*.zip`、临时截图、个人工程文件。

## 工具问题去哪提

- `eggy-shot.exe` 的截图 / 录屏问题 → [jiangjunc/eggy-shot/issues](https://github.com/jiangjunc/eggy-shot/issues)
- `eui.exe` 的导出问题 → [jiangjunc/EUIExport/issues](https://github.com/jiangjunc/EUIExport/issues)
- 技能文档、路由、示例问题 → 本仓库

## 发版（维护者）

```bash
git tag v1.0.1 && git push origin v1.0.1
```

推 `v*` 标签后，GitHub Actions 会调用 `scripts/build-release.ps1` 打出 `dist/eggy-skills-v1.0.1.zip` 与 `.sha256`，并创建 Release。发版前请同步更新 `CHANGELOG.md`。
