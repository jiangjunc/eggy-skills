---
name: eggy-editor-cli
description: |
  蛋仔派对编辑器操作技能。通过 editor-cli.exe 子命令与 exec 能力操控编辑器。
  使用场景：试玩/停止试玩、检查编辑器状态、编辑 UI 界面、场景搭建。
---

# 编辑器操作指南

## CLI 配置

editor-cli 由编辑器预检脚本统一下载到用户目录 `~/.eggitor/cli/` 下（Windows 文件名 `editor-cli.exe`、macOS 文件名 `editor-cli`）。根据当前 shell 选对应一段定位：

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

```cmd
$CLI [--timeout TIMEOUT] [--json] [--editor-instance <selector>] <command> [--option]...
```

- `--timeout`：超时时间，默认 5 秒
- `--json`：输出 JSON
- `--editor-instance`：按地图名 / map_id / pid / http port 选择编辑器实例（多实例时用它指定目标；不再回落到已保存/最近实例）
- `-h, --help`：查看帮助
- `log` 子命令族离线读文件，不受 `--timeout` / `--editor-instance` 影响

### 查看使用说明
使用 `--help` 参数
  - `$CLI --help` ：CLI 工具整体说明
  - `$CLI <command> --help` ：CLI 工具单独命令说明（用于查询 option ）

## 编辑器状态

- 编辑模式（编辑时）：允许进行地图内容相关的编辑
- 运行模式（运行时）：允许进行地图数据内容的部分读取，存在单独的游戏运行时环境，允许通过编辑器与游戏运行环境进行交互

`$CLI status` 常看这些字段：

| 字段 | 含义 |
|---|---|
| `Running` | CLI 与编辑器是否连通 |
| `Edit Mode` | 是否处于编辑模式 |
| `In Game Runtime` | 是否处于试玩模式 |
| `editor_mode` | 编辑器类型，实际返回 `fs` / `se` |
| `editor_state` | 当前编辑器阶段；场景写操作要求为 `idle` |
| `play_session` | 最近一次或当前试玩会话 ID；停止试玩后可能继续保留 |
| `Map Name` / `Map ID` | 当前地图名称 / 地图 ID |
| `author_id` | 当前地图作者 ID |

## 核心原则

