---
name: eggy-playtest
description: |
  蛋仔派对自动跑测技能。循环执行「试玩 → 等待 → 停止 → 读日志 → 修复」，直到无报错或达 5 轮上限。

  使用场景：修改完成后的试玩测试验证。
---

# 自动跑测流程

## 核心原则

1. **严格按顺序执行，不可跳步**
2. **必须先停止试玩，再读取日志**
3. **发现报错自动修复，不询问用户**
4. **使用状态轮询替代固定等待**

## CLI 配置

editor-cli 由编辑器预检脚本统一下载到用户目录 `~/.eggitor/cli/` 下。根据当前 shell 定位 `$CLI` 变量：

**cmd（Windows）：**

```cmd
REM 先用 %USERPROFILE% 直接拼接；取不到或文件不存在时用 PowerShell .NET API 兜底
set "CLI=%USERPROFILE%\.eggitor\cli\editor-cli.exe"
if not exist "%CLI%" (
    for /f "delims=" %%i in ('powershell -NoProfile -Command "[Environment]::GetFolderPath('UserProfile')"') do set "homeDir=%%i"
    if defined homeDir set "CLI=%homeDir%\.eggitor\cli\editor-cli.exe"
)
if not exist "%CLI%" (
    echo 未找到 editor-cli.exe（预期路径：%CLI%）。请确认 CLI 已下载到该位置，或在此提供绝对路径。
)
```

**bash / zsh（macOS）：**

```bash
home_dir="${HOME:-$(eval echo ~)}"
CLI="$home_dir/.eggitor/cli/editor-cli"
```

> 若上述方式仍找不到 editor-cli，请要求用户提供其绝对路径并赋值给 `$CLI`。

得到 `$CLI` 变量后，即可用于下方各步骤。命令示例统一用 `$CLI <command> ...` 形式。

## 执行步骤

### 步骤 1：开始试玩

```cmd
# 先检查状态确认未在试玩（In Game Runtime: False）
$CLI status
# 启动试玩
$CLI play start
```

### 步骤 2：轮询确认已进入试玩

```cmd
# 每 5 秒检查一次，最多 10 次
$CLI status
# In Game Runtime: True → 继续
# In Game Runtime: False（仍在加载）→ 继续等待
# 连接失败 → 报错退出
# 超时 → 跳过本轮
```

### 步骤 3：停止试玩

```cmd
$CLI play stop
# 轮询确认已退出试玩（每 5 秒 $CLI status 一次，最多 10 次，直到 In Game Runtime: False）
```

### 步骤 4：读取日志分析

用 `$CLI log latest --level error`（或 `$CLI log grep "stack traceback"` / `$CLI log grep "attempt to"`）检查本轮报错（CLI 连不上时才退回直接读 `log.txt`）：
- **无报错** → 输出 `✅ 自动跑测完成` → 结束
- **有报错** → 进入步骤 5

### 步骤 5：修复代码

1. 错误摘要（ 1~3 条关键 error/stack）
2. 可能原因分析
3. **直接修改 Lua 文件**
4. 修复说明

修复后 → `🔄 第 N 轮修复完成，开始第 N+1 轮...` → 回到步骤 1

达到 5 轮 → `❌ 已达最大轮次，请人工介入。`

## 输出格式

```
## 🔄 第 N / 5 轮自动跑测

**步骤1**: 开始试玩 ✅
**步骤2**: 等待就绪 (Xs) ✅
**步骤3**: 停止试玩 ✅
**步骤4**: 读取日志 → 发现 X 个错误

### 错误摘要
1. [错误内容]

### 修复操作
- 文件: main.lua 第 XX 行
- 修改: [说明]
```

## 注意事项

1. 绝对不在试玩运行中读取日志
2. 超时（60s）不计入 5 轮上限
3. 连续两轮相同错误，尝试不同修复策略
