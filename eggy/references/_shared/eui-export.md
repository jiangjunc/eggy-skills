# EUI 离线导出（eui.exe）

`eui` 把地图工程里的 EUI 存档（FS `eui.mm` / SE `euidata.mm`）还原成 AI 可读的三件套：`UIData.json`、`UITree.md`、`README.md`。存档内部是 Zstandard 压缩 + MessagePack 序列化，本工具自带解压与解码，**只读**，不写回地图。

## 什么时候用

- **改造或扩展现有界面**：先导出，拿到节点名、类型、层级、id、坐标、颜色，再规划，不靠猜。
- **界面结构复杂**：`get_all_eui_node_ids()` 一次拉不全、递归查询慢，或编辑器没连接、不在手边时。
- **逐字段核对**：需要看锚点、显隐、事件、文本、图片资源等具体值，以及节点里未归类的 `other` 原始字段。
- **改后复核**：改完 UI 再导一次，和改前的 `UITree.md` 对比，确认没有误删、重名或层级跑偏。
- **交接与复盘**：把快照留在项目里，后续对话不必重开编辑器就能接着干。

**不适用**：读编辑器里尚未保存的改动，或在线增删改节点 → 用 `<线>-editor-cli` 的 EUI 子特性。

## 定位

随技能包分发，位于技能包根目录 `bin/eui.exe`（相对本文件：`../../bin/eui.exe`），仅 Windows 可用。

```powershell
$EUI = Join-Path '<技能包目录>' 'bin\eui.exe'
& $EUI version
```

找不到时向用户索取实际路径，不要把某台机器的绝对路径写进文档或脚本。

## 三条常用命令

| 目的 | 命令 |
| --- | --- |
| 看有哪些地图草稿 | `& $EUI list --no-color` |
| 导出某张地图 | `& $EUI export '<草稿名>' -o '<输出目录>' -q --no-color` |
| 查控件类型编码 | `& $EUI types` |

`export` 的地图参数可以是草稿全名 / 名称前缀 / 关键词 / 草稿工程目录 / base64 地图 id。同名草稿很常见（不同副本、不同引擎线都可能重名），**名字匹配到多个时不要猜**，改用 `list` 输出里的工程目录（`<base64id>__pc`）或 base64 id 精确指定。

## Agent 调用规范

1. **永远带地图参数**：`eui export` 不带参数会进全屏交互选择器，脚本 / Agent 环境会卡住。只想列清单用 `eui list` 或 `export -l`。
2. **显式给 `-o`**：`-o` 指定的是**最终目录本身**，不会自动套 `<草稿名>/` 子目录。不写 `-o` 时按 `EGGY_EUI_OUTPUT` > `eui config export-dir` > 草稿对应 Lua 工程目录 > 桌面 落盘，位置不可控。
3. **加 `EUI_NO_PATH=1`**：程序每次启动都会把自身目录写进 `HKCU\Environment\Path`（用户级 PATH，不需要管理员）。技能内调用建议关掉这个自注册，避免副作用；用户自己想要全局 `eui` 命令时再去掉。
4. **加 `--no-color`（或 `NO_COLOR=1`）和 `-q`**：`-q` 只打一行摘要（输出目录 + 节点数 + 三件套大小），便于判读；默认彩色表格对机器无意义。
5. **快照来自已保存的存档**：编辑器里未保存的改动不在快照里，需要"此刻实时值"时回 CLI 查。

推荐写法（PowerShell）：

```powershell
$env:EUI_NO_PATH = '1'
& $EUI export '我的地图' -o '<项目目录>\eui-export' -q --no-color
```

## 读产物：先树、后字段、最后字典

| 顺序 | 文件 | 怎么用 |
| --- | --- | --- |
| 1 | `UITree.md` | 文本树状图，每行 `「名称」 [类型 #id]` + 关键信息，缩进与连接线即父子层级。先看它把握整体结构、定位 id。 |
| 2 | `UIData.json` | `summary` 统计、`node_index`（id → 名称 / 类型 / 完整路径）、`scene.nodes` 完整节点树；每个节点按 `layout` / `visibility` / `events` / `behavior` / `text` / `image` / `panel` / `background` / `children` / `other` 分组。 |
| 3 | `README.md` | 导出包自带的阅读指南 + 全部字段字典。第一次读某张地图、或遇到看不懂的字段时读它。 |

要点：`children` 数组顺序 = 渲染顺序（越往后越上层）；坐标原点在画布左上角；颜色为 `{r,g,b,a?,hex}`；文本在 `text.text`；图片在 `image.image_path`。

`UITree.md` 里看到的 `#id`，到 `UIData.json` 的 `node_index` 或 `scene.nodes` 精确定位——这是跨文件索引的唯一纽带。

## 导出目录约定

- 默认放当前项目目录下的 `eui-export/`（如 `<项目目录>\eui-export`），作为可复用的 UI 事实快照留档。
- 只做一次性核对时放项目内临时目录，任务结束及时删掉；不要往 C 盘系统目录或桌面堆文件。
- 同一张地图重新导出到同一目录即可覆盖，避免多份快照混用。

## 坑

- **只读，不能写回**：2.0.0 已移除 `eui edit`，改字段后写回 `eui.mm` / `euidata.mm` 的能力不存在。要改 UI 走编辑器 API。
- **多副本取最新**：同一地图存在于 `editor_maps` / `help_build_gmps` / `joint_construction_gmps` / `se_maps` 时，按地图 UUID 去重并保留保存时间最新的一份。导出的结构和编辑器里看到的不一致，多半是这份存档本身没保存。
- **找不到草稿**：编辑器根目录按 `-r` > `eui config set editor-root` > 当前工作目录 > `~/.eggitor/cli/editor_config.json` 查找；换了电脑或编辑器装在别处时用 `-r` 显式指。
- **引擎线自动识别**：不用告诉它 FS 还是 SE，认的是 `eui.mm` 与 `euidata.mm`。
- **产物可能很大**：上千节点的地图 `UIData.json` 可达数 MB。先读 `UITree.md`，再按 id 取字段，不要整份塞进上下文。

## 与 editor-cli 的分工

| 想做的事 | 工具 |
| --- | --- |
| 离线看 UI 全貌、查历史结构、改前取基线、改后对比 | `eui export` |
| 在线增删改节点、读编辑器当前（含未保存）状态、截图验证 | `editor-cli`（EUI 子特性） |

## 来源

上游 [EUIExport](https://github.com/jiangjunc/EUIExport)（MIT，v2.0.0，C11 单文件，无运行时依赖）。需要重新编译时用上游 `build.bat`（MinGW-w64），产物替换 `bin/eui.exe` 即可；许可证随包见 `bin/eui-LICENSE.txt`。
