$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Markdown.ps1"
. "$repo\lib\Tokens.ps1"
. "$repo\lib\Render.ps1"
. "$repo\lib\Brain.ps1"
. "$repo\lib\BrainFonts.ps1"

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
    It 'labels hypothetical worth plainly when every model is priced' {
        $h = New-MoneyHeaderHtml -TokenStats (New-TestMoney)   # HasUnknownModels = $false
        $h | Should Match ([regex]::Escape('all @ API rates'))
        $h | Should Not Match 'known models'
    }
    It 'qualifies the hypothetical-worth label when unknown models are present' {
        $stats = New-TestMoney
        $stats.HasUnknownModels = $true
        $h = New-MoneyHeaderHtml -TokenStats $stats
        # TotalCost excludes unpriced models, so "all @ API rates" would overstate.
        $h | Should Match ([regex]::Escape('all known models @ API rates'))
    }
    It 'splits the token popover bar by subscription vs API percentages' {
        # SubOut=3M / ApiOut=1M of 4M total -> subPct=75, apiPct=100-75=25.
        $h = New-MoneyHeaderHtml -TokenStats (New-TestMoneyWithRealSpend)
        $h | Should Match ([regex]::Escape('width:75%'))
        $h | Should Match ([regex]::Escape('width:25%'))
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
    It 'includes the Explore pane and a setup-note Research pane and the switch script' {
        $html | Should Match ([regex]::Escape('id="tab-explore"'))
        $html | Should Match ([regex]::Escape('id="tab-research"'))
        $html | Should Match 'connect your vault'
        $html | Should Match 'data-tab'
    }
    It 'includes the additive Universe tab, pane, and engine' {
        $html | Should Match 'data-tab="universe"'
        $html | Should Match ([regex]::Escape('id="tab-universe"'))
        $html | Should Match 'univStage'
    }
    It 'leaves the base tabs intact (additive, not a replacement)' {
        $html | Should Match 'data-tab="overview"'
        $html | Should Match 'data-tab="explore"'
        $html | Should Match 'data-tab="research"'
    }
}

Describe 'New-ObjectIndexJson' {
    $model = [pscustomobject]@{
        Projects = @(
            [pscustomobject]@{ FolderName='C--proj'; RealPath='C:\proj'; Tier='AIOS'; PathVerified=$true
                Stats=[pscustomobject]@{ Count=2; TotalMB=1.5; LastActivity=(Get-Date '2026-07-01') }
                Drift=@([pscustomobject]@{ RelativePath='CLAUDE.md'; Verdict='modified'; LineDelta=42 })
                MemoryDocs=@([pscustomobject]@{ Name='system_map.md' })
                Inventory=[pscustomobject]@{ Skills=@(); Agents=@([pscustomobject]@{Name='executor';Model='sonnet'}); Plugins=@() }
                TokenStats=[pscustomobject]@{ Models=@([pscustomobject]@{ Model='claude-opus-4-8'; Label='opus-4-8'; Out=[long]1200000; Cost=95.0 }) } }
        )
        GlobalInventory = [pscustomobject]@{ Skills=@('council-loop'); Agents=@([pscustomobject]@{Name='code-reviewer';Model=''}); Plugins=@('superpowers-marketplace') }
    }
    $json = New-ObjectIndexJson -Model $model
    It 'emits valid JSON with the expected shape' {
        $o = $json | ConvertFrom-Json
        $o.tiers[0].projects[0].name | Should Be 'proj'
        $o.tiers[0].projects[0].drift[0][0] | Should Be 'CLAUDE.md'
        $o.tiers[0].projects[0].memory[0] | Should Be 'system_map.md'
        $o.tiers[0].projects[0].usage[0][0] | Should Be 'claude-opus-4-8'
        $o.global.skills[0] | Should Be 'council-loop'
    }
    It 'neutralizes </script> breakout' {
        $m2 = [pscustomobject]@{ Projects=@([pscustomobject]@{ FolderName='x'; RealPath='C:\a</script><b>'; Tier='Misc'; PathVerified=$true; Stats=$null; Drift=$null; MemoryDocs=@(); Inventory=$null; TokenStats=$null }); GlobalInventory=[pscustomobject]@{Skills=@();Agents=@();Plugins=@()} }
        $j = New-ObjectIndexJson -Model $m2
        $j | Should Not Match '</script>'
        ($j | Should Match ([regex]::Escape('<\/script')))
        # Direct security-invariant guard: the emitted JSON must never contain a
        # literal '</' -- the sequence that would break out of a <script> block.
        # (The '<\/script' assertion above is what pins the replace mechanism:
        # delete the replace and that literal disappears, failing that line.)
        $j | Should Not Match ([regex]::Escape('</'))
    }
}

