# AI OS Dashboard generator. Reads ~/.claude, project folders, git and the
# local template clone (ALL READ-ONLY) and writes one self-contained
# dashboard.html. Spec: docs/superpowers/specs/2026-07-04-dashboard-v1-design.md
[CmdletBinding()]
param(
    [string]$ClaudeDir = (Join-Path $env:USERPROFILE '.claude'),
    [string]$TemplatePath = (Join-Path $env:USERPROFILE 'Documents\ai-os-template'),
    [string]$OutputPath = '',
    [switch]$NoOpen,
    [string]$TokenCachePath = '',
    [switch]$SkipTokens,
    [string]$VaultPath = ''
)
$ErrorActionPreference = 'Stop'
. (Join-Path $PSScriptRoot 'lib\Markdown.ps1')
. (Join-Path $PSScriptRoot 'lib\Collect.ps1')
. (Join-Path $PSScriptRoot 'lib\Classify.ps1')
. (Join-Path $PSScriptRoot 'lib\Drift.ps1')
. (Join-Path $PSScriptRoot 'lib\Tokens.ps1')
. (Join-Path $PSScriptRoot 'lib\Research.ps1')
. (Join-Path $PSScriptRoot 'lib\Render.ps1')
. (Join-Path $PSScriptRoot 'lib\Brain.ps1')
. (Join-Path $PSScriptRoot 'lib\BrainFonts.ps1')

if ([string]::IsNullOrEmpty($OutputPath)) {
    $OutputPath = Join-Path $PSScriptRoot 'dashboard.html'
}
if ([string]::IsNullOrEmpty($TokenCachePath)) {
    $TokenCachePath = Join-Path $PSScriptRoot 'tokencache.json'
}
if ([string]::IsNullOrEmpty($VaultPath)) { $VaultPath = Join-Path $env:USERPROFILE 'Documents\aia-research-archive' }

$degraded = 0

# Template baseline: date of last commit if git works, else folder mtime.
$templateOk = Test-Path -LiteralPath $TemplatePath
$baseline = ''
if ($templateOk) {
    $tplDate = $null
    try {
        $tplDate = & git -C $TemplatePath log -1 --date=short --pretty='%ad' 2>$null
        if ($LASTEXITCODE -ne 0) { $tplDate = $null }
    } catch { $tplDate = $null }
    if (-not $tplDate) { $tplDate = (Get-Item -LiteralPath $TemplatePath).LastWriteTime.ToString('yyyy-MM-dd') }
    $baseline = 'vs ai-os-template @ {0}' -f $tplDate
} else {
    $degraded++
}

$globalInventory = $null
try { $globalInventory = Get-InventoryFrom -Root $ClaudeDir } catch { $degraded++ }

$projects = New-Object System.Collections.Generic.List[object]
$projectsRoot = Join-Path $ClaudeDir 'projects'
$projectDirs = @()
if (Test-Path -LiteralPath $projectsRoot) {
    $projectDirs = @(Get-ChildItem -LiteralPath $projectsRoot -Directory)
} else {
    $degraded++
}

$tokenByProject = $null
if (-not $SkipTokens) {
    try { $tokenByProject = Update-TokenCache -CachePath $TokenCachePath -ProjectDirs $projectDirs }
    catch { $degraded++; $tokenByProject = $null }
}

