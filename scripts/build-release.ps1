# 构建发行包：dist/eggy-skills-vX.Y.Z.zip（顶层只有 eggy/）+ SHA256
# 用法：pwsh scripts/build-release.ps1 -Version v1.0.0
[CmdletBinding()]
param(
    [string]$Version = "v1.0.0"
)

$ErrorActionPreference = "Stop"

$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

if ($Version -notmatch '^v\d+\.\d+\.\d+([-.].+)?$') {
    throw "版本号格式应为 v1.0.0 / v1.0.0-beta.1，当前：$Version"
}

$skill = Join-Path $root "eggy\SKILL.md"
if (-not (Test-Path -LiteralPath $skill)) {
    throw "找不到 eggy\SKILL.md，请在仓库根目录执行"
}

# 基本完整性检查：入口文件与两个随包工具
foreach ($p in @("eggy\bin\eggy-shot.exe", "eggy\bin\eui.exe")) {
    if (-not (Test-Path -LiteralPath (Join-Path $root $p))) {
        throw "缺少随包工具：$p"
    }
}

# frontmatter 至少要有 name / description
$head = Get-Content -LiteralPath $skill -TotalCount 40 -Encoding UTF8
if (-not ($head -match '^name:\s*eggy')) { throw "SKILL.md frontmatter 缺少 name: eggy" }
if (-not ($head -match '^description:'))  { throw "SKILL.md frontmatter 缺少 description" }

$dist = Join-Path $root "dist"
if (Test-Path -LiteralPath $dist) { Remove-Item -LiteralPath $dist -Recurse -Force }
New-Item -ItemType Directory -Path $dist | Out-Null

$zipName = "eggy-skills-$Version.zip"
$zipPath = Join-Path $dist $zipName

Write-Host "打包 eggy\ ..."
Compress-Archive -Path (Join-Path $root "eggy") -DestinationPath $zipPath -CompressionLevel Optimal

# 校验 zip 顶层只有 eggy/
Add-Type -AssemblyName System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::OpenRead($zipPath)
try {
    $tops = $archive.Entries |
        ForEach-Object { ($_.FullName -split '/')[0] } |
        Where-Object { $_ } |
        Sort-Object -Unique
} finally {
    $archive.Dispose()
}
$tops = @($tops)
if (-not ($tops.Count -eq 1 -and $tops[0] -eq 'eggy')) {
    throw "zip 顶层目录不是唯一的 eggy/：$($tops -join ', ')"
}

$hash = (Get-FileHash -LiteralPath $zipPath -Algorithm SHA256).Hash.ToLower()
"$hash  $zipName" | Set-Content -LiteralPath "$zipPath.sha256" -Encoding Ascii

$sizeMB = [math]::Round((Get-Item -LiteralPath $zipPath).Length / 1MB, 2)
$files = (Get-ChildItem -LiteralPath (Join-Path $root "eggy") -Recurse -File).Count

Write-Host ""
Write-Host "完成：dist\$zipName"
Write-Host "  版本：$Version"
Write-Host "  文件：$files 个 / $sizeMB MB"
Write-Host "  SHA256：$hash"
