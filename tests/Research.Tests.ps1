$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Research.ps1"

function New-VaultFixture {
    $root = Join-Path $TestDrive ('vault-' + [guid]::NewGuid().ToString('N'))
    New-Item -ItemType Directory -Force -Path (Join-Path $root 'research') | Out-Null
    $note = @'
---
source_url: "https://www.instagram.com/reel/ABC123/"
platform: instagram
uploader: "sebastian | Ai & Income"
date: 2026-07-01
captured_at: "2026-07-01T04:00:23"
status: done
---

# sebastian | Ai & Income

## Caption
Cool AI tool for agents.

## Transcript
So today we look at building agents...

## Analysis
### What it is
An agent framework.
### Why it matters
Agents are the future.
### How it could help my projects
Could power the dashboard's research loop.
### Concrete next step
Prototype an integration.
'@
    Set-Content -LiteralPath (Join-Path $root 'research\2026-07-01-ABC123.md') -Value $note -Encoding UTF8
    $pending = "---`nplatform: instagram`nuploader: pend`ndate: 2026-06-30`nstatus: pending`n---`n`n# Pending note`n`n## Caption`nnot analyzed yet"
    Set-Content -LiteralPath (Join-Path $root 'research\2026-06-30-PEND.md') -Value $pending -Encoding UTF8
    return $root
}

Describe 'Get-ResearchVault' {
    It 'returns Available=$false when the vault path is missing' {
        $r = Get-ResearchVault -VaultPath (Join-Path $TestDrive 'nope')
        $r.Available | Should Be $false
        $r.Reason | Should Match 'not found'
    }
    It 'returns Available=$false when there is no research folder' {
        $empty = Join-Path $TestDrive 'empty'; New-Item -ItemType Directory -Force -Path $empty | Out-Null
        (Get-ResearchVault -VaultPath $empty).Available | Should Be $false
    }
    It 'parses notes newest-first with frontmatter and analysis sections' {
        $r = Get-ResearchVault -VaultPath (New-VaultFixture)
        $r.Available | Should Be $true
        @($r.Notes).Count | Should Be 2
        $r.Notes[0].Date | Should Be '2026-07-01'
        $r.Notes[0].Uploader | Should Be ('sebastian | Ai & Income')
        $r.Notes[0].Platform | Should Be 'instagram'
        $r.Notes[0].SourceUrl | Should Match 'instagram.com/reel/ABC123'
        $r.Notes[0].Status | Should Be 'done'
        $r.Notes[0].Caption | Should Match 'Cool AI tool'
        $r.Notes[0].Analysis.HowItHelps | Should Match 'research loop'
        $r.Notes[0].Analysis.NextStep | Should Match 'Prototype'
    }
    It 'degrades on a pending note with no analysis' {
        $r = Get-ResearchVault -VaultPath (New-VaultFixture)
        $pend = @($r.Notes | Where-Object { $_.Status -eq 'pending' })[0]
        $pend.Analysis.NextStep | Should Be ''
        $pend.Caption | Should Match 'not analyzed'
    }
    It 'returns an empty masterminds list when the folder is absent' {
        (Get-ResearchVault -VaultPath (New-VaultFixture)).Masterminds.Count | Should Be 0
    }
    It 'parses masterminds when the folder is present' {
        $root = New-VaultFixture
        New-Item -ItemType Directory -Force -Path (Join-Path $root 'masterminds') | Out-Null
        $mm = "---`ntitle: raw fm`ndate: 2026-07-02`n---`n`n# Growth Mastermind Recap`n`nNotes from the July session."
        Set-Content -LiteralPath (Join-Path $root 'masterminds\2026-07-02-slug.md') -Value $mm -Encoding UTF8
        $r = Get-ResearchVault -VaultPath $root
        $r.Masterminds.Count | Should BeGreaterThan 0
        $r.Masterminds[0].Title | Should Be 'Growth Mastermind Recap'
        $r.Masterminds[0].Date | Should Be '2026-07-02'
        # frontmatter is stripped from Raw (not rendered as stray paragraphs)
        $r.Masterminds[0].Raw | Should Not Match 'title: raw fm'
        $r.Masterminds[0].Raw | Should Match 'Growth Mastermind Recap'
    }
    It 'returns an empty briefs list when the folder is absent' {
        (Get-ResearchVault -VaultPath (New-VaultFixture)).Briefs.Count | Should Be 0
    }
    It 'parses briefs newest-first with frontmatter stripped' {
        $root = New-VaultFixture
        New-Item -ItemType Directory -Force -Path (Join-Path $root 'briefs') | Out-Null
        $b1 = "---`ntype: brief`ndate: 2026-07-05`nitem_count: 2`n---`n`n# Daily Brief - 2026-07-05`n`n## Today's signal`n- older item"
        $b2 = "---`ntype: brief`ndate: 2026-07-06`nitem_count: 3`n---`n`n# Daily Brief - 2026-07-06`n`n## Today's signal`n- newer item"
        Set-Content -LiteralPath (Join-Path $root 'briefs\2026-07-05-brief.md') -Value $b1 -Encoding UTF8
        Set-Content -LiteralPath (Join-Path $root 'briefs\2026-07-06-brief.md') -Value $b2 -Encoding UTF8
        $r = Get-ResearchVault -VaultPath $root
        $r.Briefs.Count | Should Be 2
        $r.Briefs[0].Date | Should Be '2026-07-06'
        $r.Briefs[0].Raw | Should Match 'newer item'
        $r.Briefs[0].Raw | Should Not Match 'type: brief'
    }
    It 'degrades gracefully on a malformed note without losing well-formed notes' {
        $root = New-VaultFixture
        $garbage = [byte[]](0,159,146,150,255,254,0,1,2,3,200,201)
        [System.IO.File]::WriteAllBytes((Join-Path $root 'research\2026-06-29-GARBAGE.md'), $garbage)
        { Get-ResearchVault -VaultPath $root } | Should Not Throw
        $r = Get-ResearchVault -VaultPath $root
        $r.Available | Should Be $true
        @($r.Notes | Where-Object { $_.Code -eq '2026-07-01-ABC123' }).Count | Should Be 1
        @($r.Notes | Where-Object { $_.Code -eq '2026-06-30-PEND' }).Count | Should Be 1
        @($r.Notes | Where-Object { $_.Code -eq '2026-06-29-GARBAGE' }).Count | Should Be 0
        @($r.Notes).Count | Should Be 2
    }
}
