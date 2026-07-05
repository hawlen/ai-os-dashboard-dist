# Machine-layer install helpers for the AI OS Dashboard: locate Chrome, build the
# launcher argument string, and create the desktop shortcut. PowerShell 5.1, no admin.

function Find-Chrome {
    param([string[]]$ProbeRoots)
    if (-not $ProbeRoots) {
        $ProbeRoots = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $env:LOCALAPPDATA)
    }
    $seen = @{}
    foreach ($root in $ProbeRoots) {
        if (-not $root) { continue }
        if ($seen.ContainsKey($root)) { continue }   # skip identical roots (e.g. ProgramFiles == ProgramFiles(x86))
        $seen[$root] = $true
        $candidate = Join-Path $root 'Google\Chrome\Application\chrome.exe'
        if (Test-Path -LiteralPath $candidate) { return $candidate }
    }
    return $null
}

function Get-ShortcutArguments {
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [string]$ChromePath
    )
    $gen  = Join-Path $RepoRoot 'generate.ps1'
    $html = Join-Path $RepoRoot 'dashboard.html'
    $prefix = '-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -Command'
    if ($ChromePath) {
        return "$prefix ""& '$gen' -NoOpen; Start-Process '$ChromePath' '$html'"""
    }
    return "$prefix ""& '$gen'"""
}

function Install-DashboardShortcut {
    param(
        [Parameter(Mandatory = $true)][string]$RepoRoot,
        [Parameter(Mandatory = $true)][string]$DesktopPath,
        [string]$ChromePath
    )
    if (-not (Test-Path -LiteralPath $DesktopPath)) {
        New-Item -ItemType Directory -Force -Path $DesktopPath | Out-Null
    }
    $lnkPath = Join-Path $DesktopPath 'AI OS Dashboard.lnk'
    $shell = New-Object -ComObject WScript.Shell
    $sc = $shell.CreateShortcut($lnkPath)
    $sc.TargetPath       = Join-Path $PSHOME 'powershell.exe'
    $sc.Arguments        = Get-ShortcutArguments -RepoRoot $RepoRoot -ChromePath $ChromePath
    $sc.WorkingDirectory = $RepoRoot
    $sc.Description      = 'AI OS Dashboard'
    $sc.Save()
    return $lnkPath
}
