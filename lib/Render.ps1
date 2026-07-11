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
.uf { margin:4px 0 18px; }
.uf-legend { display:flex; flex-wrap:wrap; gap:12px; margin-bottom:8px; font-size:12px; color:var(--dim); }
.uf-key { display:inline-flex; align-items:center; gap:6px; }
.uf-dot { width:10px; height:10px; border-radius:3px; display:inline-block; }
.uf-toggle { display:flex; gap:3px; background:var(--card2); border-radius:8px; padding:3px; margin-bottom:12px; flex-wrap:wrap; }
.uf-tab { background:none; border:0; color:var(--dim); font:inherit; font-size:12px; padding:5px 12px; border-radius:6px; cursor:pointer; }
.uf-tab.on { background:var(--card); color:var(--white); }
.uf-frame { display:none; }
.uf-frame.on { display:block; }
.uf-empty { color:var(--faint); font-size:12px; padding:12px 0; }
.uf-bar { display:flex; align-items:center; gap:10px; margin:5px 0; }
.uf-lab { flex:0 0 82px; text-align:right; font-family:Consolas,monospace; font-size:11px; color:var(--dim); }
.uf-track { flex:1; min-width:0; }
.uf-fill { display:flex; gap:2px; height:16px; border-radius:4px; overflow:hidden; min-width:2px; }
.uf-seg { height:16px; }
.uf-seg:hover { filter:brightness(1.15); }
.uf-tot { flex:0 0 auto; font-family:Consolas,monospace; font-size:11px; color:var(--faint); min-width:52px; }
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
/* explore: sub-toggle */
.sub-toggle{display:flex;gap:4px;background:var(--card2);border-radius:8px;padding:3px;margin-bottom:10px;}
.sub-toggle button{background:none;border:none;color:var(--dim);font:inherit;font-size:13px;padding:5px 14px;border-radius:6px;cursor:pointer;}
.sub-toggle button.on{background:var(--blue);color:#0f1420;font-weight:600;}
/* explore: logical */
.d-same{background:var(--green);}.d-modified{background:var(--yellow);}.d-added{background:var(--blue);}.d-missing{background:var(--red);}
#explore-main{display:flex;min-height:0;position:relative;height:640px;}
#logical{display:flex;flex:1;min-height:0;}
#exp-sidebar{width:320px;flex:0 0 auto;border-right:1px solid var(--line);display:flex;flex-direction:column;min-height:0;}
.searchbox{margin:10px;background:var(--card2);border:1px solid var(--line);border-radius:8px;padding:8px 10px;display:flex;align-items:center;gap:8px;cursor:text;color:var(--faint);font-size:13px;}
.searchbox:hover{border-color:var(--blue);}
#tree{overflow:auto;padding:0 6px 20px;flex:1;}
.row{display:flex;align-items:center;gap:6px;padding:3px 8px;border-radius:6px;cursor:pointer;white-space:nowrap;font-size:13px;}
.row:hover{background:var(--card2);}.row.sel{background:var(--sel,#232c3d);box-shadow:inset 2px 0 0 var(--blue);}
.tw{width:14px;text-align:center;color:var(--faint);font-size:10px;flex:0 0 auto;}
.ico{width:16px;text-align:center;flex:0 0 auto;}.lbl{overflow:hidden;text-overflow:ellipsis;}
.count{color:var(--faint);font-size:11px;}
.badge.b-aios{background:var(--blue);color:#0f1420;}.badge.b-partial{background:var(--line);color:var(--dim);}.badge.b-misc{background:var(--line);color:var(--faint);}
.exp-detail{overflow:auto;padding:22px 26px;min-width:0;flex:1;}
.exp-detail table{width:100%;border-collapse:collapse;font-family:Consolas,monospace;font-size:12px;margin-top:4px;}
.exp-detail th{color:var(--faint);font-weight:normal;text-align:right;padding:2px 8px;}.exp-detail th:first-child{text-align:left;}
.exp-detail td{text-align:right;padding:2px 8px;}.exp-detail td:first-child{text-align:left;}.exp-detail td.money{color:var(--dim);}
.crumb{color:var(--faint);font-size:12px;margin-bottom:6px;}.crumb b{color:var(--dim);}
.exp-detail h2{margin:0 0 2px;color:var(--white);font-size:20px;}
.sub{color:var(--dim);font-size:13px;margin-bottom:16px;}
.sect{color:var(--faint);font-size:11px;text-transform:uppercase;letter-spacing:.08em;margin:18px 0 6px;}
.grid{display:grid;grid-template-columns:repeat(auto-fill,minmax(150px,1fr));gap:8px;}
.tile{background:var(--card);border-radius:8px;padding:10px 12px;cursor:pointer;border-left:3px solid var(--line);}
.tile:hover{border-left-color:var(--blue);}.tile .t{color:var(--white);font-size:13px;}.tile .m{color:var(--faint);font-size:11px;margin-top:2px;}
.launch{display:inline-flex;align-items:center;gap:6px;background:var(--card);border:1px solid var(--line);border-radius:8px;padding:6px 12px;color:var(--blue);font-size:12px;cursor:pointer;margin-top:12px;text-decoration:none;}
.note{background:var(--card2);border-left:3px solid var(--yellow);border-radius:6px;padding:10px 14px;color:var(--dim);font-size:13px;margin-bottom:16px;}
/* explore: abstract (inert until Task 3) */
#abstract{display:none;position:absolute;inset:0;}
#uni{display:block;width:100%;height:100%;cursor:grab;}
#uni.grabbing{cursor:grabbing;}
#absHint{position:absolute;left:16px;bottom:14px;color:var(--faint);font-size:12px;pointer-events:none;}
#absHint .kbd{pointer-events:none;}
#absLegend{position:absolute;left:16px;top:14px;display:flex;flex-direction:column;gap:5px;font-size:12px;color:var(--dim);}
.lg{display:inline-flex;align-items:center;gap:6px;}.lg i{width:10px;height:10px;border-radius:50%;display:inline-block;}
#absPanel{position:absolute;top:0;right:0;width:380px;max-width:80vw;height:100%;background:rgba(20,26,37,.94);
border-left:1px solid var(--line);transform:translateX(100%);transition:transform .22s ease;
overflow:auto;padding:22px 24px;}
#absPanel.on{transform:translateX(0);}
#absPanel .x{position:absolute;top:12px;right:14px;color:var(--faint);cursor:pointer;font-size:18px;}
/* explore: palette */
.kbd{border:1px solid var(--line);border-radius:4px;padding:1px 6px;font-size:11px;color:var(--faint);font-family:Consolas,monospace;}
#pal{display:none;position:fixed;inset:0;background:rgba(8,11,16,.6);align-items:flex-start;justify-content:center;padding-top:12vh;z-index:60;}
#pal.on{display:flex;}
.palbox{width:560px;max-width:92vw;background:#1a212e;border:1px solid var(--line);border-radius:12px;box-shadow:0 20px 60px rgba(0,0,0,.6);overflow:hidden;}
#palIn{width:100%;border:none;background:none;color:var(--text);font:16px 'Segoe UI',system-ui;padding:16px 18px;outline:none;border-bottom:1px solid var(--line);}
#palList{max-height:52vh;overflow:auto;}
.pi{display:flex;align-items:center;gap:10px;padding:9px 18px;cursor:pointer;}.pi.act{background:var(--sel,#232c3d);}.pi .ico{width:18px;}
.pi .pl{flex:1;overflow:hidden;text-overflow:ellipsis;white-space:nowrap;}.pi .pl b{color:var(--white);}.pi .pl span{color:var(--faint);font-size:12px;}
.pi .pt{color:var(--faint);font-size:11px;}
.palfoot{padding:8px 18px;border-top:1px solid var(--line);color:var(--faint);font-size:11px;display:flex;gap:16px;}
.research-strip{background:var(--card);border-left:3px solid var(--green);border-radius:8px;padding:10px 14px;margin-bottom:14px;}
.daily-brief{background:var(--card);border:1px solid var(--line);border-left:3px solid #7aa2f7;border-radius:8px;padding:12px 16px;margin-bottom:16px;}
.daily-brief h1{font-size:16px;margin:0 0 10px;}.daily-brief h2{font-size:13px;margin:12px 0 4px;color:#7aa2f7;}
.news-feed{background:var(--card);border-radius:8px;padding:10px 14px;margin-bottom:14px;}
.nf-date{font-size:12px;color:#8892a6;margin:8px 0 2px;font-weight:600;}
.nf-list{margin:0 0 4px;padding-left:18px;}.nf-list li{margin:2px 0;font-size:13px;}
.idea-backlog{background:var(--card);border-radius:8px;padding:10px 14px;margin-bottom:14px;}
.idea-group{margin:6px 0;}.idea-card{padding:5px 0;border-bottom:1px solid var(--line);font-size:13px;}
.idea-promoted{background:#e0af68;color:#0f1420;}.idea-investigating{background:#7aa2f7;color:#0f1420;}
.idea-new{background:#8892a6;color:#0f1420;}.idea-planned{background:#9ece6a;color:#0f1420;}.idea-dismissed{background:#41485a;color:#c0c6d4;}
.mm-link{color:#7aa2f7;}.idea-edit{color:#7aa2f7;font-weight:400;}
.research-strip h3{margin:0 0 6px;color:var(--white);font-size:13px;}
.research-note{background:var(--card);border-radius:8px;padding:10px 14px;margin-bottom:8px;border-left:3px solid var(--line);}
.research-note[open]{border-left-color:var(--purple);}
.research-note>summary{cursor:pointer;list-style:none;}
.research-note>summary::-webkit-details-marker{display:none;}
.rmeta{color:var(--faint);font-size:11px;margin-top:2px;}
.rstatus{border-radius:4px;padding:0 6px;font-size:10px;font-weight:600;margin-left:6px;}
.rstatus.done{background:var(--green);color:#0f1420;}.rstatus.pending{background:var(--yellow);color:#0f1420;}
.rsect{margin:8px 0;}.rsect b{color:var(--dim);font-size:12px;}
.rcollapse{margin:8px 0 0;}.rcollapse>summary{cursor:pointer;list-style:none;color:var(--faint);}.rcollapse>summary::-webkit-details-marker{display:none;}
.rsearch{width:100%;background:var(--card2);border:1px solid var(--line);border-radius:8px;padding:8px 10px;color:var(--text);font:13px 'Segoe UI',system-ui;margin-bottom:12px;}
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

function New-NewsFeedSection {
    param([object[]]$Headlines)
    $h = @($Headlines | Where-Object { $null -ne $_ })
    if ($h.Count -eq 0) { return '' }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine(('<details class="news-feed" open><summary><strong>&#128240; News feed</strong> <span class="rmeta">{0} headlines across your briefs</span></summary>' -f $h.Count))
    $curDate = $null
    foreach ($item in $h) {
        if ($item.Date -ne $curDate) {
            if ($null -ne $curDate) { [void]$sb.AppendLine('</ul>') }
            [void]$sb.AppendLine('<h4 class="nf-date">' + (Get-HtmlEscaped $item.Date) + '</h4><ul class="nf-list">')
            $curDate = $item.Date
        }
        [void]$sb.AppendLine('<li>' + (Get-HtmlEscaped $item.Text) + '</li>')
    }
    if ($null -ne $curDate) { [void]$sb.AppendLine('</ul>') }
    [void]$sb.AppendLine('</details>')
    return $sb.ToString()
}

function New-IdeaBacklogSection {
    param([object[]]$Backlog, [object[]]$Masterminds, [string]$VaultPath)
    $items = @($Backlog | Where-Object { $null -ne $_ })
    if ($items.Count -eq 0) { return '' }
    $mm = @($Masterminds | Where-Object { $null -ne $_ })
    # Zero-JS deep-link to open the backlog for a one-keystroke token edit (mirrors the
    # memory-doc obsidian link). The href is built from the trusted VaultPath (not untrusted
    # data), url-encoded -- no Test-SafeHref needed; a no-op if Obsidian is not installed.
    $edit = ''
    if (-not [string]::IsNullOrEmpty($VaultPath)) {
        $bhref = 'obsidian://open?path=' + [uri]::EscapeDataString((Join-Path $VaultPath 'ideas\backlog.md'))
        $edit = ' <a class="idea-edit" href="' + $bhref + '">&#9998; edit backlog</a>'
    }
    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine(('<details class="idea-backlog" open><summary><strong>&#128161; Idea backlog</strong> <span class="rmeta">{0} ideas &#183; set a token to (promoted) to queue a masterplan overnight</span>{1}</summary>' -f $items.Count, $edit))
    $groups = @(
        @{ k = 'promoted'; l = 'Promoted' }, @{ k = 'investigating'; l = 'Investigating' },
        @{ k = 'new'; l = 'New' }, @{ k = 'planned'; l = 'Planned' }, @{ k = 'dismissed'; l = 'Dismissed' })
    foreach ($g in $groups) {
        $inState = @($items | Where-Object { $_.State -eq $g.k })
        if ($inState.Count -eq 0) { continue }
        $openAttr = ' open'; if ($g.k -eq 'dismissed') { $openAttr = '' }
        [void]$sb.AppendLine(('<details class="idea-group"{0}><summary class="rmeta">{1} ({2})</summary>' -f $openAttr, $g.l, $inState.Count))
        foreach ($it in $inState) {
            $link = ''
            $match = @($mm | Where-Object { $_.Name -match ('-idea-' + [regex]::Escape($it.Id) + '-') })
            if ($match.Count -gt 0) {
                $link = ' &#183; <a class="mm-link" href="#mm-' + (Get-HtmlEscaped $match[0].Name) + '">View masterplan &#8594;</a>'
            }
            [void]$sb.AppendLine(('<div class="idea-card"><span class="rstatus idea-{0}">{0}</span> {1}<div class="rmeta"><span class="mono">{2}</span> &#183; {3}{4}</div></div>' -f
                (Get-HtmlEscaped $it.State), (Get-HtmlEscaped $it.Text), (Get-HtmlEscaped $it.Id), (Get-HtmlEscaped $it.Src), $link))
        }
        [void]$sb.AppendLine('</details>')
    }
    [void]$sb.AppendLine('</details>')
    return $sb.ToString()
}

function New-ResearchPane {
    param($Research)
    $sb = New-Object System.Text.StringBuilder
    if ($null -eq $Research -or -not $Research.Available) {
        $reason = ''
        if ($null -ne $Research) { $reason = Get-HtmlEscaped $Research.Reason }
        [void]$sb.AppendLine(('<div class="placeholder-pane">Research vault not found ({0}).<br>connect your vault at <span class="mono">~/Documents/aia-research-archive</span> or pass <span class="mono">-VaultPath</span>.</div>' -f $reason))
        return $sb.ToString()
    }
    # Pinned daily brief (latest first); older briefs collapsed below it. Rendered
    # wholesale via ConvertTo-DashHtml (XSS-safe), never parsed by heading.
    $briefs = @($Research.Briefs | Where-Object { $null -ne $_ })
    if ($briefs.Count -gt 0) {
        [void]$sb.AppendLine('<div class="daily-brief">')
        [void]$sb.AppendLine((ConvertTo-DashHtml $briefs[0].Raw))
        [void]$sb.AppendLine('</div>')
        if ($briefs.Count -gt 1) {
            [void]$sb.AppendLine(('<details class="rcollapse"><summary class="rmeta">Past briefs ({0})</summary>' -f ($briefs.Count - 1)))
            foreach ($b in $briefs[1..($briefs.Count - 1)]) {
                [void]$sb.AppendLine(('<details class="research-note"><summary><strong>{0}</strong><div class="rmeta">{1}</div></summary>' -f
                    (Get-HtmlEscaped $b.Title), (Get-HtmlEscaped $b.Date)))
                [void]$sb.AppendLine((ConvertTo-DashHtml $b.Raw))
                [void]$sb.AppendLine('</details>')
            }
            [void]$sb.AppendLine('</details>')
        }
    }
    $feedHtml = New-NewsFeedSection $Research.Feed
    if (-not [string]::IsNullOrEmpty($feedHtml)) { [void]$sb.AppendLine($feedHtml) }
    $backlogHtml = New-IdeaBacklogSection $Research.Backlog $Research.Masterminds $Research.VaultPath
    if (-not [string]::IsNullOrEmpty($backlogHtml)) { [void]$sb.AppendLine($backlogHtml) }
    $notes = @($Research.Notes)
    # Next steps strip (done notes with a next step)
    $steps = @($notes | Where-Object { $_.Status -eq 'done' -and -not [string]::IsNullOrEmpty($_.Analysis.NextStep) })
    if ($steps.Count -gt 0) {
        [void]$sb.AppendLine('<div class="research-strip"><h3>&#9889; Next steps across your research</h3><ul>')
        foreach ($n in $steps) {
            [void]$sb.AppendLine(('<li><a href="#rn-{0}">{1}</a> &#8212; {2}</li>' -f
                (Get-HtmlEscaped $n.Code), (Get-HtmlEscaped $n.Title), (Get-HtmlEscaped $n.Analysis.NextStep)))
        }
        [void]$sb.AppendLine('</ul></div>')
    }
    [void]$sb.AppendLine('<input class="rsearch" id="rsearch" placeholder="Filter research notes&#8230;" autocomplete="off">')
    if ($notes.Count -eq 0) { [void]$sb.AppendLine('<span class="faint">no research notes yet</span>') }
    foreach ($n in $notes) {
        $st = 'pending'; if ($n.Status -eq 'done') { $st = 'done' }
        $src = ''
        if (-not [string]::IsNullOrEmpty($n.SourceUrl)) {
            # Escape BEFORE Test-SafeHref (mirrors Convert-InlineMarkdown): Test-SafeHref
            # depends on '&' being pre-escaped, else an entity-obfuscated scheme
            # (e.g. java&#115;cript:) slips past the scheme regex and the browser
            # decodes it to a live javascript: URI at click time.
            $srcHref = Get-HtmlEscaped $n.SourceUrl
            if (Test-SafeHref $srcHref) {
                $src = ' &#183; <a href="' + ($srcHref -replace '"', '&quot;') + '">source</a>'
            }
        }
        [void]$sb.AppendLine(('<details class="research-note" id="rn-{0}">' -f (Get-HtmlEscaped $n.Code)))
        [void]$sb.AppendLine(('<summary><strong>{0}</strong><span class="rstatus {1}">{1}</span><div class="rmeta">{2} &#183; {3} &#183; {4}{5}</div></summary>' -f
            (Get-HtmlEscaped $n.Title), $st, (Get-HtmlEscaped $n.Uploader), (Get-HtmlEscaped $n.Platform), (Get-HtmlEscaped $n.Date), $src))
        foreach ($pair in @(
            @('How it could help my projects', $n.Analysis.HowItHelps),
            @('Concrete next step', $n.Analysis.NextStep),
            @('What it is', $n.Analysis.WhatItIs),
            @('Why it matters', $n.Analysis.WhyItMatters))) {
            if (-not [string]::IsNullOrEmpty($pair[1])) {
                [void]$sb.AppendLine(('<div class="rsect"><b>{0}</b>{1}</div>' -f (Get-HtmlEscaped $pair[0]), (ConvertTo-DashHtml $pair[1])))
            }
        }
        if (-not [string]::IsNullOrEmpty($n.Caption)) {
            [void]$sb.AppendLine('<details class="rcollapse"><summary class="rmeta">Caption</summary>' + (ConvertTo-DashHtml $n.Caption) + '</details>')
        }
        if (-not [string]::IsNullOrEmpty($n.Transcript)) {
            [void]$sb.AppendLine('<details class="rcollapse"><summary class="rmeta">Transcript</summary>' + (ConvertTo-DashHtml $n.Transcript) + '</details>')
        }
        [void]$sb.AppendLine('</details>')
    }
    # Masterminds
    $mm = @($Research.Masterminds)
    if ($mm.Count -gt 0) {
        [void]$sb.AppendLine('<div class="section-title">Masterminds</div>')
        foreach ($m in $mm) {
            [void]$sb.AppendLine(('<details class="research-note" id="mm-{0}"><summary><strong>{1}</strong><div class="rmeta">{2}</div></summary>' -f
                (Get-HtmlEscaped $m.Name), (Get-HtmlEscaped $m.Title), (Get-HtmlEscaped $m.Date)))
            [void]$sb.AppendLine((ConvertTo-DashHtml $m.Raw))
            [void]$sb.AppendLine('</details>')
        }
    }
    # search filter (operates on textContent only -- no innerHTML from data)
    [void]$sb.AppendLine('<script>')
    [void]$sb.AppendLine(@'
(function(){var q=document.getElementById('rsearch');if(!q)return;q.addEventListener('input',function(){var s=q.value.toLowerCase();var ns=document.querySelectorAll('#tab-research .research-note');for(var i=0;i<ns.length;i++){ns[i].style.display=(ns[i].textContent.toLowerCase().indexOf(s)>=0)?'':'none';}});})();
'@)
    [void]$sb.AppendLine('</script>')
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

function New-ObjectIndexJson {
    param($Model)
    $groups = @(
        @{ tier='aios';    t='AI OS projects'; match='AIOS' },
        @{ tier='partial'; t='Other projects'; match='Partial' },
        @{ tier='misc';    t='Misc';           match='Misc' }
    )
    $tierDisplay = @{ AIOS='AI OS'; Partial='Partial'; Misc='Misc' }
    $tiers = New-Object System.Collections.Generic.List[object]
    foreach ($g in $groups) {
        $projs = New-Object System.Collections.Generic.List[object]
        foreach ($p in @($Model.Projects | Where-Object { $_.Tier -eq $g.match })) {
            $name = Split-Path $p.RealPath -Leaf
            if ([string]::IsNullOrEmpty($name)) { $name = $p.FolderName }
            $stat = ''
            if ($null -ne $p.Stats) {
                $last = ''
                if ($null -ne $p.Stats.LastActivity) { $last = $p.Stats.LastActivity.ToString('yyyy-MM-dd') }
                $stat = '{0} transcripts / {1} MB / {2}' -f $p.Stats.Count, $p.Stats.TotalMB, $last
            }
            $drift = @(); if ($null -ne $p.Drift) { $drift = @($p.Drift | ForEach-Object { ,@($_.RelativePath, $_.Verdict, ([string]$_.LineDelta)) }) }
            $memory = @(); if ($null -ne $p.MemoryDocs) { $memory = @($p.MemoryDocs | ForEach-Object { $_.Name }) }
            $agents = @(); if ($null -ne $p.Inventory -and $null -ne $p.Inventory.Agents) { $agents = @($p.Inventory.Agents | ForEach-Object { $_.Name }) }
            $usage = @()
            if ($null -ne $p.TokenStats -and $null -ne $p.TokenStats.Models) {
                $usage = @($p.TokenStats.Models | ForEach-Object {
                    $c = [string][char]0x2014; if ($null -ne $_.Cost) { $c = '$' + ('{0:N2}' -f [double]$_.Cost) }  # em-dash via code point: literal non-ASCII mojibakes when PS 5.1 reads this BOM-less .ps1 as Windows-1252
                    ,@($_.Model, (Format-TokenCount $_.Out), $c) })
            }
            $projs.Add([ordered]@{ id=$p.FolderName; name=$name; path=$p.RealPath; tier=$tierDisplay[$p.Tier]; stat=$stat; drift=$drift; memory=$memory; agents=$agents; usage=$usage })
        }
        $tiers.Add([ordered]@{ t=$g.t; tier=$g.tier; projects=$projs.ToArray() })
    }
    $gAgents = @(); if ($null -ne $Model.GlobalInventory -and $null -ne $Model.GlobalInventory.Agents) { $gAgents = @($Model.GlobalInventory.Agents | ForEach-Object { $_.Name }) }
    $gSkills = @(); if ($null -ne $Model.GlobalInventory) { $gSkills = @($Model.GlobalInventory.Skills) }
    $gPlugins = @(); if ($null -ne $Model.GlobalInventory) { $gPlugins = @($Model.GlobalInventory.Plugins) }
    $index = [ordered]@{ tiers=$tiers.ToArray(); global=[ordered]@{ skills=$gSkills; agents=$gAgents; plugins=$gPlugins } }
    $json = ConvertTo-Json -InputObject $index -Depth 12 -Compress
    # ConvertTo-Json (PS 5.1) always JSON-escapes a bare less-than sign, so a
    # literal angle-bracket-slash sequence never survives serialization -- a
    # naive replace looking for that raw sequence would be a no-op today. The
    # first replace targets the escaped form PowerShell actually emits (\\u003c/);
    # the second is the plan-mandated raw-'</' guard -- a no-op against this
    # serializer, but defense-in-depth if a future change ever lets a literal
    # '<' reach this string. Both guarantee the result is safe to inline in a
    # <script> block.
    return (($json -replace '\\u003c/', '<\/') -replace '</', '<\/')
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
    # TotalCost excludes models Get-ModelCost can't price, so "all @ API rates"
    # overstates when any unknown model is present -> qualify the label.
    $worthScope = 'all'
    if ($t.HasUnknownModels) { $worthScope = 'all known models' }
    [void]$sb.AppendLine(('<div class="money-kv"><span>Hypothetical worth ({1} @ API rates)</span><span>{0}</span></div>' -f (Format-Money $t.TotalCost), $worthScope))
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

function Get-ExploreJs {
    return @'
const _IDX=JSON.parse(document.getElementById('ai-os-index').textContent);
const DATA=_IDX.tiers;const GLOBAL=_IDX.global;
const ICO={project:'\ud83d\udcc1',memory:'\ud83d\udcdd',skill:'\u2726',agent:'\u2699',drift:'\u2260',usage:'\u2601',plugin:'\ud83d\udd0c',group:'\u25b8'};
const INDEX=[],NODES={};
function reg(o){INDEX.push(o);NODES[o.key]=o;return o;}
reg({key:'global',type:'group',label:'Global inventory',crumb:'Machine',kind:'global'});
GLOBAL.skills.forEach(s=>reg({key:'gs:'+s,label:s,crumb:'Global \u203a skills',kind:'skill'}));
GLOBAL.agents.forEach(a=>reg({key:'ga:'+a,label:a,crumb:'Global \u203a agents',kind:'agent'}));
GLOBAL.plugins.forEach(p=>reg({key:'gp:'+p,label:p,crumb:'Global \u203a plugins',kind:'plugin'}));
DATA.forEach(g=>g.projects.forEach(p=>{
 reg({key:'p:'+p.id,label:p.name,crumb:g.t,kind:'project',proj:p,tier:g.tier});
 (p.drift||[]).forEach(d=>reg({key:'d:'+p.id+':'+d[0],label:d[0],crumb:p.name+' \u203a drift',kind:'drift',proj:p,drift:d}));
 (p.memory||[]).forEach(m=>reg({key:'m:'+p.id+':'+m,label:m,crumb:p.name+' \u203a memory',kind:'memory',proj:p}));
 (p.agents||[]).forEach(a=>reg({key:'a:'+p.id+':'+a,label:a,crumb:p.name+' \u203a agents',kind:'agent',proj:p}));
 (p.usage||[]).forEach(u=>reg({key:'u:'+p.id+':'+u[0],label:u[0],crumb:p.name+' \u203a usage',kind:'usage',proj:p,usage:u}));
}));
function esc(s){return (s+'').replace(/&/g,'&amp;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}
function escKey(s){return (s+'').replace(/\\/g,'\\\\').replace(/'/g,"\\'").replace(/&/g,'&amp;').replace(/"/g,'&quot;').replace(/</g,'&lt;').replace(/>/g,'&gt;');}

/* ---------- LOGICAL: tree + detail ---------- */
const tree=document.getElementById('tree'),detailEl=document.getElementById('exp-detail');
const open=new Set(['global']);
const _p0=(DATA[0]&&DATA[0].projects&&DATA[0].projects[0])?DATA[0].projects[0]:null;
if(_p0)open.add('p:'+_p0.id);
let sel=_p0?('p:'+_p0.id):'global';
function twig(has,exp){return '<span class="tw">'+(has?(exp?'\u25be':'\u25b8'):'')+'</span>';}
function grpRow(gk,label,items){const exp=open.has(gk);
 let h='<div class="row" onclick="toggleNode(\''+escKey(gk)+'\',event)">'+twig(true,exp)+'<span class="lbl" style="color:var(--dim)">'+label+'</span><span class="count"> '+items.length+'</span></div>';
 if(exp){h+='<div style="margin-left:18px">';items.forEach(function(it){h+='<div class="row '+(sel===it[0]?'sel':'')+'" onclick="pick(\''+escKey(it[0])+'\',event)"><span class="tw"></span><span class="ico">'+it[1]+'</span><span class="lbl">'+esc(it[2])+'</span></div>';});h+='</div>';}
 return h;}
function renderTree(){
 let h='<div class="row '+(sel==='global'?'sel':'')+'" onclick="toggleNode(\'global\',event)">'+twig(true,open.has('global'))+'<span class="ico">'+ICO.group+'</span><span class="lbl">Global inventory</span></div>';
 if(open.has('global')){h+='<div style="margin-left:20px">'+grpRow('gsk','Skills',GLOBAL.skills.map(s=>['gs:'+s,ICO.skill,s]))+grpRow('gag','Agents',GLOBAL.agents.map(a=>['ga:'+a,ICO.agent,a]))+grpRow('gpl','Plugins',GLOBAL.plugins.map(p=>['gp:'+p,ICO.plugin,p]))+'</div>';}
 DATA.forEach(function(g){h+='<div class="row" style="margin-top:6px;cursor:default"><span class="tw"></span><span class="lbl" style="color:var(--faint);font-size:11px;text-transform:uppercase;letter-spacing:.06em">'+g.t+'</span></div>';
  g.projects.forEach(function(p){const k='p:'+p.id,exp=open.has(k);const kids=(p.drift?1:0)+((p.memory&&p.memory.length)?1:0)+((p.agents&&p.agents.length)?1:0)+(p.usage?1:0);
   h+='<div class="row '+(sel===k?'sel':'')+'" onclick="toggleNode(\''+escKey(k)+'\',event)">'+twig(kids>0,exp)+'<span class="ico">'+ICO.project+'</span><span class="lbl">'+esc(p.name)+'</span><span class="badge b-'+g.tier+'">'+p.tier+'</span></div>';
   if(exp){h+='<div style="margin-left:20px">';
    if(p.drift)h+=grpRow('d-'+p.id,'Drift',p.drift.map(d=>['d:'+p.id+':'+d[0],'<span class="dot d-'+d[1]+'"></span>',d[0]]));
    if(p.memory&&p.memory.length)h+=grpRow('m-'+p.id,'Memory',p.memory.map(m=>['m:'+p.id+':'+m,ICO.memory,m]));
    if(p.agents&&p.agents.length)h+=grpRow('a-'+p.id,'Agents',p.agents.map(a=>['a:'+p.id+':'+a,ICO.agent,a]));
    if(p.usage)h+=grpRow('u-'+p.id,'Usage',p.usage.map(u=>['u:'+p.id+':'+u[0],ICO.usage,u[0]+' \u00b7 '+u[1]]));h+='</div>';}});});
 tree.innerHTML=h;}
function toggleNode(k,e){if(e)e.stopPropagation();if(open.has(k))open.delete(k);else open.add(k);if(NODES[k])sel=k;renderTree();if(NODES[k])renderDetail(k,detailEl);}
function pick(k,e){if(e)e.stopPropagation();sel=k;renderTree();renderDetail(k,(sub==='abstract')?document.getElementById('absBody'):detailEl);}
function launch(l){return '<a class="launch" onclick="alert(\'Prototype \u2014 would launch: '+l+'\')">\u2197 '+l+'</a>';}
function renderDetail(k,target){const o=NODES[k];if(!o){target.innerHTML='';return;}let h='<div class="crumb"><b>'+esc(o.crumb)+'</b></div>';
 if(o.kind==='project'){const p=o.proj;h+='<h2>'+ICO.project+' '+esc(p.name)+'</h2><div class="sub mono">'+esc(p.path)+(p.stat?' \u00b7 '+esc(p.stat):'')+'</div>'+launch('open folder')+' '+launch('open in VS Code');
  if(p.drift){h+='<div class="sect">Drift vs template</div>';p.drift.forEach(function(d){h+='<div class="chip" onclick="pick(\''+escKey('d:'+p.id+':'+d[0])+'\')"><span class="dot d-'+d[1]+'"></span>'+esc(d[0])+' <span style="color:var(--faint)">'+esc(d[2]||d[1])+'</span></div>';});}
  if(p.memory&&p.memory.length){h+='<div class="sect">Memory</div><div class="grid">';p.memory.forEach(function(m){h+='<div class="tile" onclick="pick(\''+escKey('m:'+p.id+':'+m)+'\')"><div class="t mono">'+esc(m)+'</div><div class="m">note</div></div>';});h+='</div>';}
  if(p.usage){h+='<div class="sect">Token usage</div><table><tr><th>model</th><th>out</th><th>$</th></tr>';p.usage.forEach(function(u){h+='<tr style="cursor:pointer" onclick="pick(\''+escKey('u:'+p.id+':'+u[0])+'\')"><td>'+esc(u[0])+'</td><td>'+u[1]+'</td><td class="money">'+u[2]+'</td></tr>';});h+='</table>';}
  if(p.agents&&p.agents.length){h+='<div class="sect">Agents</div><div>';p.agents.forEach(function(a){h+='<span class="chip" onclick="pick(\''+escKey('a:'+p.id+':'+a)+'\')">\u2699 '+esc(a)+'</span>';});h+='</div>';}
 }else if(o.kind==='memory'){h+='<h2>'+ICO.memory+' '+esc(o.label)+'</h2><div class="sub">memory note in '+esc(o.proj.name)+'</div><div class="note">Rendered markdown preview of the note.</div>'+launch('Open in Obsidian')+' '+launch('open file');
 }else if(o.kind==='drift'){const d=o.drift;h+='<h2><span class="dot d-'+d[1]+'"></span>'+esc(o.label)+'</h2><div class="sub">'+esc(o.proj.name)+' \u00b7 verdict <b style="color:var(--yellow)">'+d[1]+'</b> '+esc(d[2]||'')+'</div><div class="note">Diff vs the ai-os-template baseline.</div>'+launch('open file')+' '+launch('git history');
 }else if(o.kind==='usage'){const u=o.usage;h+='<h2>'+ICO.usage+' '+esc(o.label)+'</h2><div class="sub">'+esc(o.proj.name)+' \u00b7 '+u[1]+' output \u00b7 '+u[2]+' equiv</div><div class="note">Per-model breakdown: input / output / cache, share, 30-day window.</div>';
 }else if(o.kind==='skill'||o.kind==='agent'||o.kind==='plugin'){h+='<h2>'+ICO[o.kind]+' '+esc(o.label)+'</h2><div class="sub">'+esc(o.crumb)+'</div><div class="note">'+(o.kind==='agent'?'Frontmatter: model pin, description, tools.':o.kind==='skill'?'SKILL.md description and triggers.':'Marketplace contents.')+'</div>'+launch('open definition');
 }else if(o.kind==='global'){h+='<h2>'+ICO.group+' Global inventory</h2><div class="sub">available to every project</div><div class="sect">Skills</div><div>'+GLOBAL.skills.map(s=>'<span class="chip" onclick="pick(\''+escKey('gs:'+s)+'\')">\u2726 '+esc(s)+'</span>').join('')+'</div><div class="sect">Agents</div><div>'+GLOBAL.agents.map(a=>'<span class="chip" onclick="pick(\''+escKey('ga:'+a)+'\')">\u2699 '+esc(a)+'</span>').join('')+'</div>';}
 target.innerHTML=h;}

/* ---------- palette ---------- */
const pal=document.getElementById('pal'),palIn=document.getElementById('palIn'),palList=document.getElementById('palList');
let palRes=[],palAct=0;
function openPal(){var eb=document.querySelector('.tabs button[data-tab="explore"]');var ep=document.getElementById('tab-explore');if(eb&&ep&&!ep.classList.contains('on'))eb.click();pal.classList.add('on');palIn.value='';palFilter('');palIn.focus();}
function closePal(){pal.classList.remove('on');}
function fuzzy(q,s){q=(q||'').toLowerCase();s=s.toLowerCase();if(!q)return true;let i=0;for(const c of s){if(c===q[i])i++;if(i===q.length)return true;}return false;}
function palFilter(q){palRes=INDEX.filter(o=>o.kind!=='group'&&(fuzzy(q,o.label)||fuzzy(q,o.crumb))).slice(0,40);palAct=0;
 palList.innerHTML=palRes.map((o,i)=>'<div class="pi '+(i===0?'act':'')+'" onclick="palGo('+i+')"><span class="ico">'+(ICO[o.kind]||'\u2022')+'</span><span class="pl"><b>'+esc(o.label)+'</b> <span>'+esc(o.crumb)+'</span></span><span class="pt">'+(o.kind||'')+'</span></div>').join('')||'<div class="pi"><span class="pl" style="color:var(--faint)">no matches</span></div>';
 document.getElementById('palCount').textContent=palRes.length+' results';}
function palMove(d){palAct=Math.max(0,Math.min(palRes.length-1,palAct+d));[...palList.children].forEach((c,i)=>c.classList.toggle('act',i===palAct));const el=palList.children[palAct];if(el)el.scrollIntoView({block:'nearest'});}
function palGo(i){const o=palRes[i];if(!o)return;closePal();
 if(sub==='abstract' && typeof focusNode==='function'){focusNode(o.key);openAbsPanel(o.key);}
 else{if(o.proj){open.add('p:'+o.proj.id);const cat={drift:'d-',memory:'m-',agent:'a-',usage:'u-'}[o.kind];if(cat)open.add(cat+o.proj.id);}if((o.crumb||'').indexOf('Global')===0)open.add('global');sel=o.key;renderTree();renderDetail(o.key,detailEl);const el=tree.querySelector('.row.sel');if(el)el.scrollIntoView({block:'center'});}}
palIn.addEventListener('input',e=>palFilter(e.target.value));
palIn.addEventListener('keydown',e=>{if(e.key==='ArrowDown'){e.preventDefault();palMove(1);}else if(e.key==='ArrowUp'){e.preventDefault();palMove(-1);}else if(e.key==='Enter'){e.preventDefault();palGo(palAct);}else if(e.key==='Escape')closePal();});
document.addEventListener('keydown',e=>{if((e.ctrlKey||e.metaKey)&&e.key.toLowerCase()==='f'){e.preventDefault();pal.classList.contains('on')?closePal():openPal();}else if(e.key==='/'&&document.activeElement.tagName!=='INPUT'){e.preventDefault();openPal();}else if(e.key==='Escape'&&pal.classList.contains('on')){closePal();}});

/* ---------- ABSTRACT: force-directed universe ---------- */
const COL={aios:'#7aa2f7',partial:'#9ece6a',misc:'#565f89'};
const KCOL={memory:'#7aa2f7',drift:'#e0af68',agent:'#9ece6a',usage:'#bb9af7',skill:'#7dcfff',plugin:'#565f89',global:'#e0af68'};
const anchors={aios:{x:-250,y:-130},partial:{x:260,y:-90},misc:{x:30,y:240},global:{x:-300,y:170}};
let unodes=[],uedges=[],nodeByKey={};
function buildUniverse(){
 unodes=[];uedges=[];nodeByKey={};let seed=1;
 function add(key,label,kind,cluster,r,parentKey){const a=anchors[cluster]||{x:0,y:0};
  const n={key:key,label:label,kind:kind,cluster:cluster,r:r,x:a.x+(Math.sin(seed*12.9)*60),y:a.y+(Math.cos(seed*78.2)*60),vx:0,vy:0,seed:seed++};
  unodes.push(n);nodeByKey[key]=n;if(parentKey)uedges.push([parentKey,key]);return n;}
 add('global','Global','global','global',10);
 GLOBAL.skills.forEach(s=>add('gs:'+s,s,'skill','global',3.2,'global'));
 GLOBAL.agents.forEach(x=>add('ga:'+x,x,'agent','global',3.2,'global'));
 DATA.forEach(g=>g.projects.forEach(p=>{let out=0;(p.usage||[]).forEach(u=>out+=parseFloat(u[1])||0);
  add('p:'+p.id,p.name,'project',g.tier,7+Math.sqrt(out)*3.2);
  (p.drift||[]).forEach(d=>add('d:'+p.id+':'+d[0],d[0],'drift',g.tier,2.6,'p:'+p.id));
  (p.memory||[]).forEach(m=>add('m:'+p.id+':'+m,m,'memory',g.tier,2.6,'p:'+p.id));
  (p.usage||[]).forEach(u=>add('u:'+p.id+':'+u[0],u[0],'usage',g.tier,2.6,'p:'+p.id));
  (p.agents||[]).forEach(x=>add('a:'+p.id+':'+x,x,'agent',g.tier,2.6,'p:'+p.id));}));
}
const cv=document.getElementById('uni');const ctx=cv.getContext('2d');
let scale=1,panx=0,pany=0,dpr=Math.min(window.devicePixelRatio||1,2);
let W=0,H=0,hover=null,drag=null,dragMoved=false,panning=false,last={x:0,y:0},down=null;
let stars=[];
function resize(){const r=cv.getBoundingClientRect();W=r.width;H=r.height;cv.width=W*dpr;cv.height=H*dpr;
 if(!stars.length)for(let i=0;i<140;i++)stars.push({x:Math.random(),y:Math.random(),a:Math.random()*0.5+0.1});}
function toWorld(mx,my){return {x:(mx-W/2-panx)/scale,y:(my-H/2-pany)/scale};}
function nodeAt(mx,my){const w=toWorld(mx,my);let best=null,bd=1e9;unodes.forEach(n=>{const dx=n.x-w.x,dy=n.y-w.y,d=Math.sqrt(dx*dx+dy*dy);if(d<Math.max(n.r+6,10)&&d<bd){bd=d;best=n;}});return best;}
function physics(){
 const n=unodes.length;
 for(let i=0;i<n;i++){const a=unodes[i];
  for(let j=i+1;j<n;j++){const b=unodes[j];let dx=a.x-b.x,dy=a.y-b.y,d2=dx*dx+dy*dy;if(d2<0.01){dx=Math.random();dy=Math.random();d2=1;}
   const d=Math.sqrt(d2);const rep=1500/d2;const fx=dx/d*rep,fy=dy/d*rep;a.vx+=fx;a.vy+=fy;b.vx-=fx;b.vy-=fy;}}
 uedges.forEach(e=>{const a=nodeByKey[e[0]],b=nodeByKey[e[1]];if(!a||!b)return;let dx=b.x-a.x,dy=b.y-a.y,d=Math.sqrt(dx*dx+dy*dy)||1;const f=(d-42)*0.02;a.vx+=dx/d*f;a.vy+=dy/d*f;b.vx-=dx/d*f;b.vy-=dy/d*f;});
 unodes.forEach(nd=>{const a=anchors[nd.cluster];if(a){nd.vx+=(a.x-nd.x)*0.006;nd.vy+=(a.y-nd.y)*0.006;}
  if(nd===drag)return;nd.vx*=0.84;nd.vy*=0.84;nd.x+=nd.vx*0.18;nd.y+=nd.vy*0.18;});
}
function draw(t){
 ctx.setTransform(dpr,0,0,dpr,0,0);ctx.clearRect(0,0,W,H);
 // starfield
 ctx.save();stars.forEach(s=>{ctx.globalAlpha=s.a*(0.6+0.4*Math.sin(t/1400+s.x*30));ctx.fillStyle='#9fb2d8';ctx.fillRect(s.x*W,s.y*H,1.4,1.4);});ctx.restore();
 ctx.translate(W/2+panx,H/2+pany);ctx.scale(scale,scale);
 // edges
 ctx.lineWidth=1/scale;uedges.forEach(e=>{const a=nodeByKey[e[0]],b=nodeByKey[e[1]];if(!a||!b)return;
  ctx.strokeStyle='rgba(122,162,247,0.10)';ctx.beginPath();ctx.moveTo(a.x,a.y);ctx.lineTo(b.x,b.y);ctx.stroke();});
 // nodes
 unodes.forEach(nd=>{const c=nd.kind==='project'?COL[nd.cluster]:(KCOL[nd.kind]||'#888');
  const pulse=0.55+0.3*Math.sin(t/700+nd.seed);const hl=(nd===hover||nd.key===sel);
  const gr=ctx.createRadialGradient(nd.x,nd.y,0,nd.x,nd.y,nd.r*(nd.kind==='project'?3.4:2.6));
  gr.addColorStop(0,c);gr.addColorStop(1,'rgba(0,0,0,0)');
  ctx.globalAlpha=(nd.kind==='project'?0.5:0.35)*pulse*(hl?1.6:1);ctx.fillStyle=gr;
  ctx.beginPath();ctx.arc(nd.x,nd.y,nd.r*(nd.kind==='project'?3.4:2.6),0,7);ctx.fill();
  ctx.globalAlpha=1;ctx.fillStyle=c;ctx.beginPath();ctx.arc(nd.x,nd.y,nd.r*(hl?1.25:1),0,7);ctx.fill();
  if(hl){ctx.strokeStyle='#fff';ctx.lineWidth=1.5/scale;ctx.stroke();}
 });
 // labels
 unodes.forEach(nd=>{const show=nd.kind==='project'||nd===hover||nd.key===sel||scale>1.7;if(!show)return;
  ctx.globalAlpha=nd.kind==='project'?0.9:0.8;ctx.fillStyle=nd.kind==='project'?'#fff':'#c3cbe0';
  ctx.font=(nd.kind==='project'?12:10.5)+'px Segoe UI';ctx.textAlign='center';
  ctx.fillText(nd.label,nd.x,nd.y-nd.r-12);});
 ctx.globalAlpha=1;
}
let uniBuilt=false;
function loop(t){if(sub==='abstract'){physics();draw(t);}requestAnimationFrame(loop);}
// interaction
cv.addEventListener('mousedown',e=>{const mx=e.offsetX,my=e.offsetY;down={x:mx,y:my};dragMoved=false;const n=nodeAt(mx,my);
 if(n){drag=n;}else{panning=true;cv.classList.add('grabbing');}last={x:mx,y:my};});
window.addEventListener('mousemove',e=>{if(sub!=='abstract')return;const r=cv.getBoundingClientRect();const mx=e.clientX-r.left,my=e.clientY-r.top;
 if(drag){const w=toWorld(mx,my);drag.x=w.x;drag.y=w.y;drag.vx=drag.vy=0;dragMoved=true;}
 else if(panning){panx+=mx-last.x;pany+=my-last.y;dragMoved=true;}
 else{hover=nodeAt(mx,my);cv.style.cursor=hover?'pointer':'grab';}
 last={x:mx,y:my};});
window.addEventListener('mouseup',e=>{const r=cv.getBoundingClientRect();const mx=e.clientX-r.left,my=e.clientY-r.top;
 if(down&&!dragMoved){const n=nodeAt(mx,my);if(n){sel=n.key;openAbsPanel(n.key);}}
 drag=null;panning=false;down=null;cv.classList.remove('grabbing');});
cv.addEventListener('wheel',e=>{e.preventDefault();const f=e.deltaY<0?1.12:0.89;const mx=e.offsetX,my=e.offsetY;
 const wx=(mx-W/2-panx)/scale,wy=(my-H/2-pany)/scale;scale=Math.max(0.3,Math.min(4,scale*f));
 panx=mx-W/2-wx*scale;pany=my-H/2-wy*scale;},{passive:false});
function focusNode(k){const n=nodeByKey[k];if(!n)return;sel=k;scale=1.5;panx=-n.x*scale;pany=-n.y*scale;}
function openAbsPanel(k){renderDetail(k,document.getElementById('absBody'));document.getElementById('absPanel').classList.add('on');}
function closeAbsPanel(){document.getElementById('absPanel').classList.remove('on');}

/* ---------- sub-mode switch ---------- */
let sub='logical';
function setSub(m){sub=m;[...document.getElementById('subSw').children].forEach(c=>c.classList.toggle('on',c.dataset.sub===m));
 document.getElementById('logical').style.display=(m==='logical')?'flex':'none';
 document.getElementById('abstract').style.display=(m==='abstract')?'block':'none';
 if(m==='abstract'){resize();if(!uniBuilt){buildUniverse();uniBuilt=true;}}}
document.getElementById('subSw').addEventListener('click',e=>{const b=e.target.closest('button');if(b)setSub(b.dataset.sub);});
window.addEventListener('resize',()=>{if(sub==='abstract')resize();});

renderTree();renderDetail(sel,detailEl);
document.getElementById('absLegend').innerHTML=
 '<span class="lg"><i style="background:#7aa2f7"></i>AI OS project</span><span class="lg"><i style="background:#9ece6a"></i>Partial project</span><span class="lg"><i style="background:#565f89"></i>Misc</span>'+
 '<span class="lg"><i style="background:#e0af68"></i>drift</span><span class="lg"><i style="background:#bb9af7"></i>usage</span><span class="lg"><i style="background:#7dcfff"></i>skill</span>';
requestAnimationFrame(loop);
'@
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
    [void]$sb.AppendLine('<button data-tab="universe">Universe</button>')
    [void]$sb.AppendLine('</nav>')
    [void]$sb.AppendLine('<div class="tab-pane on" id="tab-overview">')
    if ($null -ne $Model.GlobalTokenStats) {
        [void]$sb.AppendLine((New-UsagePanelHtml -TokenStats $Model.GlobalTokenStats))
    }
    if ($null -ne $Model.PSObject.Properties['UsageTimeframes'] -and $null -ne $Model.UsageTimeframes) {
        [void]$sb.AppendLine((New-UsageTimeframesHtml -Buckets $Model.UsageTimeframes))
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
    [void]$sb.AppendLine('<div class="tab-pane" id="tab-explore">')
    [void]$sb.AppendLine('<script type="application/json" id="ai-os-index">')
    [void]$sb.AppendLine((New-ObjectIndexJson -Model $Model))
    [void]$sb.AppendLine('</script>')
    [void]$sb.AppendLine('<div class="sub-toggle" id="subSw">')
    [void]$sb.AppendLine('<button class="on" data-sub="logical">&#9713; Logical</button>')
    [void]$sb.AppendLine('<button data-sub="abstract">&#10039; Abstract</button>')
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<div id="explore-main">')
    [void]$sb.AppendLine('<div id="logical">')
    [void]$sb.AppendLine('<aside id="exp-sidebar">')
    [void]$sb.AppendLine('<div class="searchbox" id="exp-search" onclick="openPal()">&#128269; Search everything&#8230; <span style="flex:1"></span><span class="kbd">Ctrl F</span></div>')
    [void]$sb.AppendLine('<div id="tree"></div>')
    [void]$sb.AppendLine('</aside>')
    [void]$sb.AppendLine('<section class="exp-detail" id="exp-detail"></section>')
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<div id="abstract">')
    [void]$sb.AppendLine('<canvas id="uni"></canvas>')
    [void]$sb.AppendLine('<div id="absLegend"></div>')
    [void]$sb.AppendLine('<div id="absHint">drag to pan &#183; scroll to zoom &#183; click a node to open it &#183; drag a node to pull it</div>')
    [void]$sb.AppendLine('<div id="absPanel"><span class="x" onclick="closeAbsPanel()">&#10005;</span><div id="absBody"></div></div>')
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<div id="pal" onclick="if(event.target===this)closePal()">')
    [void]$sb.AppendLine('<div class="palbox">')
    [void]$sb.AppendLine('<input id="palIn" placeholder="Jump to a project, memory note, skill, agent, drift file&#8230;" autocomplete="off">')
    [void]$sb.AppendLine('<div id="palList"></div>')
    [void]$sb.AppendLine('<div class="palfoot"><span><span class="kbd">&#8593;&#8595;</span></span><span><span class="kbd">&#8629;</span> open</span><span><span class="kbd">esc</span></span><span style="flex:1"></span><span id="palCount"></span></div>')
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<script>')
    [void]$sb.AppendLine((Get-ExploreJs))
    [void]$sb.AppendLine('</script>')
    [void]$sb.AppendLine('</div>')  # close #tab-explore
    [void]$sb.AppendLine('<div class="tab-pane" id="tab-research">')
    [void]$sb.AppendLine((New-ResearchPane -Research $Model.Research))
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<div class="tab-pane" id="tab-universe">')
    [void]$sb.AppendLine((New-UniversePane -Model $Model))
    [void]$sb.AppendLine('</div>')
    [void]$sb.AppendLine('<script>')
    [void]$sb.AppendLine(@'
document.querySelector('.tabs').addEventListener('click',function(e){var b=e.target.closest('button');if(!b)return;var t=b.dataset.tab;var i;var btns=document.querySelectorAll('.tabs button');for(i=0;i<btns.length;i++){btns[i].classList.toggle('on',btns[i].dataset.tab===t);}var panes=document.querySelectorAll('.tab-pane');for(i=0;i<panes.length;i++){panes[i].classList.toggle('on',panes[i].id==='tab-'+t);}});
'@)
    [void]$sb.AppendLine('</script>')
    [void]$sb.AppendLine('</body></html>')
    return $sb.ToString()
}

function New-UniversePane {
    # Additive "Universe" tab: a floating-panel mission-control around a 3D node
    # brain. Self-contained; all CSS scoped under #tab-universe, all ids univ*,
    # engine in an IIFE. Data is the representative AI OS taxonomy (real Collect/
    # Drift wiring is the deeper v4 step). Never touches other tabs.
    param($Model)
    $brain = Get-BrainModel -Instance $Model
    $brainJson = $brain | ConvertTo-Json -Depth 30 -Compress
    # Same double-replace guard as New-ObjectIndexJson: ConvertTo-Json (PS 5.1)
    # always JSON-escapes a bare '<' to <, so a literal '</' never survives
    # serialization today -- the first replace targets the escaped form PowerShell
    # actually emits; the second is defense-in-depth against a literal '<' ever
    # reaching this string. Both guarantee the result is safe to inline in a
    # <script> block.
    $brainJson = ($brainJson -replace '\\u003c/', '<\/') -replace '</', '<\/'
    $fontCss = Get-BrainFontCss
    return (@'
<style>
'@ + $fontCss + @'
</style>
<style>
#tab-universe .univ-stage{position:relative;height:74vh;min-height:520px;border:1px solid var(--line);
  border-radius:12px;overflow:hidden;background:radial-gradient(circle at 50% 42%,#101726 0%,#0a0e18 68%,#080a11 100%);}
#tab-universe canvas{position:absolute;inset:0;width:100%;height:100%;cursor:grab;touch-action:none;display:block;}
#tab-universe canvas.grab{cursor:grabbing;}
#tab-universe .univ-hint{position:absolute;left:14px;bottom:10px;font:11px Consolas,monospace;color:var(--faint);pointer-events:none;z-index:2;}
#tab-universe .univ-dock{position:absolute;top:12px;left:50%;transform:translateX(-50%);display:flex;gap:5px;
  background:rgba(16,22,34,.74);border:1px solid var(--line);border-radius:9px;padding:4px;z-index:6;}
#tab-universe .univ-dock button{background:none;border:0;color:var(--dim);font:11px Consolas,monospace;padding:5px 10px;border-radius:6px;cursor:pointer;}
#tab-universe .univ-dock button.off{opacity:.38;}
#tab-universe .univ-dock button:hover{color:var(--white);}
#tab-universe .univ-pan{position:absolute;width:210px;background:rgba(20,27,40,.92);border:1px solid var(--line);
  border-radius:10px;z-index:5;box-shadow:0 12px 34px rgba(0,0,0,.42);font-size:12px;}
#tab-universe .univ-pan-head{display:flex;align-items:center;gap:6px;padding:8px 10px;cursor:move;border-bottom:1px solid var(--line);user-select:none;}
#tab-universe .univ-pan-head .t{font:10px Consolas,monospace;letter-spacing:.13em;text-transform:uppercase;color:var(--faint);flex:1;}
#tab-universe .univ-pan-head button{background:none;border:0;color:var(--dim);cursor:pointer;font-size:12px;line-height:1;padding:2px 5px;border-radius:4px;}
#tab-universe .univ-pan-head button:hover{color:var(--white);background:var(--card2);}
#tab-universe .univ-pan-body{padding:10px 12px;max-height:44vh;overflow:auto;scrollbar-width:thin;scrollbar-color:rgba(120,140,170,.32) transparent;}
#tab-universe .univ-pan-body::-webkit-scrollbar{width:6px;height:6px;}
#tab-universe .univ-pan-body::-webkit-scrollbar-track{background:transparent;}
#tab-universe .univ-pan-body::-webkit-scrollbar-thumb{background:rgba(120,140,170,.26);border-radius:6px;}
#tab-universe .univ-pan-body::-webkit-scrollbar-thumb:hover{background:rgba(150,172,205,.5);}
#tab-universe .univ-pan.collapsed .univ-pan-body{display:none;}
#tab-universe .univ-pan.hidden{display:none;}
#tab-universe .univ-seg{display:flex;gap:3px;background:var(--card2);border-radius:7px;padding:3px;margin-bottom:8px;}
#tab-universe .univ-seg button{flex:1;background:none;border:0;color:var(--dim);font:11px Consolas,monospace;padding:5px;border-radius:5px;cursor:pointer;}
#tab-universe .univ-seg button.on{background:var(--card);color:var(--white);}
#tab-universe .univ-btn{background:var(--card2);border:1px solid var(--line);color:var(--dim);font:11px Consolas,monospace;
  padding:5px 9px;border-radius:6px;cursor:pointer;margin:0 4px 4px 0;}
#tab-universe .univ-btn.on{color:var(--white);border-color:var(--blue);}
#tab-universe .univ-lay{display:flex;align-items:center;gap:8px;padding:3px 0;color:var(--dim);cursor:pointer;}
#tab-universe .univ-lay:hover{color:var(--text);}
#tab-universe .univ-lay.off{opacity:.35;}
#tab-universe .univ-lay .sw{width:10px;height:10px;border-radius:50%;flex:none;box-shadow:0 0 8px currentColor;}
#tab-universe .univ-lay .ct{margin-left:auto;font:10px Consolas,monospace;color:var(--faint);}
#tab-universe .univ-sub{font:9px Consolas,monospace;letter-spacing:.14em;text-transform:uppercase;color:var(--faint);margin:10px 0 6px;}
#tab-universe .univ-prov{display:flex;align-items:center;gap:8px;padding:2px 0;color:var(--dim);font-size:11px;}
#tab-universe .univ-prov .mk{width:12px;height:12px;border-radius:50%;flex:none;background:#39405c;}
#tab-universe .univ-prov .mk.added{background:#2a2f45;box-shadow:0 0 0 2px #f4f7ff;}
#tab-universe .univ-prov .mk.modified{background:#2a2f45;box-shadow:0 0 0 2px var(--yellow);}
#tab-universe .univ-row{display:flex;justify-content:space-between;gap:10px;padding:6px 0;border-bottom:1px solid var(--line);}
#tab-universe .univ-row .k{color:var(--dim);} #tab-universe .univ-row .v{font-family:Consolas,monospace;color:var(--text);}
#tab-universe .univ-note{font-size:11px;color:var(--faint);line-height:1.55;margin-top:10px;}
#tab-universe .univ-dname{font-size:17px;font-weight:600;color:var(--white);margin:2px 0 6px;}
#tab-universe .univ-dcat{font:10px Consolas,monospace;letter-spacing:.1em;text-transform:uppercase;color:var(--dim);display:flex;align-items:center;gap:7px;}
#tab-universe .univ-dcat .sw{width:8px;height:8px;border-radius:50%;}
#tab-universe .univ-chips{display:flex;gap:8px;flex-wrap:wrap;}
#tab-universe .univ-chip{display:flex;flex-direction:column;gap:2px;padding:6px 12px;border:1px solid var(--line);border-radius:8px;background:var(--card2);}
#tab-universe .univ-chip .n{font:15px Consolas,monospace;color:var(--white);}
#tab-universe .univ-chip .l{font-size:9px;letter-spacing:.09em;text-transform:uppercase;color:var(--faint);}
</style>
<div class="univ-stage" id="univStage">
  <script type="application/json" id="univ-brain">
'@ + $brainJson + @'
</script>
  <canvas id="univCv"></canvas>
  <div class="univ-dock" id="univDock">
    <button data-p="univControls">Controls</button>
    <button data-p="univLegend">Legend</button>
    <button data-p="univInspect">Inspector</button>
    <button data-p="univStats">Stats</button>
  </div>
  <div class="univ-pan" id="univControls"><div class="univ-pan-head"><span class="t">Controls</span><button data-act="collapse" title="collapse">&#9662;</button><button data-act="close" title="close">&#10005;</button></div><div class="univ-pan-body" id="univControlsB"></div></div>
  <div class="univ-pan" id="univLegend"><div class="univ-pan-head"><span class="t">Legend</span><button data-act="collapse" title="collapse">&#9662;</button><button data-act="close" title="close">&#10005;</button></div><div class="univ-pan-body" id="univLegendB"></div></div>
  <div class="univ-pan" id="univInspect"><div class="univ-pan-head"><span class="t">Inspector</span><button data-act="collapse" title="collapse">&#9662;</button><button data-act="close" title="close">&#10005;</button></div><div class="univ-pan-body" id="univInspectB"></div></div>
  <div class="univ-pan" id="univStats"><div class="univ-pan-head"><span class="t">Stats</span><button data-act="collapse" title="collapse">&#9662;</button><button data-act="close" title="close">&#10005;</button></div><div class="univ-pan-body" id="univStatsB"></div></div>
  <div class="univ-hint">drag to rotate &#183; scroll to zoom &#183; click a node &#183; drag panel headers to move &#183; toolbar toggles panels</div>
</div>
<script>
(function(){
  "use strict";
  var RM=matchMedia("(prefers-reduced-motion:reduce)").matches;
  var $=function(id){return document.getElementById(id);};
  function hexA(hex,a){var h=hex.replace("#","");var n=parseInt(h,16);a=Math.max(0,Math.min(1,a));
    return "rgba("+((n>>16)&255)+","+((n>>8)&255)+","+(n&255)+","+a.toFixed(3)+")";}
  // ---- consume the real brain model emitted by New-UniversePane (data-driven) ----
  var ROOT=JSON.parse($("univ-brain").textContent);   // {nodes,edges} with spine/growth/commons
  var RSZ={spine:9,growth:5.4,commons:13};
  var KCOL={memory:"#4ecb8d",capability:"#5aa0ff",project:"#b98cff"};
  var stage=$("univStage"),cv=$("univCv"),ctx=cv.getContext("2d");
  var G=null,curModel=ROOT,stack=[];
  var ay=.6,ax=-.32,zoom=1,spin=!RM,sel=null,hov=null,t=0,scr=[];
  var W=0,H=0,DPR=1,lastW=-1,lastH=-1,placed=false;
  var focal=620,cam=620;
  var kindOn={memory:true,capability:true,project:true};
  function normalize(model){
    var nodes=model.nodes.map(function(n){
      return {id:n.id,cls:n.cls,kind:n.kind,label:n.label,sub:n.sub||"",
        p:(n.pos||[0,0,0]).slice(),fixed:!!n.fixed,color:n.color||"#c9cee6",
        bind:n.bind||{},prov:n.prov,origin:n.origin,children:n.children||null,r:RSZ[n.cls]||6};
    });
    var idx={};nodes.forEach(function(n,i){idx[n.id]=i;});
    var edges=[];(model.edges||[]).forEach(function(e){
      if(idx[e.a]!=null&&idx[e.b]!=null)edges.push({ai:idx[e.a],bi:idx[e.b],type:e.type});});
    // seed growth positions organically around their attach organ (spine is fixed)
    var gi=0;
    nodes.forEach(function(n){
      if(n.cls==="growth"){var organ=null,k;
        for(k=0;k<edges.length;k++){if(edges[k].type==="attach"&&nodes[edges[k].bi]===n){organ=nodes[edges[k].ai];break;}}
        if(!organ)organ=nodes[idx["spine:manifest"]]||nodes[0];
        var a=organ.p,kk=gi++,ang=kk*2.399963,rad=62+(kk%6)*13;
        n.p=[a[0]+Math.cos(ang)*rad,a[1]+Math.sin(ang)*rad*0.55,a[2]+Math.sin(ang*1.7)*rad];}
    });
    return {nodes:nodes,edges:edges,idx:idx};
  }
  function load(model){G=normalize(model);}
  function resetView(){ay=.6;ax=-.32;zoom=1;sel=null;}
  load(ROOT);
  function resize(){var r=stage.getBoundingClientRect();W=r.width;H=r.height;DPR=Math.min(devicePixelRatio||1,2);
    if(W!==lastW||H!==lastH){cv.width=W*DPR;cv.height=H*DPR;ctx.setTransform(DPR,0,0,DPR,0,0);lastW=W;lastH=H;}}
  function project(p){var cY=Math.cos(ay),sY=Math.sin(ay),cX=Math.cos(ax),sX=Math.sin(ax);
    var x1=p[0]*cY-p[2]*sY,z1=p[0]*sY+p[2]*cY,y1=p[1],y2=y1*cX-z1*sX,z2=y1*sX+z1*cX,s=focal/(focal+z2+cam);
    return {x:W/2+x1*s*zoom,y:H/2+y2*s*zoom,z:z2,s:s};}
  function vis(nd){if(nd.cls==="growth"&&kindOn[nd.kind]===false)return false;return true;}
  function ecol(type,nb,na,s){if(type==="axis")return hexA("#6b7280",.5*Math.max(.3,s));
    if(type==="lineage")return hexA("#c9a24a",.5*Math.max(.25,s));
    return hexA((nb&&nb.color)||(na&&na.color)||"#8890b0",.18*Math.max(.25,s));}
  function frame(){requestAnimationFrame(frame);resize();if(W<10){return;}
    if(!placed){layoutPanels();placed=true;}
    t++;if(spin)ay+=.0016;var bob=RM?0:Math.sin(t*.006)*5;ctx.clearRect(0,0,W,H);
    var nodes=G.nodes,edges=G.edges,i;
    for(i=0;i<nodes.length;i++)scr[i]=project([nodes[i].p[0],nodes[i].p[1]+bob,nodes[i].p[2]]);
    edges.forEach(function(e){var na=nodes[e.ai],nb=nodes[e.bi];if(!vis(na)||!vis(nb))return;var pa=scr[e.ai],pb=scr[e.bi];
      ctx.strokeStyle=ecol(e.type,nb,na,(pa.s+pb.s)/2);ctx.lineWidth=1;
      if(e.type==="lineage")ctx.setLineDash([4,4]);
      ctx.beginPath();ctx.moveTo(pa.x,pa.y);ctx.lineTo(pb.x,pb.y);ctx.stroke();ctx.setLineDash([]);});
    var order=[];for(i=0;i<nodes.length;i++)if(vis(nodes[i]))order.push(i);
    order.sort(function(a,b){return scr[b].z-scr[a].z;});
    order.forEach(function(i){var nd=nodes[i],p=scr[i],col=nd.color||"#c9cee6",r=nd.r*p.s*zoom;if(r<1)r=1;
      var depth=Math.max(.35,Math.min(1,(p.s-.55)/.9)),hi=(hov===i||sel===i);
      var amb=(nd.cls==="commons")?.5:1,gR=r*(nd.cls==="spine"?3.4:nd.cls==="commons"?5:3);
      var g=ctx.createRadialGradient(p.x,p.y,0,p.x,p.y,gR);g.addColorStop(0,hexA(col,.5*depth*amb));g.addColorStop(1,hexA(col,0));
      ctx.fillStyle=g;ctx.beginPath();ctx.arc(p.x,p.y,gR,0,7);ctx.fill();
      ctx.fillStyle=hexA(col,(.85*depth+.15)*amb);ctx.beginPath();ctx.arc(p.x,p.y,r,0,7);ctx.fill();
      if(nd.prov==="from-commons"){ctx.strokeStyle=hexA("#c9a24a",.85*depth+.1);ctx.lineWidth=1.4;ctx.setLineDash([3,3]);
        ctx.beginPath();ctx.arc(p.x,p.y,r+3.5,0,7);ctx.stroke();ctx.setLineDash([]);}
      if(hi){ctx.strokeStyle=hexA("#ffffff",.9);ctx.lineWidth=1.5;ctx.beginPath();ctx.arc(p.x,p.y,r+7,0,7);ctx.stroke();}
      if(nd.cls!=="growth"||hi){ctx.font=(nd.cls==="spine"?"600 12px ":"11px ")+"'JetBrains Mono',Consolas,monospace";
        ctx.fillStyle=hexA(nd.cls==="spine"?"#e8eaf2":"#d6dbf0",Math.max(.5,depth));ctx.textAlign="center";ctx.fillText(nd.label,p.x,p.y-r-8);}
      p._r=r;});
  }
  requestAnimationFrame(frame);

  var drag=false,mv=0,lx=0,ly=0;
  cv.addEventListener("pointerdown",function(e){drag=true;mv=0;lx=e.clientX;ly=e.clientY;cv.classList.add("grab");cv.setPointerCapture(e.pointerId);});
  cv.addEventListener("pointermove",function(e){var rc=cv.getBoundingClientRect();
    if(drag){var dx=e.clientX-lx,dy=e.clientY-ly;lx=e.clientX;ly=e.clientY;mv+=Math.abs(dx)+Math.abs(dy);ay+=dx*.005;ax+=dy*.005;ax=Math.max(-1.35,Math.min(1.35,ax));}
    else{hov=pick(e.clientX-rc.left,e.clientY-rc.top);cv.style.cursor=(hov!=null)?"pointer":"grab";}});
  cv.addEventListener("pointerup",function(e){drag=false;cv.classList.remove("grab");var rc=cv.getBoundingClientRect();
    if(mv<6){var i=pick(e.clientX-rc.left,e.clientY-rc.top);
      if(i!=null){var nd=G.nodes[i];if(nd.kind==="project"&&nd.children){stack.push(curModel);curModel=nd.children;load(curModel);resetView();refreshPanels();return;}selectNode(i);}
      else showOverview();}});
  cv.addEventListener("wheel",function(e){e.preventDefault();zoom*=(1-e.deltaY*.0012);zoom=Math.max(.55,Math.min(2.6,zoom));},{passive:false});
  function pick(mx,my){var best=null,bd=1e9;for(var i=0;i<G.nodes.length;i++){var p=scr[i];if(!p||!vis(G.nodes[i]))continue;var d=Math.sqrt((p.x-mx)*(p.x-mx)+(p.y-my)*(p.y-my)),hit=(p._r||3)+9;if(d<hit&&d<bd){bd=d;best=i;}}return best;}

  function esc(s){return (s+"").replace(/&/g,"&amp;").replace(/</g,"&lt;").replace(/>/g,"&gt;");}
  function bindStr(b){if(!b)return "";var k=b.file||b.repo||b.remote||b.entry;return k?(""+k):"";}
  function cnt(fn){return G.nodes.filter(fn).length;}
  function fillControls(){
    var h="";
    if(stack.length)h+='<button class="univ-btn on" data-a="back">&#8249; Back to parent</button>';
    h+='<button class="univ-btn'+(spin?" on":"")+'" data-a="spin">Spin</button>';
    h+='<button class="univ-btn" data-a="reset">Reset view</button>';
    $("univControlsB").innerHTML=h;
  }
  function fillLegend(){
    var rows=[["spine","Spine (fixed)","#6b7280",null],["memory","Memory","#4ecb8d","memory"],
      ["capability","Capabilities","#5aa0ff","capability"],["project","Projects","#b98cff","project"],
      ["commons","Commons","#c9a24a",null]];
    var h="";
    rows.forEach(function(r){
      var c=(r[3]==null)?cnt(function(n){return r[0]==="spine"?n.cls==="spine":n.cls==="commons";}):cnt(function(n){return n.kind===r[3];});
      var off=(r[3]&&kindOn[r[3]]===false)?" off":"",dl=r[3]?(' data-k="'+r[3]+'"'):"";
      h+='<div class="univ-lay'+off+'"'+dl+' style="color:'+r[2]+'"><span class="sw" style="background:'+r[2]+'"></span><span style="color:var(--dim)">'+r[1]+'</span><span class="ct">'+c+'</span></div>';});
    h+='<div class="univ-note">Spine is identical in every AI OS. Growth is yours. A gold dashed ring + thread marks what came from the Commons.</div>';
    $("univLegendB").innerHTML=h;
    var lb=$("univLegendB"),els=lb.querySelectorAll(".univ-lay[data-k]"),i;
    for(i=0;i<els.length;i++){(function(el){el.onclick=function(){var k=el.getAttribute("data-k");kindOn[k]=!kindOn[k];el.classList.toggle("off",!kindOn[k]);};})(els[i]);}
  }
  function row(k,v){return '<div class="univ-row"><span class="k">'+esc(k)+'</span><span class="v">'+esc(v)+'</span></div>';}
  function showOverview(){sel=null;
    var scope=stack.length?"This project":"This AI OS";
    var h='<div class="univ-sub">'+scope+'</div>'+row("Spine organs",cnt(function(n){return n.cls==="spine";}))+
      row("Memory entries",cnt(function(n){return n.kind==="memory";}))+row("Capabilities",cnt(function(n){return n.kind==="capability";}))+
      row("Projects",cnt(function(n){return n.kind==="project";}))+
      '<div class="univ-note">The spine is fixed and identical everywhere. Click a spine organ to see the file it binds to; click a project to drill into its own brain.</div>';
    $("univInspectB").innerHTML=h;
  }
  function selectNode(i){sel=i;var nd=G.nodes[i];
    var lab=nd.cls==="spine"?"Spine":nd.cls==="commons"?"Commons":(nd.kind.charAt(0).toUpperCase()+nd.kind.slice(1));
    var h='<div class="univ-dcat"><span class="sw" style="background:'+nd.color+'"></span>'+esc(lab)+(nd.fixed?" &#183; fixed":"")+'</div>';
    h+='<div class="univ-dname">'+esc(nd.label)+'</div>';
    if(nd.sub)h+='<div class="univ-note" style="margin:2px 0 8px">'+esc(nd.sub)+'</div>';
    var b=bindStr(nd.bind);if(b)h+='<div class="univ-row"><span class="k">binds</span><span class="v" style="font-size:11px">'+esc(b)+'</span></div>';
    if(nd.origin)h+='<div class="univ-row"><span class="k">lineage</span><span class="v" style="color:#c9a24a">from the Commons</span></div>';
    if(nd.kind==="project"&&nd.children)h+='<div class="univ-note" style="margin-top:8px">Click this node in the map to drill into its brain.</div>';
    $("univInspectB").innerHTML=h;
  }
  function fillStats(){
    var chips=[["Spine",cnt(function(n){return n.cls==="spine";})],["Memory",cnt(function(n){return n.kind==="memory";})],
      ["Caps",cnt(function(n){return n.kind==="capability";})],["Projects",cnt(function(n){return n.kind==="project";})]];
    $("univStatsB").innerHTML='<div class="univ-chips">'+chips.map(function(c){return '<div class="univ-chip"><span class="n">'+c[1]+'</span><span class="l">'+c[0]+'</span></div>';}).join("")+'</div>';
  }
  function refreshPanels(){fillControls();fillLegend();showOverview();fillStats();}

  // controls delegation
  $("univControlsB").addEventListener("click",function(e){var b=e.target.closest("button");if(!b)return;var a=b.dataset.a;
    if(a==="back"){if(stack.length){curModel=stack.pop();load(curModel);resetView();refreshPanels();}}
    else if(a==="spin"){spin=!spin;b.classList.toggle("on",spin);}
    else if(a==="reset"){resetView();}});

  // floating panels: drag, collapse, close, dock toggle
  function panels(){return ["univControls","univLegend","univInspect","univStats"];}
  function layoutPanels(){var pad=12,rw=222;
    place2("univControls",pad,46);place2("univLegend",pad,Math.min(H-176,262));
    place2("univInspect",Math.max(pad,W-rw),46);place2("univStats",Math.max(pad,W-rw),Math.max(120,H-132));}
  function place2(id,x,y){var el=$(id);el.style.left=x+"px";el.style.top=y+"px";}
  function startDrag(head,pan){head.addEventListener("pointerdown",function(e){if(e.target.closest("button"))return;
    var r=pan.getBoundingClientRect(),sr=stage.getBoundingClientRect(),ox=e.clientX-r.left,oy=e.clientY-r.top;
    head.setPointerCapture(e.pointerId);
    function mm(ev){var x=ev.clientX-sr.left-ox,y=ev.clientY-sr.top-oy;
      x=Math.max(0,Math.min(sr.width-r.width,x));y=Math.max(0,Math.min(sr.height-r.height,y));pan.style.left=x+"px";pan.style.top=y+"px";}
    function mu(){head.releasePointerCapture(e.pointerId);head.removeEventListener("pointermove",mm);head.removeEventListener("pointerup",mu);}
    head.addEventListener("pointermove",mm);head.addEventListener("pointerup",mu);});}
  panels().forEach(function(id){var pan=$(id),head=pan.querySelector(".univ-pan-head");startDrag(head,pan);
    head.addEventListener("click",function(e){var b=e.target.closest("button");if(!b)return;
      if(b.dataset.act==="collapse"){pan.classList.toggle("collapsed");b.innerHTML=pan.classList.contains("collapsed")?"&#9656;":"&#9662;";}
      else if(b.dataset.act==="close"){pan.classList.add("hidden");dockBtn(id).classList.add("off");}});});
  function dockBtn(id){return $("univDock").querySelector('button[data-p="'+id+'"]');}
  $("univDock").addEventListener("click",function(e){var b=e.target.closest("button");if(!b)return;var pan=$(b.dataset.p);
    var hidden=pan.classList.toggle("hidden");b.classList.toggle("off",hidden);});

  refreshPanels();
})();
</script>
'@)
}

function New-UsageTimeframesHtml {
    # Additive "Usage over time" chart: a granularity toggle over horizontal
    # stacked bars (one per period), each segmented by model share. Bar length =
    # total output tokens (scaled to the busiest bucket in that frame).
    param($Buckets)
    if ($null -eq $Buckets -or @($Buckets.frames).Count -eq 0) { return '' }
    $hasAny = $false
    foreach ($f in @($Buckets.frames)) { if (@($f.bars).Count -gt 0) { $hasAny = $true; break } }
    if (-not $hasAny) { return '' }

    $sb = New-Object System.Text.StringBuilder
    [void]$sb.AppendLine('<div class="section-title">Usage over time</div>')
    [void]$sb.AppendLine('<div class="uf" id="usage-frames">')

    [void]$sb.AppendLine('<div class="uf-legend">')
    foreach ($m in @($Buckets.models)) {
        [void]$sb.AppendLine(('<span class="uf-key"><span class="uf-dot" style="background:{0}"></span>{1}</span>' -f $m.color, (Get-HtmlEscaped $m.label)))
    }
    [void]$sb.AppendLine('</div>')

    [void]$sb.AppendLine('<div class="uf-toggle" role="tablist">')
    $first = $true
    foreach ($f in @($Buckets.frames)) {
        $on = ''; if ($first) { $on = ' on' }; $first = $false
        [void]$sb.AppendLine(('<button class="uf-tab{0}" data-frame="{1}">{2}</button>' -f $on, $f.id, (Get-HtmlEscaped $f.label)))
    }
    [void]$sb.AppendLine('</div>')

    $first = $true
    foreach ($f in @($Buckets.frames)) {
        $on = ''; if ($first) { $on = ' on' }; $first = $false
        [void]$sb.AppendLine(('<div class="uf-frame{0}" id="uf-{1}">' -f $on, $f.id))
        $bars = @($f.bars)
        if ($bars.Count -eq 0) {
            [void]$sb.AppendLine('<div class="uf-empty">no usage recorded in this range</div>')
        } else {
            $max = [long]0
            foreach ($b in $bars) { if ([long]$b.total -gt $max) { $max = [long]$b.total } }
            if ($max -le 0) { $max = 1 }
            foreach ($b in $bars) {
                $w = [math]::Round([long]$b.total / [double]$max * 100, 2)
                [void]$sb.AppendLine('<div class="uf-bar">')
                [void]$sb.AppendLine(('<span class="uf-lab">{0}</span>' -f (Get-HtmlEscaped $b.label)))
                [void]$sb.AppendLine(('<span class="uf-track"><span class="uf-fill" style="width:{0}%">' -f $w))
                foreach ($s in @($b.segs)) {
                    $tip = ('{0} - {1}% ({2})' -f $s.label, $s.pct, (Format-TokenCount $s.out))
                    [void]$sb.AppendLine(('<span class="uf-seg" style="width:{0}%;background:{1}" title="{2}"></span>' -f $s.pct, $s.color, (Get-HtmlEscaped $tip)))
                }
                [void]$sb.AppendLine('</span></span>')
                [void]$sb.AppendLine(('<span class="uf-tot">{0}</span>' -f (Format-TokenCount $b.total)))
                [void]$sb.AppendLine('</div>')
            }
        }
        [void]$sb.AppendLine('</div>')
    }
    [void]$sb.AppendLine('<div class="usage-note">bar length = total output tokens in the period (scaled to the busiest); each colour is one model&#39;s share.</div>')
    [void]$sb.AppendLine('<script>(function(){var uf=document.getElementById(''usage-frames'');if(!uf)return;uf.querySelector(''.uf-toggle'').addEventListener(''click'',function(e){var b=e.target.closest(''button'');if(!b)return;var id=b.dataset.frame,i;var t=uf.querySelectorAll(''.uf-tab'');for(i=0;i<t.length;i++)t[i].classList.toggle(''on'',t[i].dataset.frame===id);var fr=uf.querySelectorAll(''.uf-frame'');for(i=0;i<fr.length;i++)fr[i].classList.toggle(''on'',fr[i].id===''uf-''+id);});})();</script>')
    [void]$sb.AppendLine('</div>')
    return $sb.ToString()
}
