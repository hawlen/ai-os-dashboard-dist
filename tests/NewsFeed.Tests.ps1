$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Research.ps1"
. "$repo\lib\Markdown.ps1"
. "$repo\lib\Render.ps1"

Describe 'Get-NewsHeadlines' {
    It 'extracts only Today-signal bullets, newest-first, dedup, stops at next heading' {
        $briefs = @(
            [pscustomobject]@{ Date = '2026-07-06'; Raw = "# Daily Brief`n`n## Today's signal`n- NEW alpha`n- shared item`n`n## Ideas worth pursuing`n- an idea should not appear" },
            [pscustomobject]@{ Date = '2026-07-05'; Raw = "# Daily Brief`n`n## Today's signal`n- OLD beta`n- shared item" }
        )
        $h = @(Get-NewsHeadlines $briefs)
        $h.Count | Should Be 3
        $h[0].Text | Should Be 'NEW alpha'
        $h[0].Date | Should Be '2026-07-06'
        @($h | Where-Object { $_.Text -match 'should not appear' }).Count | Should Be 0
        @($h | Where-Object { $_.Text -eq 'shared item' }).Count | Should Be 1
        (@($h | Where-Object { $_.Text -eq 'shared item' })[0]).Date | Should Be '2026-07-06'  # newest occurrence wins
    }
    It 'returns empty on no briefs (no throw)' {
        @(Get-NewsHeadlines @()).Count | Should Be 0
    }
    It 'does not let a forged heading inside a signal bullet migrate content' {
        $briefs = @([pscustomobject]@{ Date = '2026-07-06'; Raw = "# B`n`n## Today's signal`n- real headline`n## Ideas worth pursuing`n- leaked" })
        $h = @(Get-NewsHeadlines $briefs)
        @($h | Where-Object { $_.Text -match 'leaked' }).Count | Should Be 0
        @($h | Where-Object { $_.Text -eq 'real headline' }).Count | Should Be 1
    }
}

Describe 'New-NewsFeedSection' {
    It 'renders headlines day-grouped and escaped' {
        $html = New-NewsFeedSection @(
            [pscustomobject]@{ Date = '2026-07-06'; Text = 'alpha headline' },
            [pscustomobject]@{ Date = '2026-07-05'; Text = 'beta headline' })
        $html | Should Match 'alpha headline'
        $html | Should Match ([regex]::Escape('news-feed'))
        $html | Should Match '2026-07-06'
    }
    It 'escapes hostile headline text' {
        $html = New-NewsFeedSection @([pscustomobject]@{ Date = '2026-07-06'; Text = '<img src=x onerror=alert(1)>' })
        $html | Should Not Match ([regex]::Escape('<img src=x onerror=alert(1)>'))
        $html | Should Match ([regex]::Escape('&lt;img'))
    }
    It 'returns empty string when no headlines' {
        New-NewsFeedSection @() | Should Be ''
    }
}
