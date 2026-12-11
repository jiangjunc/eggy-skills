# Lua 代码同步（code 命令组）

> **适用环境：仅 Codex（无 VSCode 插件）**。默认环境为 codemaker——插件自动同步 Lua，编辑即生效，本文流程全部不适用；仅确认当前为 Codex CLI 环境时才使用本文。
> 硬约定（何时必须 diff/push、方向谁拍板）见规则文件 `eggy-se.mdc` 的《Lua 代码同步》一节，本文是机制细节参考。

## 生效模型

```
本地磁盘 workspace          编辑器内存 ②            地图包 ①
  (LuaSource_<map>/)        source_code_data        luasourcecode section
       │                         │                      ▲
       ├── AI 编辑文件            │                      │
       └──── code push ─────────▶│ 即时生效 + 写回 ① ────┘（即持久）
       ◀─── code pull ───────────│

试玩/跑测前必须 push：试玩运行的是 ② → 本地改了不 push = 跑旧码
```

- push 写入编辑器内存并同步写回地图包（即持久，无需手动保存）。
- pull 直接写本地工作区文件；`differs` 只有加 `--yes` 才覆盖，否则会进入 `overwrites_skipped`，命令仍可能 exit 0。
- 工作区绑定 = `eggy.json`（含 `projectID`）；所有 code 命令从 `--workspace`（默认 cwd）向上发现。

## 命令速查

| 命令 | 作用 | 关键选项 |
|------|------|---------|
| `$CLI code init` | 为目标实例当前打开的图生成/绑定 Lua 工程（脚手架 + `eggy.json` + API stub）；需该实例有图打开 | `--workspace <dir>`（默认 cwd）、`--editor-instance <pid\|http-port\|地图名\|map_id>`（多窗口时指定目标） |
| `$CLI code diff` | 只读对比 workspace ⇄ 地图侧，输出 changelist | `--show-diff`（附 unified diff） |
| `$CLI code push` | 试玩前把本地改动推到编辑器生效并持久化；需地图打开 | `--dry-run`、`--show-diff`、`--delete`、`--yes` |
| `$CLI code pull` | 地图侧 → 本地 | `--dry-run`、`--show-diff`、`--yes` |
| `$CLI code validate` | 纯本地校验：Lua 结构、UTF-8、状态同步编辑器与帧同步编辑器的工程布局 | `--strict`（加查虚拟路径合法性） |

## changelist 语义与判脏口径

`$CLI --json code diff` 输出 `data.changelist`，两路对比、方向即语义（无 base、无冲突态）：

| 分类 | 含义 | push 行为 | pull 行为 |
|------|------|----------|----------|
| `only-local` | 本地有、地图侧无 | 创建到地图侧 | 不动（永不删除本地） |
| `differs` | 两侧都有但内容不同 | 本地覆盖地图侧 | 地图侧覆盖本地（需 `--yes`） |
| `only-on-map` | 地图侧有、本地无 | 删除候选（需 `--delete` + `--yes`） | 创建到本地 |
| `unchanged` | 一致 | — | — |

**判脏**：`only-local` + `differs` > 0 → 本地改动未生效（脏）。`only-on-map` 与"本地改动生效"无关，不单独触发 push。

**双向混合态**（`only-local`/`differs` 与 `only-on-map` 同时非空）：push/pull 都是全量计划执行，选一边会覆盖另一边。必须展示三类清单交用户，通常逐向处理：先 `code pull` 拿地图侧新文件，再 `code push` 本地改动。

**状态同步编辑器特有（帧同步编辑器没有）**：`server/_trigger/` 下的地图侧文件被硬排除出 push 删除计划（`--delete` 也不删），属正常保护行为。

## 会话首开对齐（决策表）

会话内首个 Lua 相关任务且编辑器在线时执行 `$CLI --json code diff`：

| changelist | 动作 |
|-----------|------|
| 全空 | 直接干活，不打扰用户 |
| `only-local`/`differs` 非空（本地领先） | 报告清单 → 用户选：push / 暂不处理 |
| `only-on-map` 非空为主（地图侧领先） | 报告清单 → 用户选：pull（覆盖本地需 `--yes`，先展示被覆盖文件）/ 暂不处理 |
| 双向混合 | 展示三类清单 → 用户决定，建议逐向（先 pull 后 push） |

编辑器不在线时跳过首开检查，待在线后首个同步操作前补检。

## 试玩前闸门

每次试玩/跑测前 `$CLI --json code diff`：

- 干净 → 直接试玩，**不执行冗余 push**
- 脏且为 AI 本会话所改 → 先 `$CLI code push --dry-run --show-diff --json` 审阅，再执行 `$CLI code push --json`；确认 `deletions_skipped` 为空，或逐项确认属于明确保留且不影响本轮的文件后试玩
- 脏且非 AI 所改 → 报告差异，请用户决定方向
- 用户首开选过「暂不处理」→ 提示"试玩将运行旧代码"，确认后再 push

## 写入前预演与结果验收

push/pull 写入前必须用 `--dry-run --show-diff --json` 查看计划，dry-run 零写入：

```bash
$CLI code push --dry-run --show-diff --json
$CLI code pull --dry-run --show-diff --json
```

审阅计划后再执行实际同步，并验收 skipped 数组：

```bash
$CLI code push --json
# data.deletions_skipped 非空：地图侧独有文件尚未删除，不能声称计划完整应用

$CLI code pull --json
# data.overwrites_skipped 非空：本地差异文件尚未覆盖，不能声称计划完整应用
```

- push 删除 `only-on-map` 文件需同时提供 `--delete --yes`；未提供时删除候选进入 `deletions_skipped`，exit 仍可为 0。
- pull 覆盖 `differs` 文件需 `--yes`；未提供时差异文件进入 `overwrites_skipped`，exit 仍可为 0。
- exit 0 只表示命令到达其完成边界，不等价于每个可选动作都已执行。

## 退出码

| exit | 代码 | 含义与处理 |
|------|------|-----------|
| 0 | — | 到达命令完成边界；diff 的脏信息看 changelist，push/pull 仍必须检查 skipped 数组 |
| 2 | `INVALID_ARGUMENT` | 参数/门控问题（如 push 删除未加 `--yes`、init 目标目录非空） |
| 3 | `CODE_NOT_INITIALIZED` | 工作区无 `eggy.json` → 先 `code init`（需目标实例已打开地图）；或生成的 `eggy.json` 不属于目标图（生成期间切图） |
| 4 | `EDITOR_NOT_FOUND` / `EDITOR_MULTI_INSTANCE_UNSUPPORTED` | 无存活实例 / 目标标识匹配不到；多个实例都开着图且未指定 `--editor-instance`（停在选图界面或连不上的实例不计为目标，不阻断 init） |
| 6 | `MAP_OPEN_IN_EDITOR` | 目标实例停在选图界面/未打开地图（init），或 push 时地图未打开 → 提示用户在该实例打开图后重试，**禁止绕过** |
| 7 | `CODE_SYNC_FAILED` | 写入/读取失败（如地图侧内容非法 UTF-8，需编辑器内修复） |
| 9 | `CODE_SYNC_CHANGED` | push 写前快照复核不一致（TOCTOU，编辑器侧刚被改动）→ 重新 diff 评估后再 push |

## 持久化（必须传达给用户）

push 成功后改动已生效并持久化到地图包，无需手动保存；试玩前必须 push。
