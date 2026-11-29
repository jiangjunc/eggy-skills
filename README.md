<h1 align="center">蛋仔开发 skills · eggy-skills</h1>

<p align="center"><b>蛋仔派对编辑器 · 覆盖 FS 帧同步 / SE 状态同步双引擎线的 AI Agent 全链路开发技能包</b></p>

<p align="center">
  <img src="cover.webp" alt="蛋仔开发skills · eggy-skills 封面" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/version-v1.0.0-FFB6C1?logo=git&logoColor=white" alt="v1.0.0">
  <img src="https://img.shields.io/badge/Agent%20Skills-14%20sub--skills-8A2BE2" alt="14 个子技能">
  <a href="https://github.com/jiangjunc/eggy-skills/releases"><img src="https://img.shields.io/badge/release-zip-2ea44f?logo=github&logoColor=white" alt="Release"></a>
  <a href="LICENSE"><img src="https://img.shields.io/badge/license-MIT-2ea44f" alt="MIT License"></a>
  <a href="https://github.com/jiangjunc/eggy-shot"><img src="https://img.shields.io/badge/tool-eggy--shot%202.0.0-FF8C00" alt="eggy-shot 2.0.0"></a>
  <a href="https://github.com/jiangjunc/EUIExport"><img src="https://img.shields.io/badge/tool-eui%202.0.0-1E90FF" alt="eui 2.0.0"></a>
  <img src="https://img.shields.io/badge/platform-Windows-0078D6?logo=windows&logoColor=white" alt="Windows">
</p>

> 这不是一个程序，而是一套**写给 AI Agent 的蛋仔派对开发知识库**：把玩法设计、开发计划、编辑器操作、Lua 编码、EUI 界面、试玩跑测、报错排查、性能优化、UGC 插件和窗口截图，整理成一条可执行的开发链路。把它放进 Agent 的 `skills` 目录，Agent 就知道该先问引擎线、该查哪份 API 事实源、该用哪个工具截图。

<details>
<summary><b>目录</b>（点击展开 / 收起）</summary>