Describe 'Explore tab Logical + palette emission' {
    $model = [pscustomobject]@{
        GeneratedAt='x'; Projects=@((New-TestProject 'AIOS')); GlobalInventory=(New-TestProject 'AIOS').Inventory
        DegradedCount=0; GlobalTokenStats=$null
    }
    $html = New-DashboardHtml -Model $model
    It 'embeds the object-index JSON script' {
        $html | Should Match ([regex]::Escape('id="ai-os-index"'))
        $html | Should Match ([regex]::Escape('type="application/json"'))
    }
    It 'emits the Explore tree, detail, search, and sub-toggle' {
        $html | Should Match ([regex]::Escape('id="tree"'))
        $html | Should Match ([regex]::Escape('id="exp-detail"'))
        $html | Should Match 'exp-search'
        $html | Should Match 'data-sub="logical"'
        $html | Should Match 'data-sub="abstract"'
    }
    It 'wires Ctrl-F to the palette with preventDefault, not Ctrl-K' {
        $html | Should Match "key.toLowerCase\(\)==='f'"
        $html | Should Match 'preventDefault'
        $html | Should Not Match "key.toLowerCase\(\)==='k'"
    }
    It 'keeps the Explore placeholder gone and Overview intact' {
        $html | Should Not Match 'coming in v3b'
        $html | Should Match ([regex]::Escape('id="tab-overview"'))
        $html | Should Match 'AI OS projects'
    }
    It 'colors drift-verdict dots in the Explore CSS' {
        $html | Should Match ([regex]::Escape('.d-modified{background:var(--yellow)'))
    }
    It 'seeds the tree from a real project id, not the mockup placeholder' {
        $html | Should Match ([regex]::Escape("open.add('p:'+_p0.id)"))
        $html | Should Not Match ([regex]::Escape('p:aios-dash'))
    }
}

Describe 'Explore tab Abstract emission' {
    $model = [pscustomobject]@{
        GeneratedAt='x'; Projects=@((New-TestProject 'AIOS')); GlobalInventory=(New-TestProject 'AIOS').Inventory
        DegradedCount=0; GlobalTokenStats=$null
    }
    $html = New-DashboardHtml -Model $model
    It 'emits the canvas and the universe script' {
        $html | Should Match ([regex]::Escape('id="uni"'))
        $html | Should Match 'getContext'
        $html | Should Match 'requestAnimationFrame'
    }
    It 'stays self-contained (no external assets)' {
        $html | Should Not Match 'http://'
        $html | Should Not Match 'https://'
        $html | Should Not Match ([regex]::Escape('<script src'))
        $html | Should Not Match ([regex]::Escape('<link'))
    }
}

Describe 'Explore JS injection guards (regression)' {
    # Locks in the v3b final-review security fix: dynamic values must be escaped
    # before they reach innerHTML / an onclick JS-string. If a future edit drops
    # escKey()/esc() from these sites, these emission assertions fail. Runtime
    # behavior is proved separately by the adversarial headless-Chrome XSS test.
    $js = Get-ExploreJs
    It 'defines escKey and applies it to onclick keys' {
        $js | Should Match 'function escKey'
        $js | Should Match ([regex]::Escape('escKey(it[0])'))
        $js | Should Match ([regex]::Escape('escKey(k)'))
        $js | Should Match ([regex]::Escape("escKey('d:'+p.id+':'+d[0])"))
        $js | Should Match ([regex]::Escape("escKey('gs:'+s)"))
        $js | Should Match ([regex]::Escape("escKey('ga:'+a)"))
    }
    It 'escapes global-inventory names before innerHTML display' {
        $js | Should Match ([regex]::Escape('esc(s)'))
        $js | Should Match ([regex]::Escape('esc(a)'))
    }
}

