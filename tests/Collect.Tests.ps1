$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Collect.ps1"

Describe 'Get-AgentInfo' {
    It 'parses name, description and model from frontmatter' {
        $f = Join-Path $TestDrive 'executor.md'
        Set-Content -LiteralPath $f -Encoding UTF8 -Value @(
            '---',
            'name: executor',
            'description: Dispatch target for implementation',
            'model: sonnet',
            '---',
            'Body text here'
        )
        $info = Get-AgentInfo -Path $f
        $info.Name | Should Be 'executor'
        $info.Description | Should Be 'Dispatch target for implementation'
        $info.Model | Should Be 'sonnet'
    }
    It 'falls back to filename when there is no frontmatter' {
        $f = Join-Path $TestDrive 'plain.md'
        Set-Content -LiteralPath $f -Encoding UTF8 -Value 'just text'
        $info = Get-AgentInfo -Path $f
        $info.Name | Should Be 'plain'
        $info.Model | Should Be ''
    }
}

Describe 'Get-InventoryFrom' {
    It 'collects skills, agents and plugins when present' {
        $root = Join-Path $TestDrive 'clauderoot'
        New-Item -ItemType Directory -Force -Path (Join-Path $root 'skills\my-skill') | Out-Null
        New-Item -ItemType Directory -Force -Path (Join-Path $root 'agents') | Out-Null
        New-Item -ItemType Directory -Force -Path (Join-Path $root 'plugins\cache\some-marketplace') | Out-Null
        Set-Content -LiteralPath (Join-Path $root 'agents\a1.md') -Encoding UTF8 -Value @('---', 'name: a1', 'model: opus', '---')
        $inv = Get-InventoryFrom -Root $root
        $inv.Skills.Count | Should Be 1
        $inv.Skills[0] | Should Be 'my-skill'
        $inv.Agents.Count | Should Be 1
        $inv.Agents[0].Model | Should Be 'opus'
        $inv.Plugins.Count | Should Be 1
        $inv.Plugins[0] | Should Be 'some-marketplace'
    }
    It 'returns empty arrays for a root with nothing in it' {
        $root = Join-Path $TestDrive 'emptyroot'
        New-Item -ItemType Directory -Force -Path $root | Out-Null
        $inv = Get-InventoryFrom -Root $root
        $inv.Skills.Count | Should Be 0
        $inv.Agents.Count | Should Be 0
        $inv.Plugins.Count | Should Be 0
    }
}

Describe 'Get-ProjectRealPath' {
    It 'returns the cwd field from the first transcript line that has one' {
        $dir = Join-Path $TestDrive 'proj1'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $lines = @(
            '{"type":"summary","summary":"no cwd here"}',
            '{"type":"user","cwd":"C:\\Real\\Path","message":{}}'
        )
        Set-Content -LiteralPath (Join-Path $dir 's1.jsonl') -Encoding UTF8 -Value $lines
        Get-ProjectRealPath -ProjectDir $dir | Should Be 'C:\Real\Path'
    }
    It 'skips malformed lines without throwing' {
        $dir = Join-Path $TestDrive 'proj2'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Set-Content -LiteralPath (Join-Path $dir 's1.jsonl') -Encoding UTF8 -Value @(
            'this is not json',
            '{"cwd":"C:\\Other"}'
        )
        Get-ProjectRealPath -ProjectDir $dir | Should Be 'C:\Other'
    }
    It 'prefers the cwd from the newest transcript when several disagree' {
        $dir = Join-Path $TestDrive 'proj6'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        # Alphabetical order deliberately opposes mtime order so a lost
        # LastWriteTime sort fails this test instead of passing by accident.
        $older = Join-Path $dir 'a-older.jsonl'
        $newer = Join-Path $dir 'z-newer.jsonl'
        Set-Content -LiteralPath $older -Encoding UTF8 -Value '{"cwd":"C:\\Old\\Path"}'
        Set-Content -LiteralPath $newer -Encoding UTF8 -Value '{"cwd":"C:\\New\\Path"}'
        (Get-Item -LiteralPath $older).LastWriteTime = (Get-Date).AddHours(-2)
        (Get-Item -LiteralPath $newer).LastWriteTime = (Get-Date).AddHours(-1)
        Get-ProjectRealPath -ProjectDir $dir | Should Be 'C:\New\Path'
    }
    It 'returns null when there are no transcripts' {
        $dir = Join-Path $TestDrive 'proj3'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Get-ProjectRealPath -ProjectDir $dir | Should BeNullOrEmpty
    }
}

