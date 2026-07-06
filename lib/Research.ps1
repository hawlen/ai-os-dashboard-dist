# Read-only parser for the aia-research-bot vault (aia-research-archive).
# NEVER writes to the vault. Defensive: missing keys / pending notes / malformed
# files degrade to best-effort, never throw out of Get-ResearchVault.

function Get-NoteSection {
    param([string]$Body, [string]$Header, [int]$Level = 2)
    if ([string]::IsNullOrEmpty($Body)) { return '' }
    $out = New-Object System.Collections.Generic.List[string]
    $collect = $false
    foreach ($line in ($Body -split "`r?`n")) {
        if ($line -match '^(#{1,6})\s+(.+?)\s*$') {
            $lvl = $Matches[1].Length
            $htext = $Matches[2].Trim()
            if ($collect -and $lvl -le $Level) { break }
            if (-not $collect -and $lvl -eq $Level -and $htext -eq $Header) { $collect = $true; continue }
        }
        if ($collect) { $out.Add($line) }
    }
    return (($out -join "`n").Trim())
}

function Get-NewsHeadlines {
    param([object[]]$Briefs)
    # Headlines ARE the "## Today's signal" bullets brief.py already writes. Re-view them
    # chronologically. Safe because Get-NoteSection stops capture at the next ## (a forged
    # heading inside a bullet cannot bleed content) and every headline is escaped at render.
    $out = New-Object System.Collections.Generic.List[object]
    $seen = @{}
    foreach ($b in @($Briefs)) {
        if ($null -eq $b) { continue }
        $sig = Get-NoteSection -Body $b.Raw -Header "Today's signal" -Level 2
        if ([string]::IsNullOrEmpty($sig)) { continue }
        foreach ($line in ($sig -split "`r?`n")) {
            if ($line.Trim() -match '^[-*]\s+(.+)$') {
                $text = $Matches[1].Trim()
                if ([string]::IsNullOrEmpty($text)) { continue }
                $key = $text.ToLowerInvariant()
                if ($seen.ContainsKey($key)) { continue }   # dedup identical; Briefs are newest-first so the newest wins
                $seen[$key] = $true
                $out.Add([pscustomobject]@{ Date = $b.Date; Text = $text })
                if ($out.Count -ge 60) { return $out.ToArray() }
            }
        }
    }
    return $out.ToArray()
}

function ConvertFrom-ResearchNote {
    param([string]$Path, [string]$Code)
    $raw = [System.IO.File]::ReadAllText($Path)
    $fm = @{}
    $body = $raw
    if ($raw -match '(?s)^\s*---\s*\r?\n(.*?)\r?\n---\s*\r?\n(.*)$') {
        $body = $Matches[2]
        foreach ($line in ($Matches[1] -split "`r?`n")) {
            if ($line -match '^\s*([A-Za-z0-9_]+)\s*:\s*(.*)$') {
                $k = $Matches[1]; $v = $Matches[2].Trim()
                if ($v.Length -ge 2 -and $v.StartsWith('"') -and $v.EndsWith('"')) { $v = $v.Substring(1, $v.Length - 2) }
                $fm[$k] = $v
            }
        }
    }
    $title = $Code
    if ($body -match '(?m)^#\s+(.+?)\s*$') { $title = $Matches[1].Trim() }
    $analysisBlock = Get-NoteSection -Body $body -Header 'Analysis' -Level 2
    return [pscustomobject]@{
        Code = $Code; Title = $title
        Uploader = [string]$fm['uploader']; Platform = [string]$fm['platform']; SourceUrl = [string]$fm['source_url']
        Date = [string]$fm['date']; CapturedAt = [string]$fm['captured_at']; Status = [string]$fm['status']
        Caption = (Get-NoteSection -Body $body -Header 'Caption' -Level 2)
        Transcript = (Get-NoteSection -Body $body -Header 'Transcript' -Level 2)
        Analysis = [pscustomobject]@{
            WhatItIs = (Get-NoteSection -Body $analysisBlock -Header 'What it is' -Level 3)
            WhyItMatters = (Get-NoteSection -Body $analysisBlock -Header 'Why it matters' -Level 3)
            HowItHelps = (Get-NoteSection -Body $analysisBlock -Header 'How it could help my projects' -Level 3)
            NextStep = (Get-NoteSection -Body $analysisBlock -Header 'Concrete next step' -Level 3)
        }
        Raw = $body
    }
}