Describe 'New-ResearchPane' {
    function New-TestResearch {
        [pscustomobject]@{
            Available = $true; VaultPath = 'C:\vault'; Reason = ''
            Notes = @([pscustomobject]@{
                Code='2026-07-01-ABC'; Title='sebastian | Ai & Income'; Uploader='sebastian'; Platform='instagram'
                SourceUrl='https://www.instagram.com/reel/ABC/'; Date='2026-07-01'; CapturedAt='x'; Status='done'
                Caption='Cool tool'; Transcript='transcript text'
                Analysis=[pscustomobject]@{ WhatItIs='a framework'; WhyItMatters='matters'; HowItHelps='helps the dashboard'; NextStep='prototype it' }
                Raw='# body' })
            Masterminds = @()
            Briefs = @()
        }
    }
    It 'renders a note card with status, source link and featured analysis' {
        $h = New-ResearchPane -Research (New-TestResearch)
        $h | Should Match ([regex]::Escape('research-note'))
        $h | Should Match 'helps the dashboard'
        $h | Should Match 'prototype it'
        $h | Should Match ([regex]::Escape('href="https://www.instagram.com/reel/ABC/"'))
        $h | Should Match ([regex]::Escape('rstatus done'))
    }
    It 'renders the next-steps strip from done notes' {
        New-ResearchPane -Research (New-TestResearch) | Should Match ([regex]::Escape('Next steps across your research'))
    }
    It 'escapes HTML in note fields (no raw injection)' {
        $r = New-TestResearch; $r.Notes[0].Uploader = '<img src=x onerror=alert(1)>'
        $h = New-ResearchPane -Research $r
        $h | Should Not Match ([regex]::Escape('<img src=x onerror=alert(1)>'))
        $h | Should Match ([regex]::Escape('&lt;img'))
    }
    It 'neutralizes an entity-obfuscated javascript scheme in the source link' {
        $r = New-TestResearch; $r.Notes[0].SourceUrl = 'java&#115;cript:alert(document.domain)'
        $h = New-ResearchPane -Research $r
        $h | Should Not Match ([regex]::Escape('java&#115;cript:'))
        $h | Should Match ([regex]::Escape('java&amp;#115;cript'))
    }
    It 'rejects a plain javascript source url (no link emitted)' {
        $r = New-TestResearch; $r.Notes[0].SourceUrl = 'javascript:alert(1)'
        (New-ResearchPane -Research $r) | Should Not Match ([regex]::Escape('href="javascript:'))
    }
    It 'shows a setup note when the vault is unavailable' {
        $h = New-ResearchPane -Research ([pscustomobject]@{ Available=$false; VaultPath='C:\v'; Reason='vault path not found'; Notes=@(); Masterminds=@() })
        $h | Should Match 'connect your vault'
    }
    It 'pins the latest daily brief above the notes, older briefs collapsed' {
        $r = New-TestResearch
        $r | Add-Member -NotePropertyName Briefs -NotePropertyValue @(
            [pscustomobject]@{ Name='2026-07-06-brief'; Date='2026-07-06'; Title='Daily Brief - 2026-07-06'; Raw="# Daily Brief - 2026-07-06`n`n## Today's signal`n- NEWEST headline" },
            [pscustomobject]@{ Name='2026-07-05-brief'; Date='2026-07-05'; Title='Daily Brief - 2026-07-05'; Raw="# Daily Brief - 2026-07-05`n`n## Today's signal`n- older headline" }
        ) -Force
        $h = New-ResearchPane -Research $r
        $h | Should Match ([regex]::Escape('daily-brief'))
        $h | Should Match 'NEWEST headline'
        $h | Should Match ([regex]::Escape('Past briefs (1)'))
        ($h.IndexOf('NEWEST headline')) | Should BeLessThan ($h.IndexOf('helps the dashboard'))  # brief precedes notes
    }
    It 'escapes HTML in a hostile brief body (no raw injection)' {
        $r = New-TestResearch
        $r | Add-Member -NotePropertyName Briefs -NotePropertyValue @(
            [pscustomobject]@{ Name='2026-07-06-brief'; Date='2026-07-06'; Title='x'; Raw="# Daily Brief`n`n<img src=x onerror=alert(1)>" }
        ) -Force
        $h = New-ResearchPane -Research $r
        $h | Should Not Match ([regex]::Escape('<img src=x onerror=alert(1)>'))
        $h | Should Match ([regex]::Escape('&lt;img'))
    }
}

Describe 'New-DashboardHtml research tab' {
    $model = [pscustomobject]@{
        GeneratedAt='x'; Projects=@((New-TestProject 'AIOS')); GlobalInventory=(New-TestProject 'AIOS').Inventory
        DegradedCount=0; GlobalTokenStats=$null
        Research=[pscustomobject]@{ Available=$false; VaultPath='C:\v'; Reason='vault path not found'; Notes=@(); Masterminds=@() }
    }
    $html = New-DashboardHtml -Model $model
    It 'fills the research pane (placeholder gone) and keeps Overview/Explore' {
        $html | Should Not Match ([regex]::Escape('Research &#8212; coming later.'))
        $html | Should Match ([regex]::Escape('id="tab-research"'))
        $html | Should Match ([regex]::Escape('id="tab-overview"'))
        $html | Should Match ([regex]::Escape('id="ai-os-index"'))
    }
}

