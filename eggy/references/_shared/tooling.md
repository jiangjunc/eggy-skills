# 公共工具与环境（两条引擎线共用）

本文件是 `editor-cli`、`eggy-shot` 与 `eui` 的唯一定位说明。子技能只引用本文件，不再各自复制定位脚本，避免多处路径写法不一致。

| 工具 | 在哪 | 干什么 |
| --- | --- | --- |
| `editor-cli` | 用户目录 `~/.eggitor/cli/` | 在线操控编辑器：状态、试玩、代码同步、EUI 编辑、截图 |
| `eggy-shot` | 技能包 `bin/` | 窗口层截图 / 模块截图 / 录屏，抓编辑器窗口 |
| `eui` | 技能包 `bin/` | 离线把地图 EUI 还原成 AI 可读快照，只读 |

## editor-cli 定位

CLI 由编辑器预检脚本下载到用户目录 `~/.eggitor/cli/`，与 `mcp_port.json`、`log.txt` 同目录。文件名按平台区分：Windows 为 `editor-cli.exe`，macOS 为 `editor-cli`。

**cmd（Windows）**

```cmd
set "CLI=%USERPROFILE%\.eggitor\cli\editor-cli.exe"
if not exist "%CLI%" (
    for /f "delims=" %%i in ('powershell -NoProfile -Command "[Environment]::GetFolderPath('UserProfile')"') do set "homeDir=%%i"
    if defined homeDir set "CLI=%homeDir%\.eggitor\cli\editor-cli.exe"
)
if not exist "%CLI%" echo 未找到 editor-cli.exe（预期：%CLI%）
```

**bash / zsh（macOS）**

```bash
CLI="${HOME:-$(eval echo ~)}/.eggitor/cli/editor-cli"
[ -f "$CLI" ] || echo "未找到 editor-cli（预期：$CLI）" >&2
```

**PowerShell（Windows，本次会话内有效）**

```powershell
$CLI = Join-Path $env:USERPROFILE '.eggitor\cli\editor-cli.exe'
```

定位失败时向用户确认安装位置并改用该路径；不要把某个机器的绝对路径写进技能文档。

## eggy-shot 定位

`eggy-shot`（v2.0.0）随本技能包分发，位于技能包根目录的 `bin/` 下（相对本文件：`../../bin/eggy-shot.exe`），仅 Windows 可用。它是系统窗口层截图 / 录屏工具：替代 `editor-cli screenshot editor` 抓编辑器窗口，也能按模块（`--region viewport|left|right|…`）或任意矩形截取、按实例批量截图、录 AVI/MP4/PNG 序列、输出 JPEG 帧流。最小化、被遮挡、被置顶、副屏/虚拟屏都能出图且不抢焦点。

```powershell
# 技能包目录 = 含本 SKILL.md 的 eggy 目录；按当前实际安装位置替换
$SHOT = Join-Path '<技能包目录>' 'bin\eggy-shot.exe'
& $SHOT --list
& $SHOT --self-test      # 换版本或换机器后先跑一次
```

完整用法见 [eggy-shot](../eggy-shot/SKILL.md)。

## eui（EUI 导出器）定位

`eui` 随本技能包分发，位于技能包根目录的 `bin/` 下（相对本文件：`../../bin/eui.exe`），仅 Windows 可用。它读取地图存档里的 EUI（FS `eui.mm` / SE `euidata.mm`），离线还原成 `UIData.json` / `UITree.md` / `README.md`，只读、不改地图；用于在读或改 UI 之前拿一份可读的结构基线。

```powershell
$EUI = Join-Path '<技能包目录>' 'bin\eui.exe'
$env:EUI_NO_PATH = '1'   # 本次会话关掉 PATH 自注册，避免副作用
& $EUI list --no-color
```

命令、产物阅读顺序、导出目录与常见坑见 [EUI 离线导出](eui-export.md)。

## 截屏通道选择

| 想看什么 | 通道 | 理由 |
|---|---|---|
| 试玩中的游戏画面（EUI、氛围、玩法） | `$CLI screenshot game` | 引擎帧缓冲直读，不依赖桌面合成，锁屏/最小化/被遮挡都能出图 |
| 编辑器窗口本身（编辑器 UI、编辑态场景） | `eggy-shot` | 窗口层抓取，最小化或被遮挡也能出图，不抢焦点 |
| 编辑器里某个面板（属性 / 资源 / 时间轴） | `eggy-shot --modules` 后 `--region <id>` | 只取那块区域，图小、判读准；布局特殊时写 `eggy-modules.ini` 或 `--rect` |
| 多个编辑器实例逐一截图 | `eggy-shot --multi <目录>` | 一条命令给每个实例各截一张，文件名带 instance-N，不串号 |
| 需要一段操作过程 | `eggy-shot --record <路径>` | 原生 MJPEG AVI；有 ffmpeg 时出 MP4，也可 `--format seq` 出 PNG 序列 |
| 逐帧喂给视觉模型 | `eggy-shot --stream` | 每帧首行 JSON + 裸 JPEG 写 stdout |
| 只要纯净画面、不要编辑器绘制物 | `$CLI screenshot offscreen` | 离屏渲染，无网格、无坐标轴；**待 CLI 落地**，当前会报 `ARGUMENT_ERROR` |

抓完先读 JSON 自述（`capture.unstable`、`capture.nonblack_ratio`、`grid_drawn` 等）再解读图像。详见 [截屏规范](../eggy-se-editor-cli/references/capture.md)。
