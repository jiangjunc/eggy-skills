---
name: eggy-se-editor-cli
description: 蛋仔状态同步（SE）编辑器操作技能。通过 CLI 程序执行命令操控编辑器。使用场景：试玩/停止试玩、检查编辑器状态、编辑 UI 界面、场景搭建、模拟测试等。
---

# 编辑器操作指南

## CLI 配置

CLI 由编辑器预检脚本统一下载到**用户目录** `~/.eggitor/cli/` 下，与 `mcp_port.json`、`log.txt` 等 CLI 相关文件同目录。**文件名按平台区分**（与 `EditorMcpPrerequisites.py` 下载口径一致）：

| 平台 | 文件名 | 完整路径 |
|------|--------|---------|
| Windows | `editor-cli.exe` | `%USERPROFILE%\.eggitor\cli\editor-cli.exe` |
| macOS   | `editor-cli`（无后缀，下载时已 `chmod +x`） | `~/.eggitor/cli/editor-cli` |

根据当前 shell 选对应一段定位：

**cmd（Windows）：**

```cmd
REM 定位 editor-cli.exe —— 用户目录 .eggitor\cli\ 下
REM 先用 cmd 的 %USERPROFILE% 直接拼接；取不到或文件不存在时用 PowerShell .NET API 兜底
set "CLI=%USERPROFILE%\.eggitor\cli\editor-cli.exe"
if not exist "%CLI%" (
    for /f "delims=" %%i in ('powershell -NoProfile -Command "[Environment]::GetFolderPath('UserProfile')"') do set "homeDir=%%i"
    if defined homeDir set "CLI=%homeDir%\.eggitor\cli\editor-cli.exe"
)
if not exist "%CLI%" (
    echo 未找到 editor-cli.exe（预期路径：%CLI%）。请确认 CLI 已下载到该位置，或在此提供绝对路径。
    REM set "CLI=<在此填写 editor-cli.exe 绝对路径>"
)
```

**bash / zsh（macOS）：**

```bash
# 定位 editor-cli —— 用户目录 ~/.eggitor/cli/ 下
home_dir="${HOME:-$(eval echo ~)}"
CLI="$home_dir/.eggitor/cli/editor-cli"
if [ ! -f "$CLI" ]; then
    echo "未找到 editor-cli（预期路径：$CLI）。请确认 CLI 已下载到该位置，或在此提供绝对路径。" >&2
    # CLI="<在此填写 editor-cli 绝对路径>"
fi
```

> 若上述方式仍找不到 editor-cli，请要求用户提供其绝对路径并赋值给 `$CLI`。

得到 `$CLI` 变量后，即可用于下方的 CLI 使用部分。命令示例统一用 `$CLI <command> ...` 形式。

## CLI 使用

`$CLI [--timeout 5] [--json] [--editor-instance <map name|map_id|pid|http port>] <command> [--option]...`

- `--timeout` 默认 5 秒
- `--editor-instance` 可按地图名 / map_id / pid / http port 选实例（多实例时用它指定目标；不再回落到已保存/最近实例）；`--server` 是隐藏兼容别名

### 查看 CLI 使用说明

使用 `--help` 参数
  - `$CLI --help` ：CLI 工具整体说明
  - `$CLI <command> --help` ：CLI 工具单独命令说明（用于查询 option ）

### 查询编辑器状态

`$CLI status`

- 编辑模式（编辑时）：允许进行地图内容相关的编辑
- 运行模式（运行时）：允许进行地图数据内容的部分读取，存在单独的游戏运行时环境，允许通过编辑器与游戏运行环境进行交互
- `status --json` 使用 `editor_mode`（如 `"se"` / `"fs"`）与 `is_se_mode` 判断模式；编辑器阶段读取 `editor_state`

### 切换编辑与试玩

| 操作 | 命令 |
|------|------|
| 开始试玩 | `$CLI play start` |
| 停止试玩 | `$CLI play stop` |
| 重启试玩 | `$CLI play restart` |

