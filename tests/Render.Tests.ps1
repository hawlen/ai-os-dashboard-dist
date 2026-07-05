$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Markdown.ps1"
. "$repo\lib\Tokens.ps1"
. "$repo\lib\Render.ps1"

function New-TestProject {
    param([string]$Tier)
    [pscustomobject]@{
        FolderName      = 'C--Test-Proj'
        RealPath        = 'C:\Test\Proj <x>'
        PathVerified    = $true
        Tier            = $Tier
        Stats           = [pscustomobject]@{ Count = 3; TotalMB = 1.5; LastActivity = Get-Date '2026-07-01' }
        Inventory       = [pscustomobject]@{ Skills = @('s1'); Agents = @([pscustomobject]@{Name='a1';Description='';Model='sonnet'}); Plugins = @() }
        Drift           = @([pscustomobject]@{ RelativePath = 'CLAUDE.md'; Verdict = 'modified'; LineDelta = 42 })
        DriftBaseline   = 'vs ai-os-template @ 2026-07-04'
        ClaudeMdHistory = @('2026-07-04 initial commit')
        MemoryDocs      = @([pscustomobject]@{ Name = 'map.md'; FullPath = 'C:\Test\Proj <x>\memory\map.md'; Content = '# Map' })
        TokenStats      = $null
        Errors          = @()
    }
}

Describe 'New-DriftHtml' {
    It 'renders verdict dots and the baseline' {
        $html = New-DriftHtml -Drift (New-TestProject 'AIOS').Drift -Baseline 'vs tpl @ x' -History @('2026-07-04 msg')
        $html | Should Match 'dot-modified'
        $html | Should Match 'CLAUDE\.md'
        $html | Should Match '\+42'
        $html | Should Match 'vs tpl @ x'
        $html | Should Match '2026-07-04 msg'
    }
    It 'renders a note when drift is null' {
        New-DriftHtml -Drift $null -Baseline '' -History @() | Should Match 'baseline unavailable'
    }
}

Describe 'New-MemoryHtml' {
    It 'renders markdown content and an obsidian link' {
        $html = New-MemoryHtml -MemoryDocs (New-TestProject 'AIOS').MemoryDocs
        $html | Should Match '<h2>Map</h2>'
        $html | Should Match 'obsidian://open\?path='
        $html | Should Match 'map\.md'
    }
}

Describe 'New-ProjectSection' {
    It 'renders an AIOS project as an open card with drift, memory and a v2 slot' {
        $html = New-ProjectSection -Project (New-TestProject 'AIOS')
        $html | Should Match '<details class="card aios" open>'
        $html | Should Match 'dot-modified'
        $html | Should Match 'tokens-slot'
    }
    It 'escapes paths in output' {
        $html = New-ProjectSection -Project (New-TestProject 'AIOS')
        $html | Should Match ([regex]::Escape('C:\Test\Proj &lt;x&gt;'))
    }
    It 'renders a Partial project without drift or memory sections' {
        $p = New-TestProject 'Partial'
        $html = New-ProjectSection -Project $p
        $html | Should Match 'class="card partial"'
        $html | Should Not Match 'tokens-slot'
        $html | Should Not Match 'obsidian://'
    }
    It 'renders collector errors as unavailable notes' {
        $p = New-TestProject 'AIOS'
        $p.Errors = @('drift: template clone not found')
        New-ProjectSection -Project $p | Should Match 'unavailable: drift: template clone not found'
    }
}

Describe 'New-DashboardHtml' {
    It 'produces a full standalone document with header stats' {
        $model = [pscustomobject]@{
            GeneratedAt     = '2026-07-04 14:32'
            Projects        = @((New-TestProject 'AIOS'), (New-TestProject 'Partial'), (New-TestProject 'Misc'))
            GlobalInventory = (New-TestProject 'AIOS').Inventory
            DegradedCount   = 0
        }
        $html = New-DashboardHtml -Model $model
        $html | Should Match '<!DOCTYPE html>'
        $html | Should Match '2026-07-04 14:32'
        $html | Should Match '3 projects'
        $html | Should Match '1 AI OS'
        $html | Should Match '<style>'
        $html | Should Not Match 'http://'
        $html | Should Not Match 'https://'
    }
    It 'shows a degraded count when collectors failed' {
        $model = [pscustomobject]@{
            GeneratedAt     = 'x'
            Projects        = @()
            GlobalInventory = [pscustomobject]@{ Skills=@(); Agents=@(); Plugins=@() }
            DegradedCount   = 2
        }
        New-DashboardHtml -Model $model | Should Match '2 sections degraded'
    }
}