function Get-IdeaBacklog {
    param([string]$VaultPath)
    # Read-only parse of <vault>/ideas/backlog.md into {Id;State;Text;Src}. State via the
    # SAME fixed lexicon as the bot (unknown token -> 'new'); malformed line -> skip. The
    # state token is read positionally (right after the checkbox) so a forged '(promoted)'
    # inside idea TEXT can never masquerade as the state.
    if ([string]::IsNullOrEmpty($VaultPath)) { return @() }
    $path = Join-Path $VaultPath 'ideas\backlog.md'
    if (-not (Test-Path -LiteralPath $path)) { return @() }
    $states = @('new', 'investigating', 'promoted', 'dismissed', 'planned')
    $out = New-Object System.Collections.Generic.List[object]
    $raw = ''
    try { $raw = [System.IO.File]::ReadAllText($path) } catch { return @() }
    foreach ($line in ($raw -split "`r?`n")) {
        if ($line -match '^- \[[ xX]\] \(([a-z]+)\) ([0-9a-f]{8}) :: (.*)$') {
            $state = $Matches[1]; $id = $Matches[2]; $rest = $Matches[3]
            if ($states -notcontains $state) { $state = 'new' }
            $src = ''
            if ($rest -match '\s--\s+src:(\d{4}-\d{2}-\d{2})\s*$') { $src = $Matches[1] }
            $rest = $rest -replace '\s--\s+src:\d{4}-\d{2}-\d{2}\s*$', ''
            $out.Add([pscustomobject]@{ Id = $id; State = $state; Text = $rest.Trim(); Src = $src })
        }
    }
    return $out.ToArray()
}

function Get-ResearchVault {
    param([string]$VaultPath)
    $result = [pscustomobject]@{ Available = $false; VaultPath = $VaultPath; Reason = ''; Notes = @(); Masterminds = @(); Briefs = @(); Feed = @(); Backlog = @() }
    if ([string]::IsNullOrEmpty($VaultPath) -or -not (Test-Path -LiteralPath $VaultPath)) { $result.Reason = 'vault path not found'; return $result }
    $researchDir = Join-Path $VaultPath 'research'
    if (-not (Test-Path -LiteralPath $researchDir)) { $result.Reason = 'no research/ folder in vault'; return $result }
    $result.Available = $true

    $notes = New-Object System.Collections.Generic.List[object]
    foreach ($f in @(Get-ChildItem -LiteralPath $researchDir -Filter '*.md' -File -ErrorAction SilentlyContinue)) {
        try {
            $note = ConvertFrom-ResearchNote -Path $f.FullName -Code $f.BaseName
            # Skip files that are not real notes: a bot-produced note always has
            # frontmatter, so no date/source/status signal at all means garbage.
            if ([string]::IsNullOrEmpty($note.Date) -and [string]::IsNullOrEmpty($note.SourceUrl) -and [string]::IsNullOrEmpty($note.Status)) { continue }
            $notes.Add($note)
        } catch { }
    }
    $result.Notes = @($notes | Sort-Object -Property @{Expression = { $_.Date }; Descending = $true}, @{Expression = { $_.Code }; Descending = $true})

    $mmDir = Join-Path $VaultPath 'masterminds'
    $mm = New-Object System.Collections.Generic.List[object]
    if (Test-Path -LiteralPath $mmDir) {
        foreach ($f in @(Get-ChildItem -LiteralPath $mmDir -Filter '*.md' -File -ErrorAction SilentlyContinue)) {
            $raw = ''
            try { $raw = [System.IO.File]::ReadAllText($f.FullName) } catch { }
            # Strip YAML frontmatter so it doesn't render as stray paragraphs (notes do this too).
            if ($raw -match '(?s)^\s*---\s*\r?\n(.*?)\r?\n---\s*\r?\n(.*)$') { $raw = $Matches[2] }
            $title = $f.BaseName
            if ($raw -match '(?m)^#\s+(.+?)\s*$') { $title = $Matches[1].Trim() }
            $date = ''
            if ($f.BaseName -match '^(\d{4}-\d{2}-\d{2})') { $date = $Matches[1] }
            $mm.Add([pscustomobject]@{ Name = $f.BaseName; Date = $date; Title = $title; Raw = $raw })
        }
    }
    $result.Masterminds = @($mm | Sort-Object -Property @{Expression = { $_.Date }; Descending = $true})

    # Daily briefs (written by the bot's brief.py: briefs/<date>-brief.md). Read wholesale
    # like masterminds -- the dashboard renders the body via ConvertTo-DashHtml (XSS-safe)
    # and never parses it by heading, so there is no heading-forgery surface here.
    $briefsDir = Join-Path $VaultPath 'briefs'
    $briefs = New-Object System.Collections.Generic.List[object]
    if (Test-Path -LiteralPath $briefsDir) {
        foreach ($f in @(Get-ChildItem -LiteralPath $briefsDir -Filter '*-brief.md' -File -ErrorAction SilentlyContinue)) {
            $raw = ''
            try { $raw = [System.IO.File]::ReadAllText($f.FullName) } catch { }
            if ($raw -match '(?s)^\s*---\s*\r?\n(.*?)\r?\n---\s*\r?\n(.*)$') { $raw = $Matches[2] }
            $title = $f.BaseName
            if ($raw -match '(?m)^#\s+(.+?)\s*$') { $title = $Matches[1].Trim() }
            $date = ''
            if ($f.BaseName -match '^(\d{4}-\d{2}-\d{2})') { $date = $Matches[1] }
            $briefs.Add([pscustomobject]@{ Name = $f.BaseName; Date = $date; Title = $title; Raw = $raw })
        }
    }
    $result.Briefs = @($briefs | Sort-Object -Property @{Expression = { $_.Date }; Descending = $true}, @{Expression = { $_.Name }; Descending = $true})
    $result.Feed = @(Get-NewsHeadlines $result.Briefs)
    $result.Backlog = @(Get-IdeaBacklog $VaultPath)
    return $result
}