Describe 'Get-TranscriptStats' {
    It 'counts files and sums size' {
        $dir = Join-Path $TestDrive 'proj4'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        Set-Content -LiteralPath (Join-Path $dir 'a.jsonl') -Encoding UTF8 -Value ('x' * 512KB)
        Set-Content -LiteralPath (Join-Path $dir 'b.jsonl') -Encoding UTF8 -Value ('y' * 512KB)
        $stats = Get-TranscriptStats -ProjectDir $dir
        $stats.Count | Should Be 2
        $stats.TotalMB | Should Be 1
        $stats.LastActivity | Should Not BeNullOrEmpty
    }
    It 'returns zero stats for an empty folder' {
        $dir = Join-Path $TestDrive 'proj5'
        New-Item -ItemType Directory -Force -Path $dir | Out-Null
        $stats = Get-TranscriptStats -ProjectDir $dir
        $stats.Count | Should Be 0
        $stats.TotalMB | Should Be 0
        $stats.LastActivity | Should BeNullOrEmpty
    }
}

Describe 'Get-MemoryDocs' {
    It 'reads md files from the memory folder' {
        $p = Join-Path $TestDrive 'memproj'
        New-Item -ItemType Directory -Force -Path (Join-Path $p 'memory') | Out-Null
        Set-Content -LiteralPath (Join-Path $p 'memory\system_map.md') -Encoding UTF8 -Value '# Map'
        $docs = @(Get-MemoryDocs -RealPath $p)
        $docs.Count | Should Be 1
        $docs[0].Name | Should Be 'system_map.md'
        $docs[0].Content | Should Match '# Map'
        $docs[0].FullPath | Should Match 'system_map\.md$'
    }
    It 'returns empty for a project without memory' {
        $p = Join-Path $TestDrive 'nomem'
        New-Item -ItemType Directory -Force -Path $p | Out-Null
        @(Get-MemoryDocs -RealPath $p).Count | Should Be 0
    }
}

Describe 'Get-ClaudeMdHistory' {
    It 'returns empty for a non-git folder' {
        $p = Join-Path $TestDrive 'nogit'
        New-Item -ItemType Directory -Force -Path $p | Out-Null
        @(Get-ClaudeMdHistory -RealPath $p).Count | Should Be 0
    }
    It 'returns empty without throwing when .git is not a real repository' {
        $p = Join-Path $TestDrive 'fakegit'
        New-Item -ItemType Directory -Force -Path (Join-Path $p '.git') | Out-Null
        # Garbage HEAD keeps git from walking up to a real parent repo.
        Set-Content -LiteralPath (Join-Path $p '.git\HEAD') -Encoding ASCII -Value 'not a ref'
        @(Get-ClaudeMdHistory -RealPath $p).Count | Should Be 0
    }
    It 'returns one line per commit touching CLAUDE.md in a real repo' {
        $p = Join-Path $TestDrive 'gitproj'
        New-Item -ItemType Directory -Force -Path $p | Out-Null
        git -C $p init --quiet
        git -C $p config user.email 't@t.local'
        git -C $p config user.name 'Test'
        Set-Content -LiteralPath (Join-Path $p 'CLAUDE.md') -Encoding UTF8 -Value 'v1'
        git -C $p add CLAUDE.md
        git -C $p commit --quiet -m 'add claude md'
        $hist = @(Get-ClaudeMdHistory -RealPath $p)
        $hist.Count | Should Be 1
        $hist[0] | Should Match 'add claude md'
    }
}
