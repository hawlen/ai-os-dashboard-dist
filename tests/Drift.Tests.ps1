$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Drift.ps1"

Describe 'Compare-TemplateDrift' {
    # One fixture pair reused by all Its (Pester 3.4: build once at Describe level).
    $tpl = Join-Path $TestDrive 'template'
    $prj = Join-Path $TestDrive 'project'
    New-Item -ItemType Directory -Force -Path (Join-Path $tpl '.claude\agents') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $tpl '.git') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $prj '.claude\agents') | Out-Null
    Set-Content -LiteralPath (Join-Path $tpl 'CLAUDE.md') -Encoding UTF8 -Value @('line1', 'line2')
    Set-Content -LiteralPath (Join-Path $tpl 'same.md') -Encoding UTF8 -Value 'identical'
    Set-Content -LiteralPath (Join-Path $tpl 'gone.md') -Encoding UTF8 -Value 'template only'
    Set-Content -LiteralPath (Join-Path $tpl '.claude\agents\architect.md') -Encoding UTF8 -Value 'arch'
    Set-Content -LiteralPath (Join-Path $tpl '.git\config') -Encoding UTF8 -Value 'git internals'
    Set-Content -LiteralPath (Join-Path $prj 'CLAUDE.md') -Encoding UTF8 -Value @('line1', 'line2', 'line3', 'line4')
    Set-Content -LiteralPath (Join-Path $prj 'same.md') -Encoding UTF8 -Value 'identical'
    Set-Content -LiteralPath (Join-Path $prj '.claude\agents\architect.md') -Encoding UTF8 -Value 'arch'
    Set-Content -LiteralPath (Join-Path $prj '.claude\agents\executor.md') -Encoding UTF8 -Value 'added by user'
    $drift = Compare-TemplateDrift -TemplatePath $tpl -ProjectPath $prj

    It 'marks identical files as same' {
        ($drift | Where-Object { $_.RelativePath -eq 'same.md' }).Verdict | Should Be 'same'
    }
    It 'marks changed files as modified with a signed line delta' {
        $m = $drift | Where-Object { $_.RelativePath -eq 'CLAUDE.md' }
        $m.Verdict | Should Be 'modified'
        $m.LineDelta | Should Be 2
    }
    It 'marks template files absent from the project as missing' {
        ($drift | Where-Object { $_.RelativePath -eq 'gone.md' }).Verdict | Should Be 'missing'
    }
    It 'marks project files added inside template-owned dirs as added' {
        ($drift | Where-Object { $_.RelativePath -eq '.claude\agents\executor.md' }).Verdict | Should Be 'added'
    }
    It 'ignores .git internals entirely' {
        ($drift | Where-Object { $_.RelativePath -like '.git*' }) | Should BeNullOrEmpty
    }
    It 'treats CRLF vs LF as same' {
        $tpl2 = Join-Path $TestDrive 'tpl2'
        $prj2 = Join-Path $TestDrive 'prj2'
        New-Item -ItemType Directory -Force -Path $tpl2, $prj2 | Out-Null
        [IO.File]::WriteAllText((Join-Path $tpl2 'f.md'), "a`r`nb`r`n")
        [IO.File]::WriteAllText((Join-Path $prj2 'f.md'), "a`nb")
        $d2 = Compare-TemplateDrift -TemplatePath $tpl2 -ProjectPath $prj2
        $d2[0].Verdict | Should Be 'same'
    }
    It 'ignores .git internals even when the template path contains wildcard metacharacters' {
        $tpl3 = Join-Path $TestDrive 'tpl[1]'
        $prj3 = Join-Path $TestDrive 'prj3'
        New-Item -ItemType Directory -Force -Path (Join-Path $tpl3 '.git') | Out-Null
        New-Item -ItemType Directory -Force -Path $prj3 | Out-Null
        Set-Content -LiteralPath (Join-Path $tpl3 'f.md') -Encoding UTF8 -Value 'content'
        Set-Content -LiteralPath (Join-Path $tpl3 '.git\config') -Encoding UTF8 -Value 'git internals'
        Set-Content -LiteralPath (Join-Path $prj3 'f.md') -Encoding UTF8 -Value 'content'
        $d3 = Compare-TemplateDrift -TemplatePath $tpl3 -ProjectPath $prj3
        ($d3 | Where-Object { $_.RelativePath -eq 'f.md' }).Verdict | Should Be 'same'
        ($d3 | Where-Object { $_.RelativePath -like '.git*' }) | Should BeNullOrEmpty
    }
}
