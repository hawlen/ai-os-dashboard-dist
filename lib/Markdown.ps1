# Minimal markdown -> HTML for memory docs. Anything unrecognized renders as
# an escaped paragraph -- output must never break the page.

function Get-HtmlEscaped {
    param([string]$Text)
    if ($null -eq $Text) { return '' }
    return ((($Text -replace '&', '&amp;') -replace '<', '&lt;') -replace '>', '&gt;')
}

function Convert-InlineMarkdown {
    param([string]$Text)
    $t = Get-HtmlEscaped $Text
    $t = [regex]::Replace($t, '\*\*(.+?)\*\*', '<strong>$1</strong>')
    $t = [regex]::Replace($t, '`([^`]+)`', '<code>$1</code>')
    $t = [regex]::Replace($t, '\[([^\]]+)\]\(([^)\s]+)\)', {
        param($m)
        '<a href="' + ($m.Groups[2].Value -replace '"', '&quot;') + '">' + $m.Groups[1].Value + '</a>'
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
