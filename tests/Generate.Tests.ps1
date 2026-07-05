$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here

Describe 'generate.ps1 end-to-end on fixtures' {
    # Fake ~/.claude with one AIOS project, one Partial, one no-transcript folder.
    $claudeDir = Join-Path $TestDrive 'dotclaude'
    $projectsDir = Join-Path $claudeDir 'projects'
    $aiosReal = Join-Path $TestDrive 'realproj'
    $partialReal = Join-Path $TestDrive 'partialproj'
    $tpl = Join-Path $TestDrive 'template'
    $outFile = Join-Path $TestDrive 'out\dashboard.html'

    New-Item -ItemType Directory -Force -Path (Join-Path $projectsDir 'P-aios') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $projectsDir 'P-partial') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $projectsDir 'P-empty') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $claudeDir 'skills\global-skill') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $aiosReal 'memory') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $partialReal '.claude') | Out-Null
    New-Item -ItemType Directory -Force -Path $tpl | Out-Null

    Set-Content -LiteralPath (Join-Path $aiosReal 'CLAUDE.md') -Encoding UTF8 -Value @('t-line', 'extra')
    Set-Content -LiteralPath (Join-Path $aiosReal 'memory\notes.md') -Encoding UTF8 -Value '# Notes'
    Set-Content -LiteralPath (Join-Path $tpl 'CLAUDE.md') -Encoding UTF8 -Value 't-line'
    $aiosJson = '{"cwd":"' + ($aiosReal -replace '\\', '\\\\') + '"}'
    $partialJson = '{"cwd":"' + ($partialReal -replace '\\', '\\\\') + '"}'
    Set-Content -LiteralPath (Join-Path $projectsDir 'P-aios\s.jsonl') -Encoding UTF8 -Value $aiosJson
    Set-Content -LiteralPath (Join-Path $projectsDir 'P-partial\s.jsonl') -Encoding UTF8 -Value $partialJson

    # -SkipTokens: these v1-era assertions predate token stats; without it the
    # default -TokenCachePath would write the REPO's tokencache.json from
    # fixture data (tests must never write outside $TestDrive).
    & "$repo\generate.ps1" -ClaudeDir $claudeDir -TemplatePath $tpl -OutputPath $outFile -NoOpen -SkipTokens
    $html = Get-Content -LiteralPath $outFile -Encoding UTF8 -Raw

    It 'writes the output file' {
        Test-Path -LiteralPath $outFile | Should Be $true
    }
    It 'renders the AIOS project with drift against the fixture template' {
        $html | Should Match 'realproj'
        $html | Should Match 'dot-modified'
        $html | Should Match '<h2>Notes</h2>'
    }
    It 'renders the Partial project and the empty folder as misc' {
        $html | Should Match 'partialproj'
        $html | Should Match 'path unverified'
    }
    It 'renders the global inventory' {
        $html | Should Match 'global-skill'
    }
    It 'reports zero degraded sections on clean fixtures' {
        $html | Should Not Match 'sections degraded'
    }
}

Describe 'generate.ps1 with a missing template' {
    It 'still generates and flags the drift section as degraded' {
        $claudeDir = Join-Path $TestDrive 'dc2'
        $projectsDir = Join-Path $claudeDir 'projects'
        $aiosReal = Join-Path $TestDrive 'realproj2'
        New-Item -ItemType Directory -Force -Path (Join-Path $projectsDir 'P2') | Out-Null
        New-Item -ItemType Directory -Force -Path (Join-Path $aiosReal 'memory') | Out-Null
        Set-Content -LiteralPath (Join-Path $aiosReal 'CLAUDE.md') -Encoding UTF8 -Value 'x'
        $j = '{"cwd":"' + ($aiosReal -replace '\\', '\\\\') + '"}'
        Set-Content -LiteralPath (Join-Path $projectsDir 'P2\s.jsonl') -Encoding UTF8 -Value $j
        $out2 = Join-Path $TestDrive 'out2.html'
        & "$repo\generate.ps1" -ClaudeDir $claudeDir -TemplatePath (Join-Path $TestDrive 'no-such-tpl') -OutputPath $out2 -NoOpen -SkipTokens
        $html = Get-Content -LiteralPath $out2 -Encoding UTF8 -Raw
        $html | Should Match 'baseline unavailable'
        $html | Should Match 'sections degraded'
    }
}

