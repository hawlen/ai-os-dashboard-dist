$here = Split-Path -Parent $MyInvocation.MyCommand.Path
. "$here\..\lib\Brain.ps1"
. "$here\..\lib\BrainFonts.ps1"

Describe 'Get-MemoryEntries' {
    It 'extracts dated entries and ignores the format header' {
        $c = "# Decision Log`n## Format`n``````" + "`n## [YYYY-MM-DD] Task`n``````" + "`n---`n## [2026-07-04] First real`n- x`n## [2026-07-05] Second real`n- y"
        $e = @(Get-MemoryEntries -LogName 'decision' -Content $c)
        $e.Count | Should Be 2
        $e[0].date | Should Be '2026-07-04'
        $e[0].title | Should Be 'First real'
        $e[0].log | Should Be 'decision'
    }
    It 'returns empty array for a log with no dated entries' {
        (@(Get-MemoryEntries -LogName 'bug' -Content "# Bug Log`n## Format")).Count | Should Be 0
    }
}

Describe 'Get-BrainSpine' {
    $s = Get-BrainSpine
    It 'has the six canonical organs in order with the keystone at the base' {
        ($s.nodes | ForEach-Object { $_.kind }) -join ',' |
            Should Be 'manifest,config,engine,hook,memory-schema,constitution'
        $s.nodes[0].kind | Should Be 'manifest'
        $s.nodes[0].color | Should Be '#e0af68'   # keystone amber
        ($s.nodes | Where-Object { -not $_.fixed }).Count | Should Be 0
    }
    It 'places organs on the central axis (x=z=0), manifest at the base (min y)' {
        ($s.nodes | Where-Object { $_.pos[0] -ne 0 -or $_.pos[2] -ne 0 }).Count | Should Be 0
        $ys = $s.nodes | ForEach-Object { $_.pos[1] }
        ($ys | Measure-Object -Minimum).Minimum | Should Be $s.nodes[0].pos[1]
    }
    It 'chains organs with axis edges' {
        ($s.edges | Where-Object { $_.type -ne 'axis' }).Count | Should Be 0
        $s.edges.Count | Should Be 5
    }
}

function New-MockInstance {
    param([int]$MemN=2, [string[]]$Skills=@('council-loop'), [int]$Projects=1)
    $logs = "# Decision Log"
    for ($i=0; $i -lt $MemN; $i++) { $logs += "`n## [2026-07-0$($i+1)] entry $i`n- x" }
    $projList = @()
    for ($p=0; $p -lt $Projects; $p++) {
        $projList += [pscustomobject]@{ FolderName="C--proj$p"; Tier='AIOS'
            Inventory=[pscustomobject]@{ Skills=@(); Agents=@(); Plugins=@() }
            MemoryDocs=@([pscustomobject]@{ Name='decision_log.md'; Content=$logs })
            Drift=@() }
    }
    [pscustomobject]@{
        GlobalInventory=[pscustomobject]@{ Skills=$Skills; Agents=@(); Plugins=@() }
        Projects=$projList
    }
}

Describe 'Get-BrainGrowth' {
    It 'produces one memory node per entry, one capability per skill, one node per project' {
        $g = Get-BrainGrowth -Instance (New-MockInstance -MemN 3 -Skills @('a','b') -Projects 2)
        (@($g.nodes | Where-Object { $_.kind -eq 'memory' })).Count | Should Be 6   # 3 entries x 2 projects
        (@($g.nodes | Where-Object { $_.kind -eq 'capability' })).Count | Should Be 2
        (@($g.nodes | Where-Object { $_.kind -eq 'project' })).Count | Should Be 2
    }
    It 'attaches memory to memory-schema and projects to manifest' {
        $g = Get-BrainGrowth -Instance (New-MockInstance)
        $memEdge = $g.edges | Where-Object { $_.type -eq 'attach' -and $_.b -like 'mem:*' } | Select-Object -First 1
        $memEdge.a | Should Be 'spine:memory-schema'
        $projEdge = $g.edges | Where-Object { $_.type -eq 'attach' -and $_.b -like 'proj:*' } | Select-Object -First 1
        $projEdge.a | Should Be 'spine:manifest'
    }
    It 'is empty when the instance is empty' {
        $empty = [pscustomobject]@{ GlobalInventory=[pscustomobject]@{Skills=@();Agents=@();Plugins=@()}; Projects=@() }
        (@(Get-BrainGrowth -Instance $empty).nodes).Count | Should Be 0
    }
}

Describe 'Get-BrainCommons' {
    It 'adds an origin node and a lineage edge only for from-commons growth' {
        $growth = @(
            @{ id='cap:0'; prov='from-commons'; origin=$null },
            @{ id='mem:0'; prov='local';        origin=$null }
        )
        $c = Get-BrainCommons -GrowthNodes $growth
        (@($c.nodes | Where-Object { $_.id -eq 'commons:origin' })).Count | Should Be 1
        (@($c.edges | Where-Object { $_.type -eq 'lineage' })).Count | Should Be 1
        $c.edges[0].a | Should Be 'cap:0'
        $c.edges[0].b | Should Be 'commons:origin'
        $growth[0].origin | Should Be 'commons:origin'   # mutated in place
        $growth[1].origin | Should Be $null
    }
}

Describe 'Get-BrainModel spine invariance' {
    $a = Get-BrainModel -Instance (New-MockInstance -MemN 2 -Skills @('a') -Projects 1)
    $b = Get-BrainModel -Instance (New-MockInstance -MemN 9 -Skills @('a','b','c') -Projects 3)
    It 'renders an identical spine for two different instances' {
        $spineA = @($a.nodes | Where-Object { $_.cls -eq 'spine' })
        $spineB = @($b.nodes | Where-Object { $_.cls -eq 'spine' })
        ($spineA | ForEach-Object { $_.id }) -join ',' |
            Should Be (($spineB | ForEach-Object { $_.id }) -join ',')
        # positions byte-identical
        ($spineA | ForEach-Object { "$($_.id):$($_.pos -join '/')" }) -join '|' |
            Should Be (($spineB | ForEach-Object { "$($_.id):$($_.pos -join '/')" }) -join '|')
    }
    It 'renders different growth for two different instances' {
        $growthA = @($a.nodes | Where-Object { $_.cls -eq 'growth' }).Count
        $growthB = @($b.nodes | Where-Object { $_.cls -eq 'growth' }).Count
        $growthA | Should Not Be $growthB
    }
    It 'gives each project node a nested one-level sub-brain with its own spine' {
        $proj = $a.nodes | Where-Object { $_.kind -eq 'project' } | Select-Object -First 1
        @($proj.children.nodes | Where-Object { $_.cls -eq 'spine' }).Count | Should Be 6
        # recursion is bounded: the sub-brain's own project nodes are not further nested
        $subProj = $proj.children.nodes | Where-Object { $_.kind -eq 'project' } | Select-Object -First 1
        if ($subProj) { $subProj.children | Should Be $null }
    }
}

Describe 'Get-BrainFontCss' {
    $css = Get-BrainFontCss
    It 'embeds four base64 woff2 faces for the two families' {
        ([regex]::Matches($css, '@font-face')).Count | Should Be 4
        $css | Should Match 'font-family:\s*.Archivo.'
        $css | Should Match 'font-family:\s*.JetBrains Mono.'
        ([regex]::Matches($css, 'data:font/woff2;base64,')).Count | Should Be 4
    }
    It 'scopes its utility classes to the universe tab' {
        $css | Should Match '#tab-universe'
    }
}