`play start` / `play restart` 的成功只确认启动请求已提交；必须轮询 `$CLI status --json` 到 `in_game_runtime=true` 后才可注入运行时代码。`play stop` 成功后必须轮询到 `edit_mode=true`、`in_game_runtime=false`、`editor_state=idle`，再执行下一次编辑或启动。`play_session` 可能保留最近一次试玩会话 ID，不能用它是否为空判断当前是否在试玩。

### Lua 代码同步（code 命令组）

**仅 Codex 环境适用**（默认环境为 codemaker，插件自动同步，无需本节命令；不能确认是 Codex 就不用本节）。Codex 环境下本地磁盘编辑的 Lua **不会自动进入编辑器**：试玩前必须 push 才生效（push 即持久）。

| 场景 | 命令 | 说明 |
|---|---|---|
| 绑定/生成 Lua 工程 | `$CLI code init` | 需**目标实例**已打开地图；多窗口时用 `--editor-instance` 指定 |
| 对比本地与地图侧 | `$CLI --json code diff` | 只读；按 changelist 判脏 |
| 本地 → 编辑器（生效） | `$CLI code push --dry-run --show-diff --json` → `$CLI code push --json` | 需地图打开；先审阅计划；完成后检查 `deletions_skipped` |
| 地图侧 → 本地 | `$CLI code pull --dry-run --show-diff --json` → `$CLI code pull --json` | 先审阅计划；覆盖本地需 `--yes`；完成后检查 `overwrites_skipped` |
| 本地校验 | `$CLI code validate` | Lua 结构/编码/工程布局 |

机制与判脏细节见 [Lua 代码同步](references/code-sync.md)；何时必须 diff/push 的硬约定见规则文件 `eggy-se.mdc` 的《Lua 代码同步》一节。

### 其他常用命令速查

| 场景 | 命令 | 说明 |
|---|---|---|
| 编辑器界面截图 | `$CLI screenshot editor [-o <path>] [--stdout] [--no-clobber]` | 截整个编辑器界面（含菜单/面板/游戏预览窗），默认保存到 `<doc_dir>/editor_cli_screenshots/editor-<ts>.png` |
| 游戏画面截图 | `$CLI screenshot game [-o <path>] [--stdout] [--no-clobber]` | 只截游戏画面本身，EUI 视觉检查、试玩验证、跑测用这个；默认保存到 `<doc_dir>/editor_cli_screenshots/game-<ts>.png` |
| 查看当前地图 | `$CLI map current` | 输出当前打开地图信息 |
| 打开地图 | `$CLI map open <name>` | 按地图 name 打开，支持 draft / published |
| 列出地图 | `$CLI map list` | 列出可访问地图 |
| 列出编辑器实例 | `$CLI editor-instances list` | 查看可连接实例 |
| 切换编辑器实例 | `$CLI editor-instances use <id>` | 切换默认连接实例 |
| 搜索知识文档 | `$CLI docs search "<query>" [--docset <game-api\|editor-api\|asset\|manual\|fs-manual\|fs-component>] [--world-mode se\|fs] [--limit N]` | 正式命令；状态同步编辑器默认 `manual`，帧同步编辑器默认 `fs-manual`（默认库由 workspace 自动判型：eggy.json / map ledger / header.map / 在线编辑器；可用 `--world-mode` 显式指定） |
| 列出编辑时 API | `$CLI api list-editor [--category <category>]` | 从在线编辑器读取编辑时 API meta 清单 |
| 搜索编辑时 API | `$CLI api search-editor <keyword> [--limit N]` | 按类名、说明或函数名搜索编辑时 API meta |
| 查看编辑时 API | `$CLI api get-editor <name> [--category <category>] [--function <name>]` | 获取准确签名、参数、返回值和示例 |
| 启动编辑器并打开地图 | `$CLI start --map <map_key\|map_dir>` | 不同地图默认允许并行启动；`--allow-multiple` 为兼容 no-op |
| 强杀编辑器实例 | `$CLI stop <http port\|pid>` | 已注册实例使用 HTTP port；仅 MCP 尚未注册的启动进程使用原始 PID |

### AI 资源版本管理（res 命令组）