Describe 'Universe pane emits the real brain model + fonts' {
    $model = [pscustomobject]@{
        GeneratedAt='x'; Projects=@((New-TestProject 'AIOS')); GlobalInventory=(New-TestProject 'AIOS').Inventory
        DegradedCount=0; GlobalTokenStats=$null
    }
    $html = New-DashboardHtml -Model $model
    It 'embeds the brain model JSON and the spine' {
        $html | Should Match ([regex]::Escape('id="univ-brain"'))
        $html | Should Match ([regex]::Escape('type="application/json"'))
        $html | Should Match '"cls":"spine"'
        $html | Should Match ([regex]::Escape('spine:manifest'))
    }
    It 'embeds the fonts' { $html | Should Match '@font-face' }
    It 'keeps the base tabs intact' { $html | Should Match 'data-tab="overview"' }
    It 'never lets the brain JSON break out of its script tag' {
        $brainScript = [regex]::Match($html, '<script type="application/json" id="univ-brain">(.*?)</script>', 'Singleline').Groups[1].Value
        $brainScript | Should Not Match ([regex]::Escape('</'))
    }
}

Describe 'Get-TokenBuckets' {
    $Days = @{
        '2026-06-10' = @{ 'claude-opus-4-8' = @{ Out = [long]300000 }; 'claude-sonnet-5' = @{ Out = [long]100000 } }
        '2026-07-05' = @{ 'claude-opus-4-8' = @{ Out = [long]500000 }; 'claude-fable-5' = @{ Out = [long]500000 } }
    }
    $b = Get-TokenBuckets -Days $Days -Minutes @{} -Now ([datetime]'2026-07-06')
    It 'orders models by all-time output and colours them' {
        $b.models[0].model | Should Be 'claude-opus-4-8'
        $b.models[0].color | Should Be '#e0af68'
    }
    It 'produces all six granularity frames in order' {
        (@($b.frames) | ForEach-Object { $_.id }) -join ',' | Should Be 'alltime,monthly,weekly,daily,hourly,minute'
    }
    It 'renders all-time as a single bar summing every model' {
        @($b.frames[0].bars).Count | Should Be 1
        $b.frames[0].bars[0].total | Should Be 1400000
    }
    It 'buckets months with per-model shares that sum to 100' {
        $jul = @($b.frames[1].bars | Where-Object { $_.label -eq 'Jul 2026' })[0]
        $jul.total | Should Be 1000000
        ($jul.segs | Measure-Object -Property pct -Sum).Sum | Should Be 100
    }
    It 'leaves hourly/minute empty without minute data' {
        @((@($b.frames | Where-Object { $_.id -eq 'hourly' })[0]).bars).Count | Should Be 0
    }
}

Describe 'New-UsageTimeframesHtml' {
    $Days = @{ '2026-07-05' = @{ 'claude-opus-4-8' = @{ Out = [long]500000 }; 'claude-fable-5' = @{ Out = [long]500000 } } }
    $b = Get-TokenBuckets -Days $Days -Minutes @{} -Now ([datetime]'2026-07-06')
    $html = New-UsageTimeframesHtml -Buckets $b
    It 'renders the toggle, a tab per frame, legend and coloured segments' {
        $html | Should Match 'Usage over time'
        $html | Should Match 'uf-toggle'
        $html | Should Match 'data-frame="alltime"'
        $html | Should Match 'data-frame="minute"'
        $html | Should Match 'uf-seg'
        $html | Should Match ([regex]::Escape('background:#e0af68'))
    }
    It 'returns an empty string for null buckets' {
        New-UsageTimeframesHtml -Buckets $null | Should Be ''
    }
}

Describe 'New-DashboardHtml usage-over-time section' {
    It 'includes the usage-over-time chart when UsageTimeframes is present' {
        $days = @{ '2026-07-05' = @{ 'claude-opus-4-8' = @{ Out = [long]500000 } } }
        $model = [pscustomobject]@{
            GeneratedAt = 'x'; Projects = @(); GlobalInventory = [pscustomobject]@{ Skills=@(); Agents=@(); Plugins=@() }
            DegradedCount = 0; GlobalTokenStats = (New-TestTokenStats)
            UsageTimeframes = (Get-TokenBuckets -Days $days -Minutes @{} -Now ([datetime]'2026-07-06'))
        }
        New-DashboardHtml -Model $model | Should Match 'id="usage-frames"'
    }
}