Describe 'generate.ps1 default OutputPath resolution' {
    It 'resolves OutputPath next to the script when -OutputPath is omitted under -File invocation' {
        $fake = Join-Path $TestDrive 'app'
        New-Item -ItemType Directory -Force -Path $fake | Out-Null
        Copy-Item -Path (Join-Path $repo 'generate.ps1') -Destination (Join-Path $fake 'generate.ps1')
        Copy-Item -Path (Join-Path $repo 'lib') -Destination (Join-Path $fake 'lib') -Recurse

        $claudeDir = Join-Path $fake 'dotclaude'
        $projectsDir = Join-Path $claudeDir 'projects'
        New-Item -ItemType Directory -Force -Path $projectsDir | Out-Null
        $tpl = Join-Path $fake 'template'
        New-Item -ItemType Directory -Force -Path $tpl | Out-Null

        $copiedScript = Join-Path $fake 'generate.ps1'
        # Must invoke via `powershell -File`, NOT the & call operator: under & the
        # script runs in-process where $PSScriptRoot is already populated at
        # param-default time, masking the empty-$PSScriptRoot bug this guards.
        powershell -NoProfile -File $copiedScript -ClaudeDir $claudeDir -TemplatePath $tpl -NoOpen -SkipTokens | Out-Null

        $expected = Join-Path $fake 'dashboard.html'
        Test-Path -LiteralPath $expected | Should Be $true
    }
}

Describe 'generate.ps1 token stats end-to-end' {
    $claudeDir = Join-Path $TestDrive 'tokdc'
    $projectsDir = Join-Path $claudeDir 'projects'
    $partialReal = Join-Path $TestDrive 'tokpartial'
    $tpl = Join-Path $TestDrive 'toktpl'
    New-Item -ItemType Directory -Force -Path (Join-Path $projectsDir 'P-tok') | Out-Null
    New-Item -ItemType Directory -Force -Path (Join-Path $partialReal '.claude') | Out-Null
    New-Item -ItemType Directory -Force -Path $tpl | Out-Null
    $cwdLine = '{"cwd":"' + ($partialReal -replace '\\', '\\\\') + '"}'
    $usageLine = '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"g1","model":"claude-opus-4-8","usage":{"input_tokens":1000,"output_tokens":2000,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
    Set-Content -LiteralPath (Join-Path $projectsDir 'P-tok\s.jsonl') -Encoding UTF8 -Value @($cwdLine, $usageLine)

    It 'renders token usage and writes the cache file' {
        $out = Join-Path $TestDrive 'tok-out.html'
        $cache = Join-Path $TestDrive 'tok-cache.json'
        & "$repo\generate.ps1" -ClaudeDir $claudeDir -TemplatePath $tpl -OutputPath $out -TokenCachePath $cache -NoOpen
        $html = Get-Content -LiteralPath $out -Encoding UTF8 -Raw
        $html | Should Match ([regex]::Escape('<div class="usage-panel"'))
        $html | Should Match 'token-table'
        $html | Should Match '2\.0K'
        Test-Path $cache | Should Be $true
    }
    It '-SkipTokens skips parsing and the cache' {
        $out = Join-Path $TestDrive 'tok-out-skip.html'
        $cache = Join-Path $TestDrive 'tok-cache-skip.json'
        & "$repo\generate.ps1" -ClaudeDir $claudeDir -TemplatePath $tpl -OutputPath $out -TokenCachePath $cache -SkipTokens -NoOpen
        $html = Get-Content -LiteralPath $out -Encoding UTF8 -Raw
        $html | Should Not Match ([regex]::Escape('<div class="usage-panel"'))
        Test-Path $cache | Should Be $false
    }
    It 'degrades the token section instead of aborting when the cache path is uncreatable' {
        # Parent of the cache path is a FILE, so writing the cache must fail.
        $block = Join-Path $TestDrive 'tok-blockfile'
        Set-Content -LiteralPath $block -Encoding UTF8 -Value 'not a directory'
        $out = Join-Path $TestDrive 'tok-out-badcache.html'
        & "$repo\generate.ps1" -ClaudeDir $claudeDir -TemplatePath $tpl -OutputPath $out -TokenCachePath (Join-Path $block 'cache.json') -NoOpen
        Test-Path -LiteralPath $out | Should Be $true
        $html = Get-Content -LiteralPath $out -Encoding UTF8 -Raw
        $html | Should Match 'sections degraded'
        $html | Should Not Match ([regex]::Escape('<div class="usage-panel"'))
    }
}