foreach ($dir in $projectDirs) {
    $errors = New-Object System.Collections.Generic.List[string]
    $realPath = $null; $verified = $false
    try { $realPath = Get-ProjectRealPath -ProjectDir $dir.FullName } catch { $errors.Add('path: ' + $_.Exception.Message) }
    if ($realPath) { $verified = $true } else { $realPath = $dir.Name }

    $stats = $null
    try { $stats = Get-TranscriptStats -ProjectDir $dir.FullName } catch { $errors.Add('transcripts: ' + $_.Exception.Message) }

    $tier = 'Misc'
    try { $tier = Get-ProjectTier -RealPath $realPath } catch { $errors.Add('tier: ' + $_.Exception.Message) }

    $inventory = $null; $drift = $null; $history = @(); $memoryDocs = @()
    if ($tier -ne 'Misc') {
        try { $inventory = Get-InventoryFrom -Root (Join-Path $realPath '.claude') } catch { $errors.Add('inventory: ' + $_.Exception.Message) }
    }
    if ($tier -eq 'AIOS') {
        if ($templateOk) {
            try { $drift = Compare-TemplateDrift -TemplatePath $TemplatePath -ProjectPath $realPath }
            catch { $errors.Add('drift: ' + $_.Exception.Message) }
        }
        try { $history = Get-ClaudeMdHistory -RealPath $realPath } catch { $errors.Add('history: ' + $_.Exception.Message) }
        try { $memoryDocs = Get-MemoryDocs -RealPath $realPath } catch { $errors.Add('memory: ' + $_.Exception.Message) }
    }
    $tokenStats = $null
    if ($null -ne $tokenByProject -and $tokenByProject.ContainsKey($dir.Name)) {
        try { $tokenStats = ConvertTo-TokenStats -Days $tokenByProject[$dir.Name] }
        catch { $errors.Add('tokens: ' + $_.Exception.Message) }
    }
    if ($errors.Count -gt 0) { $degraded++ }

    $projects.Add([pscustomobject]@{
        FolderName      = $dir.Name
        RealPath        = $realPath
        PathVerified    = $verified
        Tier            = $tier
        Stats           = $stats
        Inventory       = $inventory
        Drift           = $drift
        DriftBaseline   = $baseline
        ClaudeMdHistory = $history
        MemoryDocs      = $memoryDocs
        TokenStats      = $tokenStats
        Errors          = $errors.ToArray()
    })
}

# Order: AIOS first, then Partial by last activity (newest first), Misc last.
$sorted = New-Object System.Collections.Generic.List[object]
foreach ($p in @($projects | Where-Object { $_.Tier -eq 'AIOS' })) { $sorted.Add($p) }
$partialSorted = @($projects | Where-Object { $_.Tier -eq 'Partial' } |
    Sort-Object { if ($null -ne $_.Stats -and $null -ne $_.Stats.LastActivity) { $_.Stats.LastActivity } else { [datetime]::MinValue } } -Descending)
foreach ($p in $partialSorted) { $sorted.Add($p) }
foreach ($p in @($projects | Where-Object { $_.Tier -eq 'Misc' })) { $sorted.Add($p) }

$globalTokenStats = $null
$usageTimeframes = $null
if ($null -ne $tokenByProject) {
    try {
        $mergedDays = Merge-TokenDays -Sources @($tokenByProject.Values)
        $globalTokenStats = ConvertTo-TokenStats -Days $mergedDays
        # recent minute-precision parse (last 24h) for the hourly/minute frames
        $recentMins = @{}
        $sinceMin = (Get-Date).AddHours(-24)
        foreach ($pd in $projectDirs) {
            Get-ChildItem -LiteralPath $pd.FullName -Filter *.jsonl -ErrorAction SilentlyContinue |
                Where-Object { $_.LastWriteTime -ge $sinceMin } | ForEach-Object {
                    try {
                        $m = Read-TranscriptTokenMinutes -Path $_.FullName -Since $sinceMin
                        foreach ($k in @($m.Keys)) {
                            if (-not $recentMins.ContainsKey($k)) { $recentMins[$k] = @{} }
                            foreach ($mm in @($m[$k].Keys)) {
                                if (-not $recentMins[$k].ContainsKey($mm)) { $recentMins[$k][$mm] = @{ Out = [long]0 } }
                                $recentMins[$k][$mm].Out += [long]$m[$k][$mm].Out
                            }
                        }
                    } catch { }
                }
        }
        $usageTimeframes = Get-TokenBuckets -Days $mergedDays -Minutes $recentMins
    }
    catch { $degraded++ }
}

$research = $null
try { $research = Get-ResearchVault -VaultPath $VaultPath } catch { $degraded++ }

$model = [pscustomobject]@{
    GeneratedAt      = (Get-Date).ToString('yyyy-MM-dd HH:mm')
    Projects         = $sorted.ToArray()
    GlobalInventory  = $globalInventory
    GlobalTokenStats = $globalTokenStats
    UsageTimeframes  = $usageTimeframes
    DegradedCount    = $degraded
    Research         = $research
}

$html = New-DashboardHtml -Model $model
$outDir = Split-Path -Parent $OutputPath
if ($outDir -and -not (Test-Path -LiteralPath $outDir)) {
    New-Item -ItemType Directory -Force -Path $outDir | Out-Null
}
Set-Content -LiteralPath $OutputPath -Value $html -Encoding UTF8
Write-Host ('Dashboard written: {0} ({1} projects, {2} degraded sections)' -f $OutputPath, $sorted.Count, $degraded)
if (-not $NoOpen) { Start-Process $OutputPath }
