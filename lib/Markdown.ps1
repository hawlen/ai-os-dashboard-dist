# Minimal markdown -> HTML for memory docs. Anything unrecognized renders as
# an escaped paragraph -- output must never break the page.

function Get-HtmlEscaped {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return ((($Text -replace '&', '&amp;') -replace '<', '&lt;') -replace '>', '&gt;')
}

function Test-SafeHref {
    param([string]$Url)
    # Allowlist of schemes safe to place in an href. Anything carrying an
    # explicit scheme outside this set (javascript:, data:, vbscript:, ...) is
    # rejected so a poisoned memory-doc link can't smuggle script into the local
    # dashboard. Schemeless URLs -- relative paths and #anchors -- are safe.
    # The link regex already forbids whitespace in the URL (no tab/newline
    # scheme-splitting bypass) and '&' is pre-escaped (no entity obfuscation),
    # so a literal scheme prefix is the only vector this needs to catch.
    if ([string]::IsNullOrEmpty($Url)) { return $false }
    $u = $Url.Trim().ToLowerInvariant()
    if ($u -match '^[a-z][a-z0-9+.-]*:') { return ($u -match '^(https?|obsidian|mailto):') }
    return $true
}

function Convert-InlineMarkdown {
    param([string]$Text)
    $t = Get-HtmlEscaped $Text
    $t = [regex]::Replace($t, '\*\*(.+?)\*\*', '<strong>$1</strong>')
    $t = [regex]::Replace($t, '`([^`]+)`', '<code>$1</code>')
    $t = [regex]::Replace($t, '\[([^\]]+)\]\(([^)\s]+)\)', {
        param($m)
        $url = $m.Groups[2].Value
        if (Test-SafeHref $url) {
            '<a href="' + ($url -replace '"', '&quot;') + '">' + $m.Groups[1].Value + '</a>'
        } else {
            $m.Groups[1].Value   # unsafe scheme -> render the link text only, no href
        }
    })
    return $t
}

function ConvertTo-DashHtml {
    param([string]$Markdown)
    if ([string]::IsNullOrEmpty($Markdown)) { return '' }
    $out = New-Object System.Collections.Generic.List[string]
    $inCode = $false
    $listTag = $null
    foreach ($line in ($Markdown -split "`r?`n")) {
        if ($line -match '^```') {
            if ($inCode) { $out.Add('</code></pre>'); $inCode = $false }
            else {
                if ($listTag) { $out.Add("</$listTag>"); $listTag = $null }
                $out.Add('<pre><code>')
                $inCode = $true
            }
            continue
        }
        if ($inCode) { $out.Add((Get-HtmlEscaped $line)); continue }
        if ($line -match '^(#{1,4})\s+(.*)$') {
            if ($listTag) { $out.Add("</$listTag>"); $listTag = $null }
            $level = $Matches[1].Length + 1
            $out.Add(('<h{0}>{1}</h{0}>' -f $level, (Convert-InlineMarkdown $Matches[2])))
            continue
        }
        if ($line -match '^\s*[-*]\s+(.*)$') {
            if ($listTag -ne 'ul') {
                if ($listTag) { $out.Add("</$listTag>") }
                $out.Add('<ul>'); $listTag = 'ul'
            }
            $out.Add('<li>' + (Convert-InlineMarkdown $Matches[1]) + '</li>')
            continue
        }
        if ($line -match '^\s*(\d+)\.\s+(.*)$') {
            if ($listTag -ne 'ol') {
                if ($listTag) { $out.Add("</$listTag>") }
                if ($Matches[1] -ne '1') { $out.Add('<ol start="' + $Matches[1] + '">') }
                else { $out.Add('<ol>') }
                $listTag = 'ol'
            }
            $out.Add('<li>' + (Convert-InlineMarkdown $Matches[2]) + '</li>')
            continue
        }
        if ($listTag) { $out.Add("</$listTag>"); $listTag = $null }
        if ($line.Trim() -eq '') { continue }
        $out.Add('<p>' + (Convert-InlineMarkdown $line) + '</p>')
    }
    if ($inCode) { $out.Add('</code></pre>') }
    if ($listTag) { $out.Add("</$listTag>") }
    return ($out -join "`n")
}
