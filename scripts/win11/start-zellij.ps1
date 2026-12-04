# 在当前 zellij 会话里新建一个命名 tab 并左右分屏：左 shell + 右 yazi。
# 前提：本脚本在 zellij 会话内运行（ZELLIJ 环境变量存在）。
# 试点期与 start-rmux.ps1 并存，不替换 rmux。
#
# 用法（在仓库根目录、zellij 会话内运行）：
#   .\scripts\win11\start-zellij.ps1                      # tab 名 dev，起始目录 = 当前目录
#   .\scripts\win11\start-zellij.ps1 -Name work            # tab 名 work
#   .\scripts\win11\start-zellij.ps1 -Name demo -Directory D:\proj
#   .\scripts\win11\start-zellij.ps1 -Name demo -NewTerminalWindow   # 另开 Windows Terminal 接入

[CmdletBinding()]
param(
    [Parameter(Position = 0)]
    [ValidateNotNullOrEmpty()]
    [string]$Name = "dev",

    [string]$Directory,

    [switch]$NewTerminalWindow
)

$ErrorActionPreference = "Stop"

function Test-CommandExists {
    param([string]$CommandName)
    return [bool](Get-Command $CommandName -ErrorAction SilentlyContinue)
}

function Invoke-ZellijAction {
    param([string[]]$Arguments)

    $output = & zellij @Arguments 2>&1
    if ($LASTEXITCODE -ne 0) {
        throw ("zellij {0} 失败（退出码 {1}）: {2}" -f ($Arguments -join ' '), $LASTEXITCODE, ($output -join "`n"))
    }
    return ([string]($output | Select-Object -Last 1)).Trim()
}

Write-Host "==> Checking tools"
if (-not (Test-CommandExists "zellij")) {
    throw "未找到 zellij。请先运行 .\scripts\win11\install.ps1，详见 docs/win11-toolchain.md。"
}
if (-not (Test-Path Env:ZELLIJ)) {
    throw "当前不在 zellij 会话内（未检测到 ZELLIJ 环境变量）。请先进入 zellij 会话再运行本脚本。"
}
if ($NewTerminalWindow -and -not (Test-CommandExists "wt")) {
    throw "未找到 wt（Windows Terminal），无法使用 -NewTerminalWindow。请安装后重试。"
}

# ZELLIJ_SESSION_NAME 由 zellij 注入；会话重命名后旧 pane 可能不更新，新 pane 会拿到新值。
$sessionName = $env:ZELLIJ_SESSION_NAME
if (-not $sessionName) {
    throw "无法读取当前 zellij 会话名（ZELLIJ_SESSION_NAME 为空）。"
}

$startDir = if ($Directory) { $Directory } else { (Get-Location).ProviderPath }
if (-not (Test-Path -LiteralPath $startDir -PathType Container)) {
    throw "起始目录不存在: $startDir"
}
$startDir = (Resolve-Path -LiteralPath $startDir).ProviderPath

Write-Host ("  zellij  {0}" -f ((& zellij --version) -join " "))
Write-Host ("  session {0}" -f $sessionName)
Write-Host ("  tab     {0}" -f $Name)
Write-Host ("  dir     {0}" -f $startDir)

# --no-focus：先建好再统一切换，避免中间态抢焦点。
Write-Host "`n==> Creating tab '$Name'"
$tabId = Invoke-ZellijAction @("action", "new-tab", "--name", $Name, "--cwd", $startDir, "--no-focus")
if (-not $tabId) {
    throw "新建 tab '$Name' 失败（未返回 tab id）。"
}

try {
    Write-Host "`n==> Splitting tab (left shell + right yazi)"
    $paneId = Invoke-ZellijAction @(
        "action", "new-pane",
        "--tab-id", $tabId,
        "--direction", "right",
        "--cwd", $startDir,
        "--no-focus",
        "--", "yazi"
    )
    if (-not $paneId) {
        throw "右侧新建 pane 失败（未返回 pane id）。"
    }
    Write-Host ("  右侧 pane: {0}" -f $paneId)
} catch {
    $original = $_
    Write-Warning ("清理新建 tab: {0}" -f $original.Exception.Message)
    try {
        Invoke-ZellijAction @("action", "close-tab-by-id", $tabId) | Out-Null
    } catch {
        Write-Warning ("自动关闭 tab 失败，请手动执行: zellij action close-tab-by-id {0}" -f $tabId)
    }
    throw $original
}

Write-Host "`n==> Switching to tab '$Name'"
Invoke-ZellijAction @("action", "go-to-tab-by-id", $tabId) | Out-Null

if ($NewTerminalWindow) {
    Write-Host "`n==> Launching new Windows Terminal window: $Name"
    $attachCommand = 'zellij attach "{0}"' -f $sessionName
    $wtArgs = @(
        '-w', 'new',
        'new-tab',
        '--title', "zellij: $Name",
        '--suppressApplicationTitle',
        '-d', $startDir,
        'pwsh', '-NoProfile', '-Command', $attachCommand
    )
    & wt @wtArgs
    if ($LASTEXITCODE -ne 0) {
        throw "启动 Windows Terminal 窗口失败（退出码 $LASTEXITCODE）。tab '$Name' 已在 session $sessionName 中，可用 zellij attach `"$sessionName`" 接入。"
    }
}

Write-Host "`n完成。tab '$Name' 已在 session $sessionName 中打开（左 shell + 右 yazi）。"
Write-Host "  切回该 tab:  zellij action go-to-tab-by-id $tabId"
Write-Host "  关闭该 tab:  zellij action close-tab-by-id $tabId"
