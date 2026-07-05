#requires -Version 5
<#
  AI OS Dashboard — per-machine installer. Creates/refreshes the desktop shortcut
  that (re)generates and opens the dashboard. Invoked by the AI OS machine-layer
  installer after it clones/updates this repo. Safe to run repeatedly. No admin.

  Run:  powershell -NoProfile -ExecutionPolicy Bypass -File .\install.ps1
#>
[CmdletBinding()]
param()
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Install.ps1')

$chrome = Find-Chrome
$shortcutArgs = @{
    RepoRoot    = $PSScriptRoot
    DesktopPath = [Environment]::GetFolderPath('Desktop')
    ChromePath  = $chrome
}
$lnk = Install-DashboardShortcut @shortcutArgs
$mode = if ($chrome) { "Chrome ($chrome)" } else { 'default browser' }
Write-Host "[ai-os-dashboard] shortcut created: $lnk"
Write-Host "[ai-os-dashboard] launches via $mode"
