# HTML rendering -- mission-control style. All dynamic text goes through
# Get-HtmlEscaped (lib/Markdown.ps1 must be dot-sourced first).

function Get-DashboardCss {
    return @'
:root { --bg:#151a23; --card:#1c2331; --card2:#181f2b; --line:#2a3245;
  --text:#d5dbe5; --dim:#8892a6; --faint:#565f89; --white:#ffffff;
  --blue:#7aa2f7; --green:#9ece6a; --yellow:#e0af68; --red:#f7768e; --purple:#bb9af7; }
* { box-sizing:border-box; }
body { background:var(--bg); color:var(--text); margin:0; padding:24px;
  font:14px/1.55 'Segoe UI',system-ui,sans-serif; max-width:1000px; margin:0 auto; }
h1 { color:var(--white); font-size:22px; margin:0; }
h1 .accent { color:var(--blue); }
header { display:flex; justify-content:space-between; align-items:baseline;
  flex-wrap:wrap; margin-bottom:20px; }
header .meta { color:var(--faint); font-size:12px; }
.mono, code, pre { font-family:Consolas,monospace; }
.card { background:var(--card); border-radius:10px; padding:14px 16px;
  margin-bottom:10px; border-left:3px solid var(--line); }
.card.aios { border-left-color:var(--blue); }
.card.partial { background:var(--card2); }
.card.misc { background:var(--card2); border-left-color:var(--line); }
details.card > summary { cursor:pointer; list-style:none; }
details.card > summary::-webkit-details-marker { display:none; }
.badge { border-radius:4px; padding:1px 7px; font-size:11px; font-weight:600;
  margin-left:6px; }
.badge.aios { background:var(--blue); color:#0f1420; }
.badge.partial { background:var(--line); color:var(--dim); }
.badge.misc { background:var(--line); color:var(--faint); }
.badge.warn { background:var(--yellow); color:#0f1420; }
.path { color:var(--dim); font-size:12px; }
.dim { color:var(--dim); } .faint { color:var(--faint); }
.dot { display:inline-block; width:8px; height:8px; border-radius:50%;
  margin-right:6px; }
.dot-same { background:var(--green); } .dot-modified { background:var(--yellow); }
.dot-added { background:var(--blue); } .dot-missing { background:var(--red); }
.section-title { color:var(--faint); font-size:11px; text-transform:uppercase;
  letter-spacing:.08em; margin:14px 0 6px; }
.chip { display:inline-block; background:var(--line); color:var(--text);
  border-radius:4px; padding:1px 8px; font-size:12px; margin:2px 4px 2px 0; }
.drift-row { font-size:13px; margin:2px 0; }
.memory-doc { background:var(--card2); border-radius:8px; padding:8px 12px;
  margin:6px 0; }
.memory-doc pre { background:#10151d; padding:8px; border-radius:6px;
  overflow-x:auto; }
.memory-doc a { color:var(--blue); }
a { color:var(--blue); text-decoration:none; }
.error-note { color:var(--red); font-size:12px; }
.tokens-slot { border:1px dashed var(--line); border-radius:8px; padding:8px 12px;
  margin-top:10px; color:var(--faint); font-size:12px; }
.usage-panel { display:flex; gap:10px; margin-bottom:6px; flex-wrap:wrap; }
.usage-tile { background:var(--card); border-radius:10px; padding:10px 14px; }
.usage-tile .big { font-size:18px; font-weight:600; color:var(--white); }
.usage-tile .big.money { color:var(--green); font-size:14px; }
.usage-tile .small { color:var(--faint); font-size:11px; }
.usage-share { flex:1; min-width:220px; }
.share-bar { background:#10151d; border-radius:4px; height:8px; overflow:hidden; display:flex; margin-bottom:6px; }
.share-seg { height:8px; }
.legend-item { margin-right:10px; white-space:nowrap; }
.usage-note { color:var(--faint); font-size:11px; margin-bottom:16px; }
.token-table { width:100%; border-collapse:collapse; font-family:Consolas,monospace; font-size:12px; margin-top:4px; }
.token-table th { color:var(--faint); font-weight:normal; text-align:right; padding:1px 6px; }
.token-table th:first-child, .token-table td:first-child { text-align:left; }
.token-table td { text-align:right; padding:1px 6px; color:var(--text); }
.token-table td.money { color:var(--dim); }
.model-dot { display:inline-block; width:8px; height:8px; border-radius:50%; margin-right:6px; }
ul, ol { margin:4px 0 8px 20px; padding:0; }
.money-header{display:flex;gap:2px;background:var(--card);border-radius:22px;padding:4px;}
.money-seg{position:relative;padding:6px 16px;border-radius:18px;cursor:default;}
.money-seg:hover{background:var(--card2);}
.money-seg .big{font-size:15px;font-weight:600;color:var(--white);}
.money-seg.spend .big{color:var(--green);}
.money-seg .lab{font-size:11px;color:var(--faint);}
.money-pop{position:absolute;top:calc(100% + 8px);right:0;background:#1a212e;border:1px solid var(--line);
border-radius:12px;box-shadow:0 16px 44px rgba(0,0,0,.5);padding:12px 14px;width:320px;z-index:20;
opacity:0;transform:translateY(-6px);pointer-events:none;transition:.14s;text-align:left;}
.money-seg:hover .money-pop{opacity:1;transform:translateY(0);}
.money-pop h4{margin:0 0 8px;color:var(--white);font-size:13px;}
.money-bar{height:12px;border-radius:6px;overflow:hidden;display:flex;margin:6px 0;background:#10151d;}
.money-kv{display:flex;justify-content:space-between;font-size:12px;padding:2px 0;border-top:1px solid var(--line);}
.tabs{display:flex;gap:4px;margin:6px 0 14px;border-bottom:1px solid var(--line);}
.tabs button{background:none;border:none;color:var(--dim);font:inherit;font-size:13px;padding:8px 14px;
border-bottom:2px solid transparent;cursor:pointer;}
.tabs button.on{color:var(--white);border-bottom-color:var(--blue);}
.tab-pane{display:none;}
.tab-pane.on{display:block;}
.placeholder-pane{color:var(--faint);padding:40px;text-align:center;}
'@
}

function New-InventoryHtml {
    param($Inventory, [string]$Title)
    if ($null -eq $Inventory) { return '' }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine(('<div class="section-title">{0}</div>' -f (Get-HtmlEscaped $Title)))
    [void]$sb.AppendLine('<div>')
    foreach ($s in @($Inventory.Skills)) {
        [void]$sb.AppendLine(('<span class="chip">{0}</span>' -f (Get-HtmlEscaped $s)))
    }
    foreach ($a in @($Inventory.Agents)) {
        $label = $a.Name
        if ($a.Model) { $label = '{0} ({1})' -f $a.Name, $a.Model }
        [void]$sb.AppendLine(('<span class="chip">&#9881; {0}</span>' -f (Get-HtmlEscaped $label)))
    }
    foreach ($p in @($Inventory.Plugins)) {
        [void]$sb.AppendLine(('<span class="chip">&#128268; {0}</span>' -f (Get-HtmlEscaped $p)))
    }
    if (@($Inventory.Skills).Count -eq 0 -and @($Inventory.Agents).Count -eq 0 -and @($Inventory.Plugins).Count -eq 0) {
        [void]$sb.AppendLine('<span class="faint">none</span>')
    }
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

function New-DriftHtml {
    param($Drift, [string]$Baseline, [string[]]$History)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="section-title">Drift vs template</div>')
    if ($null -eq $Drift) {
        [void]$sb.AppendLine('<div class="error-note">baseline unavailable</div>')
        return $sb.ToString()
    }
    [void]$sb.AppendLine(('<div class="faint">{0}</div>' -f (Get-HtmlEscaped $Baseline)))
    foreach ($d in @($Drift)) {
        $delta = ''
        if ($d.Verdict -eq 'modified' -and $null -ne $d.LineDelta) {
            if ($d.LineDelta -ge 0) { $delta = ' <span class="dim">+' + $d.LineDelta + '</span>' }
            else { $delta = ' <span class="dim">' + $d.LineDelta + '</span>' }
        }
        [void]$sb.AppendLine(('<div class="drift-row"><span class="dot dot-{0}"></span><span class="mono">{1}</span> <span class="faint">{0}</span>{2}</div>' -f
            $d.Verdict, (Get-HtmlEscaped $d.RelativePath), $delta))
    }
    if (@($History).Count -gt 0) {
        [void]$sb.AppendLine('<div class="section-title">CLAUDE.md evolution</div>')
        foreach ($h in $History) {
            [void]$sb.AppendLine(('<div class="drift-row mono dim">{0}</div>' -f (Get-HtmlEscaped $h)))
        }
    }
    return $sb.ToString()
}

function New-MemoryHtml {
    param($MemoryDocs)
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="section-title">Memory</div>')
    if (@($MemoryDocs).Count -eq 0) {
        [void]$sb.AppendLine('<span class="faint">no memory files</span>')
        return $sb.ToString()
    }
    foreach ($doc in @($MemoryDocs)) {
        $obsidian = 'obsidian://open?path=' + [uri]::EscapeDataString($doc.FullPath)
        [void]$sb.AppendLine('<details class="memory-doc">')
        [void]$sb.AppendLine(('<summary><span class="mono">{0}</span> <a href="{1}">&#8599; obsidian</a></summary>' -f
            (Get-HtmlEscaped $doc.Name), $obsidian))
        [void]$sb.AppendLine((ConvertTo-DashHtml $doc.Content))
        [void]$sb.AppendLine('</details>')
    }
    return $sb.ToString()
}

function Get-ModelColor {
    param([string]$Model)
    if ($Model -match 'fable|mythos') { return '#7aa2f7' }
    if ($Model -match 'opus') { return '#e0af68' }
    if ($Model -match 'sonnet') { return '#9ece6a' }
    if ($Model -match 'haiku') { return '#f7768e' }
    return '#8892a6'
}

function Format-Money {
    param($Value)
    if ($null -eq $Value) { return '&#8212;' }
    return ('${0:N2}' -f [double]$Value)
}

function New-MoneyHeaderHtml {
    param($TokenStats)
    if ($null -eq $TokenStats) { return '' }
    $t = $TokenStats
    $total = [double]($t.SubOut + $t.ApiOut)
    $subPct = 100; $apiPct = 0
    if ($total -gt 0) { $subPct = [int][math]::Round(($t.SubOut / $total) * 100); $apiPct = 100 - $subPct }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="money-header">')
    # tokens segment
    [void]$sb.AppendLine('<div class="money-seg tokens">')
    [void]$sb.AppendLine(('<div class="big">&#9153; {0}</div><div class="lab">tokens (subscription)</div>' -f (Format-TokenCount $t.SubOut)))
    [void]$sb.AppendLine('<div class="money-pop"><h4>Token usage &#8212; where it came from</h4>')
    [void]$sb.AppendLine(('<div class="money-bar"><i style="width:{0}%;background:var(--blue)"></i><i style="width:{1}%;background:var(--purple)"></i></div>' -f $subPct, $apiPct))
    [void]$sb.AppendLine(('<div class="money-kv"><span>Subscription</span><span>{0}</span></div>' -f (Format-TokenCount $t.SubOut)))
    [void]$sb.AppendLine(('<div class="money-kv"><span>API</span><span>{0}</span></div>' -f (Format-TokenCount $t.ApiOut)))
    [void]$sb.AppendLine('<div class="lab" style="margin-top:6px">split by entrypoint &#8212; a proxy, not a recorded fact</div>')
    [void]$sb.AppendLine('</div></div>')
    # spend segment
    [void]$sb.AppendLine('<div class="money-seg spend">')
    [void]$sb.AppendLine(('<div class="big">{0}</div><div class="lab">real API credits spent</div>' -f (Format-Money $t.RealSpend)))
    [void]$sb.AppendLine('<div class="money-pop"><h4>Spend &#8212; real vs hypothetical</h4>')
    [void]$sb.AppendLine(('<div class="money-kv"><span>Actually paid (API)</span><span style="color:var(--green)">{0}</span></div>' -f (Format-Money $t.RealSpend)))
    [void]$sb.AppendLine(('<div class="money-kv"><span>Hypothetical worth (all @ API rates)</span><span>{0}</span></div>' -f (Format-Money $t.TotalCost)))
    $subValue = [math]::Round(([double]$t.TotalCost - [double]$t.RealSpend), 2, [System.MidpointRounding]::AwayFromZero)
    [void]$sb.AppendLine(('<div class="money-kv"><span>Value captured on subscription</span><span style="color:var(--blue)">{0}</span></div>' -f (Format-Money $subValue)))
    [void]$sb.AppendLine('<div class="lab" style="margin-top:6px">worth by model</div>')
    foreach ($row in @($t.Models)) {
        [void]$sb.AppendLine(('<div class="money-kv"><span class="mono dim">{0}</span><span>{1}</span></div>' -f (Get-HtmlEscaped $row.Label), (Format-Money $row.Cost)))
    }
    [void]$sb.AppendLine('</div></div>')
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

function New-TokenTableHtml {
    param($TokenStats)
    if ($null -eq $TokenStats) {
        return '<div class="tokens-slot">no token usage data</div>'
    }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="tokens-slot">')
    [void]$sb.AppendLine('<div class="section-title">Token usage</div>')
    [void]$sb.AppendLine('<table class="token-table">')
    [void]$sb.AppendLine('<tr><th>model</th><th>out</th><th>in</th><th>cache r/w</th><th>share</th><th>$</th><th>$ 30d</th></tr>')
    foreach ($row in @($TokenStats.Models)) {
        [void]$sb.AppendLine(('<tr><td><span class="model-dot" style="background:{0}"></span>{1}</td><td>{2}</td><td class="dim">{3}</td><td class="faint">{4}/{5}</td><td>{6}%</td><td class="money">{7}</td><td class="money">{8}</td></tr>' -f
            (Get-ModelColor $row.Model), (Get-HtmlEscaped $row.Label),
            (Format-TokenCount $row.Out), (Format-TokenCount $row.In),
            (Format-TokenCount $row.CacheR), (Format-TokenCount $row.CacheW),
            $row.SharePct, (Format-Money $row.Cost), (Format-Money $row.Cost30d)))
    }
    [void]$sb.AppendLine('</table>')
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}

function New-UsagePanelHtml {
    param($TokenStats)
    if ($null -eq $TokenStats) { return '' }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="section-title">Usage &#8212; all projects</div>')
    [void]$sb.AppendLine('<div class="usage-panel">')
    [void]$sb.AppendLine(('<div class="usage-tile"><div class="big">{0}</div><div class="small">output tokens all-time</div></div>' -f (Format-TokenCount $TokenStats.TotalOut)))
    [void]$sb.AppendLine(('<div class="usage-tile"><div class="big">{0}</div><div class="small">output last 30 days</div></div>' -f (Format-TokenCount $TokenStats.Out30d)))
    [void]$sb.AppendLine(('<div class="usage-tile"><div class="big money">&#8776;{0} &#183; {1} 30d</div><div class="small">API-price equivalent</div></div>' -f
        (Format-Money $TokenStats.TotalCost), (Format-Money $TokenStats.Cost30d)))
    [void]$sb.AppendLine('<div class="usage-tile usage-share">')
    [void]$sb.AppendLine('<div class="share-bar">')
    foreach ($row in @($TokenStats.Models)) {
        if ($row.SharePct -gt 0) {
            [void]$sb.AppendLine(('<div class="share-seg" style="width:{0}%;background:{1}"></div>' -f $row.SharePct, (Get-ModelColor $row.Model)))
        }
    }
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<div class="small">')
    foreach ($row in @($TokenStats.Models)) {
        [void]$sb.AppendLine(('<span class="legend-item"><span class="model-dot" style="background:{0}"></span>{1} {2}%</span>' -f
            (Get-ModelColor $row.Model), (Get-HtmlEscaped $row.Label), $row.SharePct))
    }
    [void]$sb.AppendLine('</div></div>')
    [void]$sb.AppendLine('</div>')
    $staleHint = ''
    if ($TokenStats.PricesStale) { $staleHint = ' (prices may be stale)' }
    [void]$sb.AppendLine(('<div class="usage-note">share = share of output tokens &#183; $ = API-price equivalent (prices as of {0}){1} &#8212; actual billing depends on your plan</div>' -f
        $script:TokenPricesAsOf.ToString('yyyy-MM-dd'), $staleHint))
    return $sb.ToString()
}

function New-ProjectSection {
    param($Project)
    $sb = New-Object System.Text.StringBuilder
    $name = Split-Path $Project.RealPath -Leaf
    if ([string]::IsNullOrEmpty($name)) { $name = $Project.FolderName }
    $nameHtml = Get-HtmlEscaped $name
    $pathHtml = Get-HtmlEscaped $Project.RealPath
    $unverified = ''
    if (-not $Project.PathVerified) { $unverified = ' <span class="badge warn">path unverified</span>' }
    $statsHtml = ''
    if ($null -ne $Project.Stats) {
        $last = ''
        if ($null -ne $Project.Stats.LastActivity) { $last = $Project.Stats.LastActivity.ToString('yyyy-MM-dd') }
        $statsHtml = '{0} transcripts &#183; {1} MB &#183; {2}' -f $Project.Stats.Count, $Project.Stats.TotalMB, $last
    }
    $errHtml = ''
    foreach ($e in @($Project.Errors)) {
        $errHtml += ('<div class="error-note">unavailable: {0}</div>' -f (Get-HtmlEscaped $e))
    }

    if ($Project.Tier -eq 'AIOS') {
        [void]$sb.AppendLine('<details class="card aios" open>')
        [void]$sb.AppendLine(('<summary><strong>{0}</strong><span class="badge aios">AI OS</span>{1} <span class="path mono">{2}</span> <span class="faint">{3}</span></summary>' -f
            $nameHtml, $unverified, $pathHtml, $statsHtml))
        [void]$sb.AppendLine($errHtml)
        [void]$sb.AppendLine((New-DriftHtml -Drift $Project.Drift -Baseline $Project.DriftBaseline -History $Project.ClaudeMdHistory))
        [void]$sb.AppendLine((New-MemoryHtml -MemoryDocs $Project.MemoryDocs))
        [void]$sb.AppendLine((New-InventoryHtml -Inventory $Project.Inventory -Title 'Project skills &amp; agents'))
        [void]$sb.AppendLine((New-TokenTableHtml -TokenStats $Project.TokenStats))
        [void]$sb.AppendLine('</details>')
    }
    elseif ($Project.Tier -eq 'Partial') {
        [void]$sb.AppendLine('<div class="card partial">')
        [void]$sb.AppendLine(('<strong>{0}</strong><span class="badge partial">partial</span>{1} <span class="path mono">{2}</span> <span class="faint">{3}</span>' -f
            $nameHtml, $unverified, $pathHtml, $statsHtml))
        $inv = New-InventoryHtml -Inventory $Project.Inventory -Title 'Project skills &amp; agents'
        if ($null -ne $Project.Inventory -and (@($Project.Inventory.Skills).Count + @($Project.Inventory.Agents).Count) -gt 0) {
            [void]$sb.AppendLine($inv)
        }
        [void]$sb.AppendLine($errHtml)
        if ($null -ne $Project.TokenStats) {
            [void]$sb.AppendLine((New-TokenTableHtml -TokenStats $Project.TokenStats))
        }
        [void]$sb.AppendLine('</div>')
    }
    else {
        $tokBrief = ''
        if ($null -ne $Project.TokenStats) {
            if ($Project.TokenStats.TotalCost -gt 0) {
                $tokBrief = ' <span class="dim">&#183; &#8776;{0}</span>' -f (Format-Money $Project.TokenStats.TotalCost)
            } else {
                $tokBrief = ' <span class="dim">&#183; {0} out</span>' -f (Format-TokenCount $Project.TokenStats.TotalOut)
            }
        }
        [void]$sb.AppendLine(('<div class="card misc"><span class="mono dim">{0}</span><span class="badge misc">misc</span>{1} <span class="faint">{2}</span>{3}{4}</div>' -f
            $nameHtml, $unverified, $statsHtml, $tokBrief, $errHtml))
    }
    return $sb.ToString()
}

function New-DashboardHtml {
    param($Model)
    $aios = @($Model.Projects | Where-Object { $_.Tier -eq 'AIOS' })
    $partial = @($Model.Projects | Where-Object { $_.Tier -eq 'Partial' })
    $misc = @($Model.Projects | Where-Object { $_.Tier -eq 'Misc' })
    $degraded = ''
    if ($Model.DegradedCount -gt 0) {
        $degraded = ' &#183; <span class="error-note">{0} sections degraded</span>' -f $Model.DegradedCount
    }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<!DOCTYPE html>')
    [void]$sb.AppendLine('<html lang="en"><head><meta charset="utf-8">')
    [void]$sb.AppendLine('<title>AI OS Dashboard</title>')
    [void]$sb.AppendLine('<style>')
    [void]$sb.AppendLine((Get-DashboardCss))
    [void]$sb.AppendLine('</style></head><body>')
    [void]$sb.AppendLine('<header><h1>AI OS <span class="accent">Dashboard</span></h1>')
    [void]$sb.AppendLine((New-MoneyHeaderHtml -TokenStats $Model.GlobalTokenStats))
    [void]$sb.AppendLine(('<div class="meta">{0} &#183; {1} projects &#183; {2} AI OS{3}</div></header>' -f
        (Get-HtmlEscaped $Model.GeneratedAt), @($Model.Projects).Count, $aios.Count, $degraded))
    [void]$sb.AppendLine('<nav class="tabs">')
    [void]$sb.AppendLine('<button class="on" data-tab="overview">Overview</button>')
    [void]$sb.AppendLine('<button data-tab="explore">Explore</button>')
    [void]$sb.AppendLine('<button data-tab="research">Research</button>')
    [void]$sb.AppendLine('</nav>')
    [void]$sb.AppendLine('<div class="tab-pane on" id="tab-overview">')
    if ($null -ne $Model.GlobalTokenStats) {
        [void]$sb.AppendLine((New-UsagePanelHtml -TokenStats $Model.GlobalTokenStats))
    }
    [void]$sb.AppendLine((New-InventoryHtml -Inventory $Model.GlobalInventory -Title 'Global skills, agents &amp; plugins'))
    [void]$sb.AppendLine('<div class="section-title">AI OS projects</div>')
    foreach ($p in $aios) { [void]$sb.AppendLine((New-ProjectSection -Project $p)) }
    if ($aios.Count -eq 0) { [void]$sb.AppendLine('<span class="faint">none</span>') }
    [void]$sb.AppendLine('<div class="section-title">Other projects</div>')
    foreach ($p in $partial) { [void]$sb.AppendLine((New-ProjectSection -Project $p)) }
    if ($partial.Count -eq 0) { [void]$sb.AppendLine('<span class="faint">none</span>') }
    if ($misc.Count -gt 0) {
        [void]$sb.AppendLine(('<details><summary class="section-title">Misc ({0})</summary>' -f $misc.Count))
        foreach ($p in $misc) { [void]$sb.AppendLine((New-ProjectSection -Project $p)) }
        [void]$sb.AppendLine('</details>')
    }
    [void]$sb.AppendLine('</div>')  # close #tab-overview
    [void]$sb.AppendLine('<div class="tab-pane" id="tab-explore"><div class="placeholder-pane">Explore &#8212; coming in v3b (Logical tree + Abstract universe).</div></div>')
    [void]$sb.AppendLine('<div class="tab-pane" id="tab-research"><div class="placeholder-pane">Research &#8212; coming later.</div></div>')
    [void]$sb.AppendLine('<script>')
    [void]$sb.AppendLine(@'
document.querySelector('.tabs').addEventListener('click',function(e){var b=e.target.closest('button');if(!b)return;var t=b.dataset.tab;var i;var btns=document.querySelectorAll('.tabs button');for(i=0;i<btns.length;i++){btns[i].classList.toggle('on',btns[i].dataset.tab===t);}var panes=document.querySelectorAll('.tab-pane');for(i=0;i<panes.length;i++){panes[i].classList.toggle('on',panes[i].id==='tab-'+t);}});
'@)
    [void]$sb.AppendLine('</script>')
    [void]$sb.AppendLine('</body></html>')
    return $sb.ToString()
}