`res` 命令组管理 AI 资源版本（codex/codemaker 规则、editor-cli、eggy-api），**不依赖编辑器连接**，离线可用。版本来源优先级：override（`~/.eggitor/cli/ai_res_override.json`）> 远端版本清单。

| 场景 | 命令 |
|---|---|
| 查看所有资源版本与状态 | `$CLI env-res list [--json]` |
| 检查单个资源完整性 | `$CLI env-res check <name> [--json]` |
| 首次安装 / 修复坏环境 | `$CLI env-res install <name\|all> [--json]`（已装跳过；产物缺失自动重装修复） |
| 更新已装资源 | `$CLI env-res update [name\|all] [--json]`（只升不降；editor-cli 由编辑器负责，不在此列） |

- 资源名：`codemaker_se` / `codemaker_fs` / `codex_se` / `codex_fs` / `eggy_api`（editor-cli 除外，由编辑器负责）。
- `codex_se` 的 rules/skills（`~/.eggitor/codex/se`）缺失或校验失败时，`env-res install codex_se` 重装修复（含 skills 链接与 hooks 注入）。
- `env-res list` 的 `source` 字段标识版本来源（override / remote / hardcoded）。
- 详细语法与输出以 `$CLI env-res <子命令> --help` 为准（唯一事实源）。

## 核心原则

