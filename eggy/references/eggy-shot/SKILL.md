---
name: eggy-shot
description: 蛋仔派对编辑器窗口 / 模块截图与录屏工具（eggy-shot 2.0.0）。跑测与视觉验证需要编辑器画面时使用：窗口最小化、被遮挡、被置顶、在副屏或虚拟屏上也能截图，且不抢焦点；可按模块（游戏视窗 / 左右面板 / 属性面板 / 时间轴等）或任意矩形截取；多开环境按 PID / 序号精确锁定并可批量截图；支持 AVI / MP4 录屏与 JPEG 帧流；输出「PNG 字节流 + JSON 元信息」，依据 capture.unstable / nonblack_ratio / detail_ratio 判定画面是否渲染就绪。关键词：截图、截屏、screenshot、模块截图、局部截图、录屏、多开截图、eggy-shot、窗口截图、画面验证、视觉检查。
---

# eggy-shot（编辑器窗口 / 模块截图与录屏）

`eggy-shot` 是系统窗口层截图与录屏工具（当前 v2.0.0，单文件、零运行时依赖、仅 Windows）。它优先捕获 `client.exe` Qt 主窗口中的 `Win32Window` 中央渲染子窗口，也能只截某个面板或任意矩形；替代 `editor-cli screenshot editor`，用于抓编辑器窗口。两条通道的分工见 [公共工具与环境](../_shared/tooling.md#截屏通道选择)。

## 定位二进制

随技能包分发，在技能包根目录 `bin/eggy-shot.exe`（相对本文件 `../../bin/eggy-shot.exe`），仅 Windows。定位方式见 [公共工具与环境](../_shared/tooling.md#eggy-shot-定位)。

先跑一次自检确认环境可用：

```powershell
& $SHOT --self-test     # 5 项编码 / 判定自检，全 PASSED 才算可用
& $SHOT --version       # eggy-shot 2.0.0
```

## 快速参考

```text
eggy-shot [选项]
  -p, --process <name>   进程名（不含 .exe），默认 client
      --pid <pid>        精确进程 PID（多开最可靠）
  -t, --title <substr>   窗口标题子串（大小写不敏感）
      --index <n>        按 --list 的序号选择窗口（从 0 开始）
      --active           只取前台实例
      --list             列出实例与窗口（--all 列出同进程全部顶层窗口）
      --modules          打印模块拆解（id / x,y,w,h / 来源）
      --region <id>      截某个模块：viewport|center|left|right|top|bottom|
                         left_top|left_bottom|right_top|right_bottom|full|client
                         别名 game|scene|3d|canvas = viewport；也接受 ini 自定义 id 或 x,y,w,h
      --rect x,y,w,h     自由矩形
      --anchor <name>    矩形参照系 client（默认）| viewport | frame | screen
  -o, --output <path>    输出 .png / .jpg / .bmp（按扩展名决定格式）
      --stdout           图片字节写 stdout（配合 --json 时 JSON 走 stderr）
      --json             机器可读 JSON
      --multi <dir>      每个实例各截一张到目录（instance-N-pid-* 命名）
      --quiet            不打印提示
      --record <path>    录屏（.avi 原生 MJPEG；.mp4 走 ffmpeg，缺失回落 .avi）
      --format <avi|mp4|seq>  覆盖录屏格式，seq = PNG 序列
      --fps <n>          帧率，默认 10
      --duration <sec>   时长，默认 5
      --frames <n>       总帧数（优先于 --duration）
      --quality <1-100>  JPEG 质量，默认 85
      --stream           JPEG 帧流写 stdout（每帧首行 JSON + 裸 JPEG）
      --minimized <skip|auto|restore>  默认 skip：只读缓存帧，不呼出窗口
      --wait-ms <ms>     画面就绪预算，默认 900（至少 400）
      --timeout <ms>     单后端看门狗，默认 2500
      --park             允许窗口临时停到屏幕外再截（会短暂移窗）
      --fast             可见无遮挡时优先屏幕 BitBlt
      --no-thumb / --no-print / --no-verify   关闭对应后端 / 就绪校验
  -i, --interactive      交互菜单
  -h, -v, -V, --version  帮助 / 版本
```

退出码：`0` 成功 · `1` 参数错误 · `2` 未找到窗口 · `3` 截图失败 · `4` 写出失败 · `5` 看门狗超时。失败时 JSON 带结构化 `error.code` 与可读消息。

## 行为要点

- **无感（默认）**：不恢复窗口、不改位置、不抢焦点、不进 Alt-Tab。最小化时只读 DWM 保留的最后一帧（整窗取回后裁掉标题栏，画面与正常状态对齐）；要最新帧必须显式 `--minimized auto/restore`，用 `SW_SHOWNOACTIVATE` 还原，不夺前台焦点。
- **后端降级链**：`PrintWindow(视窗子窗口)` → `PrintWindow(主窗)+客户区裁剪` → DWM 缩略图 → 屏幕 BitBlt →（显式 `--park`）离屏停靠，任一级成功即交付。
- **看门狗**：每个后端跑在独立线程上，`--timeout` 超时即丢该后端换下一个；编辑器假死不会把工具拖死，最多放弃 3 个线程后报 `CAPTURE_TIMEOUT`（退出码 5）。
- **就绪判定**：非黑比例 + 非白比例 + 局部对比度（隔像素梯度均值）+ 颜色分集度四重判据；预算内始终不合格时保留最佳帧并标 `capture.unstable`，同时给出各指标数值。
- **DPI**：统一 per-monitor-v2，副屏、负坐标、混合缩放、已拔掉的虚拟座标区都不会错位。
- **多开**：实例身份用 `pid + 进程创建时间`，pid 复用也不会认错；不指定时按「有视窗 > 可见 > 未最小化 > 未 DWM 隐身 > 面积大 > pid 小」拿"最像正在用的"那个。

## 模块拆解

`--modules` 先看当前窗口被拆成哪些区域（客户区坐标，跟随窗口缩放）：

| id | 含义 |
| --- | --- |
| `full` / `client` | 整个窗口 / 客户区 |
| `viewport` / `center` | 中央游戏视窗（`Win32Window` 渲染子窗口） |
| `left` / `right` | 视窗左右两侧的纵向面板 |
| `top` / `bottom` | 视窗上下两条横带 |
| `left_top` / `left_bottom` / `right_top` / `right_bottom` | 四角区域 |
| `game` / `scene` / `3d` / `canvas` | `viewport` 的别名 |

- 没有 `Win32Window` 的普通窗口，`viewport` 与四周面板按客户区比例估算，`--modules` 会标"估算视窗"，仍可按模块截。
- 真实布局与推断不符时，把 `bin/eggy-modules.ini.example` 复制成 `eggy-modules.ini` 放到 exe 旁（或当前工作目录），用比例写自定义面板：

```ini
[inspector]
label=属性面板
anchor=client
rect=0.79,0.08,0.21,0.84    ; 四个值都 ≤1 表示比例，跟随窗口缩放
```

- `--modules` 的 `source` 字段标明该模块来自 `builtin` 还是 `config`；`--region` 名字不存在会明确报错，不会悄悄退回整窗。

## 多开实例

```powershell
& $SHOT --list                 # 文本表：inst / pid / hwnd / state / size / viewport / dpi / monitor
& $SHOT --list --json          # 机器可读，含每实例 start_time
& $SHOT --index 2 -o a.png     # 按列表序号选窗口
& $SHOT --active -o fg.png     # 抓当前正在操作的那个
& $SHOT --multi shots          # 全部实例各一张，文件名按实例分组
```

- `--pid` 锁定进程，`--index` 按 `--list` 序号选窗口，`--active` 取前台；**不要只靠窗口标题猜**。
- 同一进程有多个顶层窗口（主窗、`EGGITOR`、提示、`PopupTip`）时，工具按"有视窗 > 可见 > 未最小化"自动挑主窗；JSON 里 `matched > 1` 且 `ambiguous=true` 表示这次匹配有歧义，要精确固定就用 `--index` 或 `-t`。
- `--multi` 适合一次给所有开着的编辑器各截一张，文件名按实例分组（`instance-N-pid-*`），不会串号。

## 录屏与帧流

```powershell
& $SHOT --region viewport --record run.avi --fps 15 --duration 10
& $SHOT --region viewport --record run.mp4 --fps 15 --duration 8   # 无 ffmpeg 时回落同名 .avi
& $SHOT --region left --format seq --record frames                 # frames/frame-000001.png
& $SHOT --stream --frames 60 > frames.bin 2> meta.json             # 每帧一行 JSON + 裸 JPEG
```

- 原生 MJPEG AVI 带 `idx1` 索引，播放器/剪辑软件直接可用；单文件 2 GB 上限保护。
- MP4 走 `ffmpeg` `rawvideo → libx264` 管道（`-preset veryfast -tune zerolatency`，crf 随 `--quality` 反推）；缺 ffmpeg 自动回落 `.avi`，`note` 说明原因，`video.path` / `format` 给真实落盘文件。
- 长时间录制每 15 帧刷新窗口几何，窗口被拖动缩放不累积偏移；某帧失败复用上一帧（`duplicated` 计数），时长不会塌。

## 推荐工作流

```powershell
# 1. 确认实例（多开时拿 pid / index）
& $SHOT --list --json

# 2. 看模块（决定截哪块）
& $SHOT --modules

# 3. 截游戏视窗（最小化也 OK，默认不改变窗口状态）
& $SHOT --pid 1234 --region viewport -o shot.png

# 4. Agent 模式：字节流 + 元信息分离
& $SHOT --stdout --json --pid 1234 --region viewport > shot.png 2> meta.json

# 5. 只截某个面板 / 任意矩形（相对客户区）
& $SHOT --pid 1234 --region inspector -o panel.png
& $SHOT --pid 1234 --rect 100,80,640,480 -o crop.png
```

建议闭环：`success=true` 且 `capture.unstable=false` 且 `capture.nonblack_ratio > 0.1` 才算拿到可用画面；否则提高 `--wait-ms` 或 sleep 1 秒后重试，最多 3 次。

## JSON 关键字段

- `capture.method`：实际生效的采集路径（`printwindow-client` / `printwindow-frame` / `dwm-thumbnail` / `screen-blt` / `park-printwindow`），排查先看它。
- `capture.unstable`：预算内始终像纯色/未就绪，**不得据此下视觉结论**，应重试。
- `capture.nonblack_ratio` / `nonwhite_ratio` / `detail_ratio` / `distinct_colors`：就绪信号。
- `capture.attempts` / `failures` / `elapsed_ms`：稳定性诊断。
- `window.instance` / `window.cloaked`：实例序号 / 是否在别的虚拟桌面；`window.viewport_rect` 是 `--region viewport` 的来源。
- `output.path` / `output.format`：真实落盘路径与格式；`matched` / `ambiguous`：本次匹配是否有歧义。
- 录屏看 `video.path` / `video.format` / `video.frames` / `video.seconds` / `video.dropped` / `video.duplicated` / `video.note`。

先读 `success`、`capture.unstable`、`capture.nonblack_ratio` 三项，再解读图像；自述说画面未就绪时不得据此下结论。

## 故障排查

| 症状 | 排查 |
| --- | --- |
| 全黑 / 全白 | `--json` 看 `unstable`、`nonblack_ratio`、`detail_ratio`；`--wait-ms 1500` 再试；确认不是独占全屏 |
| 最小化截到旧画面 | 这是 `skip` 的设计；要新帧用 `--minimized auto`（会短暂呼出，不抢焦点） |
| 最小化怎么都截不到 | 刚启动就最小化没有缓存帧；换 `--minimized auto` 或 `--park` |
| 截错实例 | `--list --json` 拿 `pid` / `instance`，改用 `--pid` 或 `--index` |
| 模块坐标不对 | `--modules` 核对推断结果；写 `eggy-modules.ini`，或 `--rect` 硬指定 |
| 副屏 / 拔显示器黑屏 | `PrintWindow` 一般仍可用；不行时 `--park`（临时移窗再挪回） |
| 找不到窗口 | `--list --all`；编辑器以管理员运行时工具需同权限 |
| 录屏没得到 mp4 | 装 ffmpeg 或把 `ffmpeg.exe` 放 exe 同目录；否则自动写 `.avi`，`video.path` 指向它 |
| 图片太大 | `-o` 用 `.jpg` 配 `--quality`，或 `--region` 只截需要的那块 |

## 与其他通道的边界

- 只要游戏画面真假（EUI 渲染、玩法表现）→ `$CLI screenshot game`，直读引擎帧缓冲，不受桌面锁屏影响。
- 只要纯净场景（无编辑器绘制物）→ `$CLI screenshot offscreen`（待 CLI 落地，当前报错）。
- 需要编辑器界面本身、某个面板、或"不抢焦点地看一眼" → 本工具；录屏只有本工具能做。
- 需要批量对比多个编辑器实例 → `--multi`。
- 编辑器以管理员权限运行、或 macOS 环境 → 本工具不可用（仅 Windows），退回 CLI 通道。

## 升级

技能包只带预编译二进制（`bin/eggy-shot.exe`）。升级时用上游 Releases 的发布构建替换该文件，或在上游仓库执行 `build.sh --release` / `build.bat --release`（产物约 87 KB）；换版本后先跑 `--self-test` 与 `--version` 确认。许可证见 `bin/eggy-shot-LICENSE.txt`。