1. **CLI 连接检查**：检查编辑器连接状态（ `$CLI status` ）。若 status 失败（任何形式：连接超时 / 连接被拒 / 空输出 / 异常退出 / 退出码非 0 等），**必须**只按 [连接失败与超时](references/state-awareness.md#连接失败与超时) 中的 Tips 直接输出给开发者，**禁止**自行推测原因（典型禁项：端口占用、地图未加载、防火墙等）
2. **需求确认**：确定用户需求
3. **功能路由**：根据需求选择对应的参考文档；需要补充 API 或编辑器说明时，优先使用 `$CLI docs search`：
   - **场景编辑**（组件查询/移动/旋转/缩放/创建/空间计算等）→ [场景编辑](references/editing/scene-editing.md)
   - **单位属性编辑**（属性读写 / 自定义 KV / 运动器 MotorList / 增删副本）→ [单位属性](references/editing/unit-attr-json.md) · [运动器 MotorList](references/editing/motor-overwrite.md)
   - **UI 界面（EUI）** → [EUI 技能](references/features/eggy-editor-cli-eui/SKILL.md)
   - **试玩控制** → [玩家控制](references/playtesting/player-control.md)
   - **编辑器状态** → [状态检测](references/state-awareness.md)
   - 上述文档未覆盖时：编辑器操作查 `fs-manual` / `fs-component`；API 细节查当前工作区提供的 `EggyEditorAPI.lua` / `EggyAPI.lua` 类型文件
4. **编辑器状态确认**：检查编辑器是否处于正确的模式（编辑模式/试玩模式）
5. **试玩状态确认**：`$CLI status` 确认 `In Game Runtime: True` 后，即可使用 `exec --platform lockstep` 直接执行运行时代码、操控玩家，并通过 `log` 子命令读取运行日志
6. **试玩前判脏（仅 Codex 环境）**：Codex 环境下每次试玩/跑测前 `$CLI --json code diff`——干净直接试玩；脏且为 AI 本会话所改则 `code push` 后试玩（完整约定见规则文件 `eggy-fs.mdc` 的《Lua 代码同步》一节）；codemaker（默认环境）跳过本步，不能确认是 Codex 同样跳过
7. **获取返回值用 return**：只有 `exec --platform editor` 会返回结果；FS 的 `lockstep` / `local` 都是 execute-only。需要查看多值或调试时，用 `print()` / `EditorAPI.log()` 写日志，再用 `$CLI log ...` 读取（CLI 连不上时才退回读 log.txt）

## 通过 CLI 运行 Lua 代码

- **编辑模式**（`--platform editor`）
  - 执行代码与编辑器交互（读写）：`$CLI exec --platform editor "<lua>"`
  - getter 可直接返回结果：`$CLI exec --platform editor "return <lua>"`
- **试玩模式**（`--platform lockstep`）
  - 执行代码与游戏试玩环境交互：`$CLI exec --platform lockstep "<lua>"`
  - `lockstep` 为 execute-only，不返回值；如需观察结果请 `print(...)` 后用 `log` 子命令读取
- **本地运行环境**（`--platform local`）
  - 仅执行代码：`$CLI exec --platform local "<lua>"`
  - `local` 同样是 execute-only，不返回值

### 引号使用规则

**核心原则：不要用 `powershell -Command "..."` 再包一层！** 这会导致 Lua 字符串内部的引号需要转义，极易出错。

**Windows（cmd.exe）——直接 cd 到 CLI 目录后执行：**

```cmd
cd /d %USERPROFILE%\.eggitor\cli
editor-cli.exe exec --platform editor "local udata = EditorAPI.get_scene_unit_data(uid); return udata.position"
```

或使用 `run_terminal_cmd` 分两步（workdir 持久化）：

```cmd
cd /d %USERPROFILE%\.eggitor\cli
```
```cmd
editor-cli.exe exec --platform editor "local udata = EditorAPI.get_scene_unit_data(uid); return udata.position"
```

如果 `cd` 方式不生效，用完整路径单行：

```cmd
"%USERPROFILE%\.eggitor\cli\editor-cli.exe" exec --platform editor "local udata = EditorAPI.get_scene_unit_data(uid); return udata.position"
```

**macOS（bash / zsh）：**

```bash
cd ~/.eggitor/cli
./editor-cli exec --platform editor "local udata = EditorAPI.get_scene_unit_data(uid); return udata.position"
```

**关键规则：**
- 外层 `exec "..."` 用双引号
- Lua 内部字符串用单引号，无需转义
- **禁止**使用 `powershell -Command "..."` 嵌套，避免 `\"` 转义地狱

## 常用

### 切换编辑与试玩

| 操作 | 命令 |
|------|------|
| 开始试玩 | `$CLI play start` |
| 停止试玩 | `$CLI play stop` |
| 重启试玩 | `$CLI play restart` |

### Lua 代码同步（code 命令组）

**仅 Codex 环境适用**（默认环境为 codemaker，插件自动同步，无需本节命令；不能确认是 Codex 就不用本节）。Codex 环境下本地磁盘编辑的 Lua **不会自动进入编辑器**：试玩前必须 push 才生效（push 即持久）。

| 场景 | 命令 | 说明 |
|---|---|---|
| 绑定/生成 Lua 工程 | `$CLI code init` | 需**目标实例**已打开地图；多窗口时用 `--editor-instance` 指定 |
| 对比本地与地图侧 | `$CLI --json code diff` | 只读；按 changelist 判脏 |
| 本地 → 编辑器（试玩前 push） | `$CLI code push` | 需地图打开；写内存生效并持久化 |
| 地图侧 → 本地 | `$CLI code pull` | 覆盖本地需 `--yes` |
| 本地校验 | `$CLI code validate` | Lua 结构/编码/工程布局 |

机制与判脏细节见 [Lua 代码同步](references/code-sync.md)；何时必须 diff/push 的硬约定见规则文件 `eggy-fs.mdc` 的《Lua 代码同步》一节。

### 常用子命令速查

| 场景 | 命令 | 说明 |
|---|---|---|
| 游戏画面截图（**默认**） | `$CLI screenshot game` | 只截游戏画面本身，含天空/雾/滤镜；氛围、色调、EUI、玩法验证都用它（需先 `play start`） |
| 编辑器窗口截图 | `$CLI screenshot editor` | 含编辑器 UI、范围大；仅在没有试玩、需连编辑器界面一起看时用 |
| 画面截图 | `$CLI screenshot editor` / `screenshot game` | 抓编辑器视口 / 试玩画面（判氛围与色调用 game）。原离屏 `scene shot` 已退役 |
| 查看当前地图 | `$CLI map current` | 输出当前打开地图信息 |
| 打开地图 | `$CLI map open <name>` | 按地图 name 打开，支持 draft / published |
| 列出地图 | `$CLI map list` | 列出可访问地图 |
| 列出编辑器实例 | `$CLI editor-instances list` | 查看可连接实例 |
| 切换编辑器实例 | `$CLI editor-instances use <id>` | 切换默认连接实例 |
| 搜索知识文档 | `$CLI docs search "<query>" [--docset <fs-manual\|fs-component>] [--world-mode se\|fs] [--limit N]` | FS 工程默认 `fs-manual`（自动判型：workspace eggy.json / map ledger / header.map / 在线编辑器，离线可用）；显式指定用 `--world-mode fs`；组件信息用 `fs-component` |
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
- FS 环境 `codex_fs` 的 rules/skills（`~/.eggitor/codex/fs`）缺失或校验失败时，`env-res install codex_fs` 重装修复（含 skills 链接与 hooks 注入）。
- `env-res list` 的 `source` 字段标识版本来源（override / remote / hardcoded）。
- 详细语法与输出以 `$CLI env-res <子命令> --help` 为准（唯一事实源）。

### Lua 代码输入日志

统一使用 `print()`, 支持打印各种类型的数据，不需要使用 `tostring()`：
  - 编辑时：`$CLI exec --platform editor "print(<lua>)"`
  - 试玩时：`$CLI exec --platform lockstep "print(<lua>)"`

### 日志读取

通过 `log` 子命令族直接读取日志文件（离线可用、可过滤，优于直接翻 `log.txt`）：

| 子命令 | 用法 | 说明 |
|---|---|---|
| tail | `$CLI log tail [--lines N] [--level error\|warn\|info\|debug] [--platform client\|server\|editor] [--json]` | 读取最近 N 行日志 |
| grep | `$CLI log grep <regex> [--context N] [--case-sensitive] [--max-matches N] [--play-session <id>] [--json]` | 按正则检索日志 |
| trace | `$CLI log trace [--play-session <id>] [--text]` | 语义化提取错误 |
| latest | `$CLI log latest [--play-session <id>] [--level error\|warn\|info\|debug] [--platform client\|server\|editor] [--json]` | 读取最近会话日志 |
| slice | `$CLI log slice --start-pattern <regex> --end-pattern <regex> [--play-session <id>] [--level error\|warn\|info\|debug] [--platform client\|server\|editor] [--json]` | 提取两个边界正则之间的连续日志区间 |

| 选项 | 说明 |
|---|---|
| `--lines <N>` | `log tail` 返回最近 N 行 |
| `--level <level>` | 级别过滤：`error` / `warn` / `info` / `debug` |
| `--platform <platform>` | 公开过滤值为 `client` / `server` / `editor`；FS 试玩日志优先按 `--play-session` 过滤，不传平台参数 |
| `--context <N>` | `log grep` 输出匹配前后 N 行上下文 |
| `--case-sensitive` | `log grep` 改为大小写敏感 |
| `--max-matches <N>` | `log grep` 限制命中数量 |
| `--play-session <id>` | `log grep` / `log trace` / `log latest` / `log slice` 按试玩会话过滤 |
| `--text` | `log trace` 输出纯文本而非结构化结果 |
| `--json` | 输出 JSON |

**平台前缀**：每条日志带 `[level/platform]` 标识来源平台，与 VSCode 控制台一致：

| 前缀 | 含义 |
|---|---|
| `[info/editor]` `[warn/editor]` `[error/editor]` | 编辑器（编辑模式）日志 |
| `[info/lockstep]` `[error/lockstep]` ... | 帧同步试玩 runtime 日志 |
| `[info/local]` `[error/local]` ... | 本地运行环境日志 |

**查看新日志**：用 `log latest --play-session <id>` 或 `log tail --lines <N>` 重复读取。

**排查报错示例**：

```cmd
$CLI log tail --level error                              # 只看最近 error
$CLI log grep "出生点" --context 2                       # 按正则检索并带上下文
$CLI log latest --play-session abc123 --level error      # 只看某一轮试玩会话中的最近错误
$CLI log trace --play-session abc123 --text              # 提取该试玩会话的错误摘要
```

> 没有 platform 字段的记录按 `[time] LEVEL message` 输出（无平台前缀），仍可按级别、正则或试玩会话过滤。

---

**备选：直接读日志文件**（CLI 连不上、或要看 CLI 之外的编辑器输出时用）。先读取 `status --json` 返回的 `log_file`；字段不可用时再检查当前工作目录根目录的 `log.txt`：

```bash
# 增量读取（推荐，bash / zsh / macOS）
offset=$(wc -c < log.txt)
# ... 执行 exec --platform lockstep ...
tail -c +$((offset + 1)) log.txt
```

```cmd
REM 增量读取（cmd / Windows，按行近似）
for /f %%A in ('type log.txt ^| find /c /v ""') do set before=%%A
REM ... 执行 exec --platform lockstep ...
more +%before% log.txt
```

## 注意事项

1. 批量创建时需分批：每批 ≤ 10 个，批次间延迟 200ms

## 参考文档

### 通用

- [编辑器详细状态检测](references/state-awareness.md)
- [Lua 代码同步（code 命令组）](references/code-sync.md)

### 编辑模式

- `$CLI docs search "<问题>" --docset fs-manual --json`
- `$CLI docs search "<组件>" --docset fs-component --json`
- 当前工作区提供的 `EggyEditorAPI.lua` 类型文件
- [编辑模式场景编辑](references/editing/scene-editing.md)
 - [单位属性编辑（属性 / 自定义 KV / 生命周期 / motor-*）](references/editing/unit-attr-json.md) · [运动器 MotorList](references/editing/motor-overwrite.md)

### 试玩模式

- 当前工作区提供的 `EggyAPI.lua` 类型文件
- [试玩模式玩家控制](references/playtesting/player-control.md)

### 具体功能分流

- [UI 界面（ EUI ）](references/features/eggy-editor-cli-eui/SKILL.md)
- [剧情动画（资源定位与落库）](references/features/eggy-editor-cli-montage/SKILL.md)