1. **明确需求**：明确需要在编辑器的什么状态下做什么
2. **优先确认编辑器状态**：`$CLI status`，确认CLI连接以及编辑器状态是否符合需求。若 status 失败（任何形式：连接超时 / 连接被拒 / 空输出 / 异常退出 / 退出码非 0 等），**必须**只按 [连接失败与超时](references/state-awareness.md#连接失败与超时) 中的 Tips 直接输出给开发者，**禁止**自行推测原因（典型禁项：端口占用、地图未加载、防火墙等）
3. **试玩前判脏（仅 Codex 环境）**：Codex 环境下每次试玩/跑测前 `$CLI --json code diff`——干净直接试玩；脏且为 AI 本会话所改则先 `code push --dry-run --show-diff --json`，审阅后执行 `code push --json`，并确认 `deletions_skipped` 为空或属于明确保留且不影响本轮的文件，再试玩（完整约定见规则文件 `eggy-se.mdc` 的《Lua 代码同步》一节）；codemaker（默认环境）跳过本步，不能确认是 Codex 同样跳过
4. **完成需求**：根据需求搜集实现，规划方案并实施
    - CLI 命令查询：`$CLI --help`
    - 编辑时 API 精确 meta：编辑器在线时使用 `$CLI api search-editor <keyword>` / `api get-editor <name>`；概念和使用说明由 codemaker 使用 `retrieve_knowledge`，Codex 使用 `$CLI docs search "<问题>" --docset editor-api`
    - 运行时 API 查询：codemaker 用 `retrieve_knowledge`，Codex 用 `$CLI docs search "<原始问题>" --docset game-api --limit 3`；以当前官方 Game API 的类型、签名和 realm 为准。
5. **验收结果**：编辑器查询可用带 `return` 的 `$CLI exec --json`，但必须读取 `execution_mode`；只有同步求值才可直接使用返回值。若发生回退或提交到运行时，则打印唯一标记并用 `$CLI log grep <marker>` / `$CLI log trace` 验证实际行为
6. **循环修复**：修复错误或者不满足需求的地方，然后重复此流程直到需求完成

## 通过 CLI 运行 Lua 代码

- **编辑模式**
  - 执行代码与编辑器交互（读写）：`$CLI exec --platform editor "<lua>"`
- **试玩模式**
  - 执行代码查询编辑器信息（读）：`$CLI exec --platform editor "<lua>"`
  - 在试玩的游戏运行时环境内执行代码
  - 客户端：`$CLI exec --platform client "<lua>"`
  - 服务端：`$CLI exec --platform server "<lua>"`

`exec` 语法为 `exec [<code>] [-p, --platform <platform>]`，也可用 `--file <utf8-lua-file>`；`--platform` 默认 `editor`。状态同步编辑器使用 `editor` / `server` / `client`，帧同步编辑器使用 `editor` / `lockstep` / `local`。`editor` 会**尝试同步求值**，带 `return` 时可能返回结果，但能力不足时会自动回退为 execute-only；`client` / `server` / `lockstep` / `local` 是异步提交，成功只确认已提交，不代表后续运行成功。自动化统一使用 `--json` 检查 `execution_mode`，并在回退时读取 `fallback_from` / `fallback_reason`。

### 引号使用规则

**exec 层用双引号，Lua 内用单引号**

`$CLI exec --platform editor "local worldService = editor:GetService('World'); print(worldService:FindFirstChild('出生点'))"`

## 常用

### Lua 代码输入日志

统一使用 `print()`, 支持打印各种类型的数据，不需要使用 `tostring()`：`$CLI exec "print(<lua>)"`

### 日志读取

通过 `log` 子命令族离线读取日志文件；这些命令**不受** `--editor-instance` / `--timeout` 影响：

| 子命令 | 用法 | 说明 |
|---|---|---|
| `log tail` | `$CLI log tail [--lines N] [--level error\|warn\|info\|debug] [--platform client\|server\|editor] [--json]` | 读取最后 N 行日志 |
| `log grep` | `$CLI log grep <regex> [--context N] [--case-sensitive] [--max-matches N] [--play-session <id>] [--json]` | 按正则搜索日志 |
| `log trace` | `$CLI log trace [--play-session <id>] [--text]` | 语义化提取错误，默认 JSON，`--text` 输出人类可读格式 |
| `log latest` | `$CLI log latest [--play-session <id>] [--level error\|warn\|info\|debug] [--platform client\|server\|editor] [--json]` | 读取最近一次会话日志 |
| `log slice` | `$CLI log slice --start-pattern <regex> --end-pattern <regex> [--play-session <id>] [--level error\|warn\|info\|debug] [--platform client\|server\|editor] [--json]` | 提取两个边界正则之间的连续日志区间 |

> `level` 只使用公开契约列出的 `error` / `warn` / `info` / `debug`。
> 日志文件解析顺序：`--log-path` → `status` 的 `log_file` → `logs/editor_*.log` → `log.txt`。

**平台前缀**：每条日志带 `[level/platform]` 标识来源平台，与 VSCode 控制台一致：

| 前缀 | 含义 |
|---|---|
| `[info/editor]` `[warn/editor]` `[error/editor]` | 编辑器（编辑模式）日志 |
| `[info/client]` `[error/client]` ... | 客户端（试玩 runtime）日志 |
| `[info/server]` `[error/server]` ... | 服务端（试玩 runtime）日志 |
| `[info/visual]` `[error/visual]` ... | 表现层日志 |

> 日志前缀的 platform 与 `exec --platform`（在编辑器中取 `editor` / `client` / `server`）一一对应。排查报错时看前缀可快速定位日志来自哪一侧。

`$CLI play start` 启动后会返回 `session`，跑测时优先用 `log grep <regex> --play-session <id>` 或 `log latest --play-session <id>` 过滤本轮日志。

**实时跟随**：需要持续观察时用 `log tail` 轮询，或结合 `log grep <regex> --play-session <id>` 聚焦当前试玩会话。

**排查报错示例**：

```bash
# 只看 error 级别
$CLI log tail --level error
# 按正则过滤
$CLI log grep "出生点"
# 按试玩会话过滤当前一轮
$CLI log grep "Error" --play-session 7af30b7
# 提取本轮语义化错误
$CLI log trace --play-session 7af30b7 --text
```

> 缺少 platform 字段的日志按 `[time] LEVEL  message` 输出（无前缀），属正常兼容行为。


## 注意事项

1. 批量创建时需分批：每批 ≤ 10 个，批次间延迟 200ms

## 参考文档

### 通用

- [编辑器详细状态检测](references/state-awareness.md)
- [Lua 代码同步（code 命令组）](references/code-sync.md)
- [单位属性 JSON 编辑](references/editing/unit-attr-json.md)