function New-TestTokenStats {
    [pscustomobject]@{
        Models = @(
            [pscustomobject]@{ Model = 'claude-opus-4-8'; Label = 'opus-4-8'; In = [long]1000000; Out = [long]3000000; CacheR = [long]500000; CacheW = [long]200000; SharePct = 75; Cost = 80.0; Cost30d = 12.5 },
            [pscustomobject]@{ Model = 'claude-future-9'; Label = 'future-9'; In = [long]0; Out = [long]1000000; CacheR = [long]0; CacheW = [long]0; SharePct = 25; Cost = $null; Cost30d = $null }
        )
        TotalOut = [long]4000000; Out30d = [long]3000000
        TotalCost = 80.0; Cost30d = 12.5; HasUnknownModels = $true
        PricesStale = $false
    }
}

Describe 'New-TokenTableHtml' {
    It 'renders per-model rows with tokens, share and money' {
        $html = New-TokenTableHtml -TokenStats (New-TestTokenStats)
        $html | Should Match 'token-table'
        $html | Should Match 'opus-4-8'
        $html | Should Match '3\.0M'
        $html | Should Match '75%'
        $html | Should Match ([regex]::Escape('$80.00'))
    }
    It 'renders an em dash for unknown-model cost' {
        New-TokenTableHtml -TokenStats (New-TestTokenStats) | Should Match '&#8212;'
    }
    It 'renders a quiet placeholder for null stats' {
        New-TokenTableHtml -TokenStats $null | Should Match 'no token usage data'
    }
}

Describe 'New-UsagePanelHtml' {
    It 'renders tiles, share bar and footnote' {
        $html = New-UsagePanelHtml -TokenStats (New-TestTokenStats)
        $html | Should Match 'usage-panel'
        $html | Should Match '4\.0M'
        $html | Should Match 'share-seg'
        $html | Should Match 'width:75%'
        $html | Should Match 'actual billing depends on your plan'
    }
    It 'renders nothing for null stats' {
        New-UsagePanelHtml -TokenStats $null | Should Be ''
    }
    It 'appends a staleness hint to the footnote only when PricesStale is set' {
        New-UsagePanelHtml -TokenStats (New-TestTokenStats) | Should Not Match ([regex]::Escape('(prices may be stale)'))
        $stale = New-TestTokenStats
        $stale.PricesStale = $true
        New-UsagePanelHtml -TokenStats $stale | Should Match ([regex]::Escape('(prices may be stale)'))
    }
}

Describe 'New-ProjectSection with token stats' {
    It 'renders the token table in AIOS and Partial cards' {
        $p = New-TestProject 'AIOS'
        $p.TokenStats = New-TestTokenStats
        New-ProjectSection -Project $p | Should Match 'token-table'
        $p2 = New-TestProject 'Partial'
        $p2.TokenStats = New-TestTokenStats
        New-ProjectSection -Project $p2 | Should Match 'token-table'
    }
    It 'appends a compact cost to Misc rows' {
        $p = New-TestProject 'Misc'
        $p.TokenStats = New-TestTokenStats
        New-ProjectSection -Project $p | Should Match ([regex]::Escape('$80.00'))
    }
}

