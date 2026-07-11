# lib/Brain.ps1  (create file)
function Get-MemoryEntries {
    param([string]$LogName, [string]$Content)
    $out = New-Object System.Collections.ArrayList
    if ([string]::IsNullOrEmpty($Content)) { return @() }
    $i = 0
    foreach ($line in ($Content -split "`n")) {
        $m = [regex]::Match($line, '^##\s+\[(\d{4}-\d{2}-\d{2})\]\s+(.+?)\s*$')
        if ($m.Success) {
            [void]$out.Add(@{ log = $LogName; date = $m.Groups[1].Value; title = $m.Groups[2].Value.Trim(); index = $i })
            $i++
        }
    }
    return @($out.ToArray())
}

function Get-BrainSpine {
    # Canonical, ordered, base -> top. Coordinates are a pure function of this
    # list: deterministic, identical in every instance. Never force-laid.
    $organs = @(
        @{ kind='manifest';      label='Manifest / version'; color='#e0af68' },
        @{ kind='config';        label='Config';             color='#6b7280' },
        @{ kind='engine';        label='Workflow engine';    color='#6b7280' },
        @{ kind='hook';          label='Session hook';       color='#6b7280' },
        @{ kind='memory-schema'; label='Memory schema';      color='#6b7280' },
        @{ kind='constitution';  label='Constitution';       color='#6b7280' }
    )
    $nodes = New-Object System.Collections.ArrayList
    $edges = New-Object System.Collections.ArrayList
    $n = $organs.Count
    $spacing = 90
    $base = -1 * (($n - 1) * $spacing) / 2   # manifest at min y (base/root)
    for ($i = 0; $i -lt $n; $i++) {
        $o = $organs[$i]
        [void]$nodes.Add(@{
            id="spine:$($o.kind)"; cls='spine'; kind=$o.kind; label=$o.label; sub='';
            pos=@(0, ($base + $i * $spacing), 0); fixed=$true; color=$o.color;
            bind=@{}; prov=$null; origin=$null; count=$null; children=$null
        })
        if ($i -gt 0) { [void]$edges.Add(@{ a="spine:$($organs[$i-1].kind)"; b="spine:$($o.kind)"; type='axis' }) }
    }
    return @{ nodes = @($nodes.ToArray()); edges = @($edges.ToArray()) }
}

function Get-BrainGrowth {
    param($Instance)
    $nodes = New-Object System.Collections.ArrayList
    $edges = New-Object System.Collections.ArrayList
    $aios = @(); if ($Instance.Projects) { $aios = @($Instance.Projects | Where-Object { $_.Tier -eq 'AIOS' }) }

    # memory: one node per dated entry, aggregated across AIOS projects' logs
    $mi = 0
    foreach ($proj in $aios) {
        foreach ($doc in @($proj.MemoryDocs)) {
            $logName = ($doc.Name -replace '_log\.md$','' -replace '\.md$','')
            foreach ($e in @(Get-MemoryEntries -LogName $logName -Content $doc.Content)) {
                $id = "mem:$mi"; $mi++
                [void]$nodes.Add(@{ id=$id; cls='growth'; kind='memory'; label=$e.title;
                    sub="$($e.log) $($e.date)"; pos=@(0,0,0); fixed=$false; color='#4ecb8d';
                    bind=@{ file=$doc.Name; entry=$e.date }; prov='local'; origin=$null; count=$null; children=$null })
                [void]$edges.Add(@{ a='spine:memory-schema'; b=$id; type='attach' })
            }
        }
    }
    # capabilities: one node per global skill/agent/plugin; from-commons (machine layer)
    $ci = 0
    $gi = $Instance.GlobalInventory
    $caps = @()
    foreach ($s in @($gi.Skills))  { $caps += @{ label=$s; sub='skill' } }
    foreach ($a in @($gi.Agents))  { $nm = if ($a -is [string]) { $a } else { $a.Name }; $caps += @{ label=$nm; sub='agent' } }
    foreach ($p in @($gi.Plugins)) { $caps += @{ label=$p; sub='plugin' } }
    foreach ($c in $caps) {
        $id = "cap:$ci"; $ci++
        $attach = if ($c.sub -eq 'plugin') { 'spine:engine' } else { 'spine:config' }
        [void]$nodes.Add(@{ id=$id; cls='growth'; kind='capability'; label=$c.label; sub=$c.sub;
            pos=@(0,0,0); fixed=$false; color='#5aa0ff'; bind=@{ }; prov='from-commons';
            origin=$null; count=$null; children=$null })
        [void]$edges.Add(@{ a=$attach; b=$id; type='attach' })
    }
    # projects: one node per AIOS project; children filled by Get-BrainModel
    $pi = 0
    foreach ($proj in $aios) {
        $id = "proj:$pi"; $pi++
        $prov = 'from-commons'
        if ($proj.Drift) { $mod = @($proj.Drift | Where-Object { $_.Verdict -ne 'same' }); if ($mod.Count -gt 0) { $prov = 'local' } }
        [void]$nodes.Add(@{ id=$id; cls='growth'; kind='project'; label=$proj.FolderName; sub='project';
            pos=@(0,0,0); fixed=$false; color='#b98cff'; bind=@{ repo=$proj.FolderName }; prov=$prov;
            origin=$null; count=$null; children=$proj })   # raw project stashed; Get-BrainModel replaces with sub-model
        [void]$edges.Add(@{ a='spine:manifest'; b=$id; type='attach' })
    }
    return @{ nodes=@($nodes.ToArray()); edges=@($edges.ToArray()) }
}

function Get-BrainCommons {
    param($GrowthNodes)
    $nodes = @( @{ id='commons:origin'; cls='commons'; kind='origin'; label='The Commons';
        sub='shared origin'; pos=@(0,0,-600); fixed=$true; color='#c9a24a';
        bind=@{ repo='hawlen/ai-os-template' }; prov=$null; origin=$null; count=$null; children=$null } )
    $edges = New-Object System.Collections.ArrayList
    foreach ($g in @($GrowthNodes)) {
        if ($g.prov -eq 'from-commons') {
            $g.origin = 'commons:origin'
            [void]$edges.Add(@{ a=$g.id; b='commons:origin'; type='lineage' })
        }
    }
    return @{ nodes=$nodes; edges=@($edges.ToArray()) }
}

function Get-BrainModel {
    param($Instance, [int]$Depth = 0)
    $spine  = Get-BrainSpine
    $growth = Get-BrainGrowth -Instance $Instance
    $commons = Get-BrainCommons -GrowthNodes $growth.nodes   # mutates growth nodes' origin
    foreach ($node in $growth.nodes) {
        if ($node.kind -eq 'project') {
            $proj = $node.children
            if ($Depth -lt 1 -and $null -ne $proj) {
                # a project is its own instance: its inventory + its memory, machine caps inherited
                $subInstance = [pscustomobject]@{
                    GlobalInventory = $Instance.GlobalInventory
                    Projects = @([pscustomobject]@{ FolderName=$proj.FolderName; Tier='AIOS';
                        Inventory=$proj.Inventory; MemoryDocs=$proj.MemoryDocs; Drift=$proj.Drift })
                }
                $node.children = Get-BrainModel -Instance $subInstance -Depth 1
            } else {
                $node.children = $null
            }
        }
    }
    $nodes = @($spine.nodes) + @($growth.nodes) + @($commons.nodes)
    $edges = @($spine.edges) + @($growth.edges) + @($commons.edges)
    return @{ nodes = $nodes; edges = $edges }
}