- [特性](#特性)
- [快速开始](#快速开始)
- [14 个子技能](#14-个子技能)
- [随包工具](#随包工具)
- [一次典型协作](#一次典型协作)
- [设计原则](#设计原则)
- [项目结构](#项目结构)
- [构建发行包](#构建发行包)
- [常见问题](#常见问题)
- [参与贡献](#参与贡献)
- [许可、致谢与免责声明](#许可致谢与免责声明)

</details>

## 特性

**1. 从一句创意走到跑测通过**

- 10 个阶段的子技能串成一条线：设计 → 计划 → 查界面 → 写代码 → 操作编辑器 → 测试 → 跑测 → 排错 → 性能 → 插件；
- 每个阶段都有明确的"只负责 / 不负责"，避免 Agent 用下游技能替代上游职责；
- 产出物落盘：设计文档、TODO / Plan、测试用例、截图与导出快照，而不是只在对话里说。

**2. 先分引擎线，再动手**

- 蛋仔派对编辑器有 **FS 帧同步** 与 **SE 状态同步** 两条互不兼容的引擎线，API 风格、单位创建方式、EUI 写法全都不同；
- 技能包把"确认引擎线"写成第一步：能从项目特征判断就判断，判断不了就直接问用户，**绝不猜**；
- 跨线套 API 是这个领域最常见的致命错误，这一层闸门就是用来挡它的。

**3. 14 个子技能 + 12 个子特性，按需加载**

- 引擎线无关 3 个：游戏设计、开发计划、截图录屏；
- FS 线 6 个、SE 线 5 个，父技能内部再挂 12 个更细的子特性（EUI、单位、通信、发布、GM 面板等）；
- Agent 只读当前任务需要的一到两个 `SKILL.md`，不会一次性把整包塞进上下文。

**4. 三个随包工具，解压即用**

- `bin/eggy-shot.exe`（2.0.0）：窗口层截图 / 模块截图 / 多开批量 / 录屏 / JPEG 帧流，最小化、被遮挡、被置顶、副屏都能出图且不抢焦点；
- `bin/eui.exe`（2.0.0）：把地图里的 EUI 离线还原成 `UIData.json` + `UITree.md` + `README.md`，只读、不改地图；
- `official-assets/`：官方世界单位 / 特效 / 模型 / 图片 / 时装的 CSV 清单与预览图，选资源前先看图。

**5. EUI 改动前后都有基线**

- 读或改已有界面前，先导出一份只读快照；改完再导一次，对比节点树而不是凭记忆；
- `UITree.md` 看层级、`UIData.json` 查字段、导出目录里的 `README.md` 查字段字典；
- 在线增删改节点仍归 `<线>-editor-cli` 的 EUI 子特性，离线导出只负责"看清"。

**6. 不凭记忆写代码**

- 每个子技能都指向自己的 API 事实源：FS 线是 `api-cheatsheet.md`，SE 线是 `api/eui-fact-check.md`；
- 写 EUI 代码、尤其是"按钮染色 / SetColor / Color ="之前，必须先查事实源；
- 文档里不写死某台机器的绝对路径，只用相对位置、`~/.eggitor/` 或环境变量。

## 快速开始

### 方式一：下载发行版（推荐）

1. 到 [Releases](https://github.com/jiangjunc/eggy-skills/releases) 下载最新的 `eggy-skills-vX.Y.Z.zip`；
2. 解压，得到一个 `eggy/` 文件夹（里面是 `SKILL.md` + `references/` + `bin/` + `official-assets/`）；
3. 把整个 `eggy/` 放进你所使用 Agent 的 skills 目录，例如：
   - Claude Code：`~/.claude/skills/eggy/`
   - 豆包 / Doubao Work：`<用户目录>/DoubaoWork/skills/eggy/`
   - 其他 Agent：以它要求的 skills 目录为准
4. 确认目录形如 `skills/eggy/SKILL.md`，然后新开一轮对话，让 Agent 重新扫描技能。

### 方式二：从源码复制

```bash
git clone https://github.com/jiangjunc/eggy-skills.git
cp -r eggy-skills/eggy ~/.claude/skills/eggy     # 路径按你的 Agent 调整
```

### 验证安装

在对话里说一句：

```text
用 eggy 技能，帮我看看这个地图的 EUI 结构
```

Agent 应当先确认引擎线，再加载 `eggy/SKILL.md` 与对应子技能。也可以直接跑工具自检：

```powershell
& .\eggy\bin\eggy-shot.exe --self-test
& .\eggy\bin\eui.exe list --no-color
```

`eggy-shot --self-test` 会打印后端、DPI 与窗口枚举的检查结果；`eui list` 会列出可导出的地图。两条都正常，说明包是完整的。

### 卸载

删掉 skills 目录下的 `eggy/` 文件夹即可，不写注册表、不留后台进程。

## 14 个子技能

Agent 会按任务阶段只加载其中一到两个。

### 引擎线无关（3 个）

| 子技能 | 何时加载 | 内容 |
| --- | --- | --- |
| [`eggy-design`](eggy/references/eggy-design/SKILL.md) | 只有一个模糊创意，需要梳理核心机制、规则、胜负条件 | 游戏设计顾问，把想法收敛成可落地的系统设计文档 |
| [`eggy-dev-plan`](eggy/references/eggy-dev-plan/SKILL.md) | 要为整个游戏 / 某个系统 / 单个功能排计划 | 按范围评估复杂度，生成粒度合适的 Markdown TODO / Plan，并跟踪进度 |
| [`eggy-shot`](eggy/references/eggy-shot/SKILL.md) | 要截编辑器窗口 / 单个面板 / 多开批量 / 录一段操作 | 窗口与模块截图、录屏、帧流；输出 PNG + JSON 元信息 |

### FS 帧同步线（6 个）

| 子技能 | 何时加载 | 内容 |
| --- | --- | --- |
| [`eggy-lua-coding`](eggy/references/eggy-lua-coding/SKILL.md) | 写运行时 Lua、开发自定义玩法 | Lua 开发指南：流程、API 探索、核心代码模式、编码规则 |
| [`eggy-editor-cli`](eggy/references/eggy-editor-cli/SKILL.md) | 试玩 / 停止 / 查状态 / 搭场景 / 改 EUI | 通过 `editor-cli` 子命令与 `exec` 操控编辑器 |
| [`eggy-qa`](eggy/references/eggy-qa/SKILL.md) | 功能新增或修改后的回归验证 | 测试策略、用例、断言与回归 |
| [`eggy-playtest`](eggy/references/eggy-playtest/SKILL.md) | 改完代码要验证能不能跑 | 「试玩 → 等待 → 停止 → 读日志 → 修复」闭环，上限 5 轮 |
| [`eggy-dev-debug`](eggy/references/eggy-dev-debug/SKILL.md) | 编辑过程中遇到 bug | 编辑期问题的定位与修复验证 |
| [`eggy-log-triage`](eggy/references/eggy-log-triage/SKILL.md) | 用户说"有报错 / 调试失败" | 读 `log.txt` 与 CLI 日志，归因并给修复建议 |

### SE 状态同步线（5 个）

| 子技能 | 何时加载 | 内容 |
| --- | --- | --- |
| [`eggy-se-lua-coding`](eggy/references/eggy-se-lua-coding/SKILL.md) | 写状态同步 Lua | Lua 开发指南；子特性含 EUI、单位、客户端服务端通信 |
| [`eggy-se-editor-cli`](eggy/references/eggy-se-editor-cli/SKILL.md) | 试玩 / 查状态 / 改 EUI / 搭场景 / 单资产发布 | SE 线 CLI 与 EditorAPI 用法的权威来源 |
| [`eggy-se-qa`](eggy/references/eggy-se-qa/SKILL.md) | SE 功能的回归与验证 | 单元测试、集成测试、GM 面板、EUI 测试 |
| [`eggy-se-perf`](eggy/references/eggy-se-perf/SKILL.md) | 地图卡顿、渲染或物理开销高 | 编辑时标记 + 运行时自动优化的两段式方案 |
| [`eggy-se-plugin-dev`](eggy/references/eggy-se-plugin-dev/SKILL.md) | 做 UGC H5 插件界面 | 基于 PyQt5 WebChannel 的前后端通信与编辑器 API 调用 |

## 随包工具

| 工具 | 版本 | 作用 | 上游项目 |
| --- | --- | --- | --- |
| `bin/eggy-shot.exe` | 2.0.0 | 窗口 / 模块 / 多开截图，AVI·MP4·PNG 序列录屏，JPEG 帧流 | [jiangjunc/eggy-shot](https://github.com/jiangjunc/eggy-shot) |
| `bin/eui.exe` | 2.0.0 | 离线导出 `UIData.json` / `UITree.md` / `README.md` | [jiangjunc/EUIExport](https://github.com/jiangjunc/EUIExport) |
| `official-assets/` | — | 官方资源 CSV 与预览图，选型前先看图 | — |

两个 exe 均为 Windows 10/11 可用，随包分发、无需安装。macOS 上仍可使用全部文档型子技能，但截图与 EUI 导出需要 Windows 环境。

工具定位（含 `editor-cli` 在 `~/.eggitor/cli/` 的查找方式）统一写在 [`eggy/references/_shared/tooling.md`](eggy/references/_shared/tooling.md)，子技能只引用这一处，不各自复述路径。

## 一次典型协作

```text
你：  用 eggy 给这张地图加一个「收集金币解锁传送门」的玩法。
Agent：先确认引擎线 → 加载 eggy-design 收敛规则 → eggy-dev-plan 排 TODO
      → eggy-lua-coding 写逻辑（查 api-cheatsheet.md）
      → eggy-editor-cli 搭场景 / 试玩
      → eggy-playtest 跑测读日志，出错转 eggy-log-triage
      → eggy-shot 截关键画面做视觉确认
```

换到界面需求时，链路会变成：

```text
eui.exe export 取 UI 快照 → <线>-lua-coding 的 EUI 子特性改代码
→ <线>-editor-cli 的 EUI 子特性在线调整 → eggy-shot 截图核对
```

## 设计原则

- **引擎线优先**：所有子技能都建立在"已确认 FS 还是 SE"之上，跨线建议一律不采纳。
- **事实源优先**：API、EUI 属性、CLI 参数都以包内文档为准，不靠模型记忆。
- **先看再改**：EUI 先导出、资源先看预览图、截图先读 JSON 自述再解读画面。
- **职责单一**：设计不写代码、计划不拍板方案、QA 不替代跑测、截图工具不下结论。
- **路径可移植**：文档不写死机器目录，换一台电脑不需要改技能。
- **产物落盘**：设计、计划、测试用例、截图都落到项目目录，便于回溯。

## 项目结构

```text
eggy-skills/
├── eggy/                          # 发行内容：整个文件夹导入 Agent 的 skills 目录
│   ├── SKILL.md                   # 总入口：路由、通用约定、引擎线分流
│   ├── bin/
│   │   ├── eggy-shot.exe          # 截图 / 录屏（2.0.0）
│   │   ├── eggy-shot-LICENSE.txt
│   │   ├── eggy-modules.ini.example
│   │   ├── eui.exe                # EUI 离线导出（2.0.0）
│   │   └── eui-LICENSE.txt
│   ├── references/                # 14 个子技能 + _shared 公共文档
│   │   ├── _shared/               # tooling / eui-export / asset-catalog
│   │   ├── eggy-design/
│   │   ├── eggy-dev-plan/
│   │   ├── eggy-shot/
│   │   ├── eggy-lua-coding/       # 含 features/eggy-eui-lua-dev
│   │   ├── eggy-editor-cli/       # 含 features/eggy-editor-cli-eui
│   │   ├── eggy-qa/               # 含 features/eggy-qa-eui
│   │   ├── eggy-playtest/
│   │   ├── eggy-dev-debug/
│   │   ├── eggy-log-triage/
│   │   ├── eggy-se-lua-coding/    # 含 EUI / 单位 / 通信子特性
│   │   ├── eggy-se-editor-cli/    # 含 EUI / 发布子特性 + capture.md
│   │   ├── eggy-se-qa/            # 含单元 / 集成 / GM / EUI 子特性
│   │   ├── eggy-se-perf/
│   │   └── eggy-se-plugin-dev/
│   └── official-assets/           # 官方资源 CSV + 预览图
├── scripts/
│   ├── build-release.ps1          # 打 zip + SHA256（Windows）
│   └── build-release.sh           # 同上（macOS / Linux）
├── .github/workflows/release.yml  # 推 v* tag 自动发 Release
├── cover.webp
├── README.md
├── CHANGELOG.md
├── CONTRIBUTING.md
└── LICENSE
```

## 构建发行包

```powershell
pwsh scripts/build-release.ps1 -Version v1.0.0
# 产物：dist/eggy-skills-v1.0.0.zip 与 .sha256
```

```bash
bash scripts/build-release.sh v1.0.0
```

zip 内只有一个顶层 `eggy/` 目录，解压即可拖进 skills 目录。推送 `v*` 标签会触发 GitHub Actions 自动打包并创建 Release：

```bash
git tag v1.0.0 && git push origin v1.0.0
```

## 常见问题

| 症状 | 处理 |
| --- | --- |
| Agent 没识别到技能 | 确认路径是 `skills/eggy/SKILL.md`，且 `SKILL.md` 的 YAML frontmatter 完整；新开一轮对话让它重新扫描 |
| 工具运行报"不是有效的 Win32 应用" | 包被解压工具损坏，重新下载 zip；或检查杀软是否隔离了 exe |
| `eggy-shot --list` 找不到窗口 | 编辑器以管理员运行时要同权限运行；再用 `--list --all` |
| `eui.exe` 报找不到地图 | 确认地图已保存且编辑器打开过该工程；`eui list` 看可导出列表 |
| macOS 上截图 / 导出不可用 | 两个 exe 仅 Windows；文档型子技能可正常使用 |
| 子技能之间结论冲突 | 以当前任务阶段为准：改代码看 coding、操作编辑器看 editor-cli、验证看 qa / playtest |

## 参与贡献

欢迎补充新的子技能、修正 API 事实源、改进文档。请先读 [CONTRIBUTING.md](CONTRIBUTING.md)，重点只有三条：不写死本机路径、不凭记忆写 API、改动后在 FS / SE 两条线上都跑一遍自检。

## 许可、致谢与免责声明

本项目采用 [MIT License](LICENSE)。

- [`eggy-shot`](https://github.com/jiangjunc/eggy-shot)：窗口截图 / 录屏工具，MIT；
- [`EUIExport`](https://github.com/jiangjunc/EUIExport)：EUI 离线导出工具，MIT；
- `eggy-shot` 内含 `stb_image_write`（公共领域 / MIT 双许可），许可见 `eggy/bin/eggy-shot-LICENSE.txt`；
- 官方资源清单与预览图的版权归蛋仔派对 / 网易及相关权利方，这里仅作开发参考。

> **免责声明**：`eggy-skills` 是社区维护的第三方技能包，与蛋仔派对、网易及相关方无任何隶属、赞助或背书关系。技能包内的接口说明来自开发实践与公开资料，官方编辑器升级后可能需要适配；截图、导出与自动化操作仅用于开发、测试和个人学习，请遵守蛋仔派对的服务条款与相关法律法规。

---

<p align="center">由蛋仔 UGC 社区爱好者维护 · 你的 Star 是最好的支持</p>