Describe 'New-DashboardHtml with global usage' {
    It 'renders the usage panel when GlobalTokenStats is set' {
        $model = [pscustomobject]@{
            GeneratedAt = 'x'; Projects = @()
            GlobalInventory = [pscustomobject]@{ Skills = @(); Agents = @(); Plugins = @() }
            DegradedCount = 0; GlobalTokenStats = (New-TestTokenStats)
        }
        New-DashboardHtml -Model $model | Should Match ([regex]::Escape('<div class="usage-panel"'))
    }
    It 'omits the panel when GlobalTokenStats is null' {
        $model = [pscustomobject]@{
            GeneratedAt = 'x'; Projects = @()
            GlobalInventory = [pscustomobject]@{ Skills = @(); Agents = @(); Plugins = @() }
            DegradedCount = 0; GlobalTokenStats = $null
        }
        New-DashboardHtml -Model $model | Should Not Match ([regex]::Escape('<div class="usage-panel"'))
    }
}

Describe 'New-MoneyHeaderHtml' {
    function New-TestMoney {
        [pscustomobject]@{
            Models = @([pscustomobject]@{ Model='claude-opus-4-8'; Label='opus-4-8'; Out=[long]3000000; SharePct=100; Cost=80.0; Cost30d=12.5 })
            TotalOut=[long]4000000; Out30d=[long]3000000; TotalCost=80.0; Cost30d=12.5
            HasUnknownModels=$false; PricesStale=$false
            RealSpend=0.0; RealSpend30d=0.0; ApiOut=[long]0; SubOut=[long]4000000
        }
    }
    function New-TestMoneyWithRealSpend {
        [pscustomobject]@{
            Models = @([pscustomobject]@{ Model='claude-opus-4-8'; Label='opus-4-8'; Out=[long]3000000; SharePct=100; Cost=100.0; Cost30d=12.5 })
            TotalOut=[long]4000000; Out30d=[long]3000000; TotalCost=100.0; Cost30d=12.5
            HasUnknownModels=$false; PricesStale=$false
            RealSpend=30.0; RealSpend30d=10.0; ApiOut=[long]1000000; SubOut=[long]3000000
        }
    }
    It 'shows real spend by default and the money segment' {
        $h = New-MoneyHeaderHtml -TokenStats (New-TestMoney)
        $h | Should Match 'money-header'
        $h | Should Match 'real API credits spent'
        $h | Should Match ([regex]::Escape('$0.00'))
    }
    It 'shows the token split and hypothetical worth in the hover popovers' {
        $h = New-MoneyHeaderHtml -TokenStats (New-TestMoney)
        $h | Should Match 'money-pop'
        $h | Should Match 'subscription'
        $h | Should Match ([regex]::Escape('$80.00'))   # hypothetical worth
    }
    It 'renders nothing for null stats' {
        New-MoneyHeaderHtml -TokenStats $null | Should Be ''
    }
    It 'shows value captured on subscription as worth minus real spend, not total cost' {
        $h = New-MoneyHeaderHtml -TokenStats (New-TestMoneyWithRealSpend)
        $h | Should Match ([regex]::Escape('$70.00'))   # 100 - 30 = value captured on subscription
        $h | Should Match ([regex]::Escape('$100.00'))  # hypothetical worth (TotalCost) unchanged
    }
}

Describe 'New-DashboardHtml tab shell' {
    $model = [pscustomobject]@{
        GeneratedAt='x'; Projects=@((New-TestProject 'AIOS')); GlobalInventory=(New-TestProject 'AIOS').Inventory
        DegradedCount=0; GlobalTokenStats=$null
    }
    $html = New-DashboardHtml -Model $model
    It 'renders a three-tab bar' {
        $html | Should Match 'class="tabs"'
        $html | Should Match 'data-tab="overview"'
        $html | Should Match 'data-tab="explore"'
        $html | Should Match 'data-tab="research"'
    }
    It 'wraps the v2 dashboard content in the Overview pane' {
        $html | Should Match ([regex]::Escape('id="tab-overview"'))
        # a known v2 marker still present, now inside Overview
        $html | Should Match 'AI OS projects'
    }
    It 'includes placeholder Explore and Research panes and the switch script' {
        $html | Should Match ([regex]::Escape('id="tab-explore"'))
        $html | Should Match ([regex]::Escape('id="tab-research"'))
        $html | Should Match 'coming in v3b'
        $html | Should Match 'data-tab'
    }
}
