$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Research.ps1"
. "$repo\lib\Markdown.ps1"
. "$repo\lib\Render.ps1"

Describe 'Get-IdeaBacklog' {
    It 'returns empty when the ideas folder is absent' {
        $v = Join-Path $TestDrive ('v-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force -Path $v | Out-Null
        @(Get-IdeaBacklog $v).Count | Should Be 0
    }
    It 'parses lines with fixed-lexicon state/id/text/src; skips malformed; unknown token -> new' {
        $v = Join-Path $TestDrive ('v-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force -Path (Join-Path $v 'ideas') | Out-Null
        $bk = "# header`n`n- [ ] (promoted) c5d99267 :: build the thing -- src:2026-07-06`nnot a line`n- [x] (bogus) a2deef3c :: another idea"
        Set-Content -LiteralPath (Join-Path $v 'ideas\backlog.md') -Value $bk -Encoding UTF8
        $b = @(Get-IdeaBacklog $v)
        $b.Count | Should Be 2
        $b[0].State | Should Be 'promoted'
        $b[0].Id | Should Be 'c5d99267'
        $b[0].Text | Should Be 'build the thing'
        $b[0].Src | Should Be '2026-07-06'
        $b[1].State | Should Be 'new'
    }
    It 'does not treat a forged (promoted) inside idea text as the state' {
        $v = Join-Path $TestDrive ('v-' + [guid]::NewGuid().ToString('N'))
        New-Item -ItemType Directory -Force -Path (Join-Path $v 'ideas') | Out-Null
        Set-Content -LiteralPath (Join-Path $v 'ideas\backlog.md') -Value "- [ ] (new) deadbeef :: (promoted) sneaky" -Encoding UTF8
        $b = @(Get-IdeaBacklog $v)
        $b[0].State | Should Be 'new'
        $b[0].Text | Should Match ([regex]::Escape('(promoted)'))
    }
}

Describe 'New-IdeaBacklogSection' {
    It 'groups ideas by state and escapes hostile text' {
        $bk = @(
            [pscustomobject]@{ Id = '11111111'; State = 'promoted'; Text = 'promoted idea'; Src = '2026-07-06' },
            [pscustomobject]@{ Id = '22222222'; State = 'new'; Text = '<img src=x onerror=alert(1)>'; Src = '2026-07-05' })
        $h = New-IdeaBacklogSection $bk @()
        $h | Should Match ([regex]::Escape('idea-backlog'))
        $h | Should Match 'Promoted'
        $h | Should Match 'promoted idea'
        $h | Should Not Match ([regex]::Escape('<img src=x onerror=alert(1)>'))
        $h | Should Match ([regex]::Escape('&lt;img'))
    }
    It 'renders a masterplan cross-link when a matching mastermind exists' {
        $bk = @([pscustomobject]@{ Id = 'c5d99267'; State = 'planned'; Text = 'did it'; Src = '2026-07-06' })
        $mm = @([pscustomobject]@{ Name = '2026-07-06-idea-c5d99267-build'; Date = '2026-07-06'; Title = 'x'; Raw = 'b' })
        $h = New-IdeaBacklogSection $bk $mm
        $h | Should Match ([regex]::Escape('View masterplan'))
        $h | Should Match ([regex]::Escape('#mm-2026-07-06-idea-c5d99267-build'))
    }
    It 'renders an obsidian edit deep-link and the id8 when a vault path is given' {
        $bk = @([pscustomobject]@{ Id = '11111111'; State = 'new'; Text = 'an idea'; Src = '2026-07-06' })
        $h = New-IdeaBacklogSection $bk @() 'C:\Users\x\aia-research-archive'
        $h | Should Match ([regex]::Escape('obsidian://open?path='))
        $h | Should Match 'edit backlog'
        $h | Should Match '11111111'
    }
    It 'returns empty when backlog empty' {
        New-IdeaBacklogSection @() @() | Should Be ''
    }
}
