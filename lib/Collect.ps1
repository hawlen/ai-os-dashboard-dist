# Read-only collectors over ~/.claude and project folders.
# Every function takes its root as a parameter so tests can use $TestDrive.

function Get-AgentInfo {
    param([string]$Path)
    $info = [pscustomobject]@{
        Name        = [IO.Path]::GetFileNameWithoutExtension($Path)
        Description = ''
        Model       = ''
    }
    # Assumes frontmatter fits in the first 50 lines -- agent bodies can be long, never slurp.
    $lines = @(Get-Content -LiteralPath $Path -Encoding UTF8 -TotalCount 50)
    if ($lines.Count -eq 0 -or $lines[0].Trim() -ne '---') { return $info }
    for ($i = 1; $i -lt $lines.Count; $i++) {
        if ($lines[$i].Trim() -eq '---') { break }
        if ($lines[$i] -match '^name:\s*(.+)$') { $info.Name = $Matches[1].Trim() }
        elseif ($lines[$i] -match '^description:\s*(.+)$') { $info.Description = $Matches[1].Trim() }
        elseif ($lines[$i] -match '^model:\s*(.+)$') { $info.Model = $Matches[1].Trim() }
    }
    return $info
}

function Get-InventoryFrom {
    param([string]$Root)
    $skills = @(); $agents = @(); $plugins = @()
    $skillsDir = Join-Path $Root 'skills'
    if (Test-Path -LiteralPath $skillsDir) {
        $skills = @(Get-ChildItem -LiteralPath $skillsDir -Directory | ForEach-Object { $_.Name })
    }
    $agentsDir = Join-Path $Root 'agents'
    if (Test-Path -LiteralPath $agentsDir) {
        $agents = @(Get-ChildItem -LiteralPath $agentsDir -Filter *.md -File |
            ForEach-Object { Get-AgentInfo -Path $_.FullName })
    }
    $pluginsDir = Join-Path $Root 'plugins\cache'
    if (Test-Path -LiteralPath $pluginsDir) {
        $plugins = @(Get-ChildItem -LiteralPath $pluginsDir -Directory | ForEach-Object { $_.Name })
    }
    return [pscustomobject]@{ Skills = $skills; Agents = $agents; Plugins = $plugins }
}

function Get-ProjectRealPath {
    param([string]$ProjectDir)
    $jsonlFiles = @(Get-ChildItem -LiteralPath $ProjectDir -Filter *.jsonl -File -ErrorAction SilentlyContinue |
        Sort-Object LastWriteTime -Descending)
    foreach ($f in $jsonlFiles) {
        # First lines only -- transcripts can be tens of MB, never slurp.
        $lines = @(Get-Content -LiteralPath $f.FullName -Encoding UTF8 -TotalCount 25 -ErrorAction SilentlyContinue)
        foreach ($line in $lines) {
            if ([string]::IsNullOrWhiteSpace($line)) { continue }
            $obj = $null
            try { $obj = ConvertFrom-Json -InputObject $line -ErrorAction Stop } catch { continue }
            if ($null -ne $obj -and $obj.PSObject.Properties['cwd'] -and $obj.cwd) {
                return [string]$obj.cwd
            }
        }
    }
    return $null
}

function Get-TranscriptStats {
    param([string]$ProjectDir)
    $jsonl = @(Get-ChildItem -LiteralPath $ProjectDir -Filter *.jsonl -File -ErrorAction SilentlyContinue)
    $sum = ($jsonl | Measure-Object -Property Length -Sum).Sum
    if ($null -eq $sum) { $sum = 0 }
    $newest = $null
    if ($jsonl.Count -gt 0) {
        $newest = ($jsonl | Sort-Object LastWriteTime -Descending)[0].LastWriteTime
    }
    return [pscustomobject]@{
        Count        = $jsonl.Count
        TotalMB      = [math]::Round($sum / 1MB, 1)
        LastActivity = $newest
    }
}

function Get-MemoryDocs {
    param([string]$RealPath)
    $memDir = Join-Path $RealPath 'memory'
    if (-not (Test-Path -LiteralPath $memDir)) { return @() }
    return @(Get-ChildItem -LiteralPath $memDir -Filter *.md -File | ForEach-Object {
        [pscustomobject]@{
            Name     = $_.Name
            FullPath = $_.FullName
            Content  = (Get-Content -LiteralPath $_.FullName -Encoding UTF8 -Raw)
        }
    })
}

function Get-ClaudeMdHistory {
    param([string]$RealPath)
    if (-not (Test-Path -LiteralPath (Join-Path $RealPath '.git'))) { return @() }
    $lines = $null
    try {
        $lines = & git -C $RealPath log --date=short --pretty='%ad %s' -- CLAUDE.md 2>$null
    } catch { return @() }
    if ($LASTEXITCODE -ne 0 -or $null -eq $lines) { return @() }
    return @($lines)
}
