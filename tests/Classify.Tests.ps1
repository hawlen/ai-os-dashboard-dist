$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Classify.ps1"

Describe 'Get-ProjectTier' {
    $fakeHome = Join-Path $TestDrive 'home'

    It 'classifies CLAUDE.md + memory as AIOS' {
        $p = Join-Path $TestDrive 'aios-proj'
        New-Item -ItemType Directory -Force -Path (Join-Path $p 'memory') | Out-Null
        Set-Content -LiteralPath (Join-Path $p 'CLAUDE.md') -Encoding UTF8 -Value '# x'
        Get-ProjectTier -RealPath $p -UserProfile $fakeHome | Should Be 'AIOS'
    }
    It 'classifies .claude-only as Partial' {
        $p = Join-Path $TestDrive 'partial-claude'
        New-Item -ItemType Directory -Force -Path (Join-Path $p '.claude') | Out-Null
        Get-ProjectTier -RealPath $p -UserProfile $fakeHome | Should Be 'Partial'
    }
    It 'classifies .git-only as Partial' {
        $p = Join-Path $TestDrive 'partial-git'
        New-Item -ItemType Directory -Force -Path (Join-Path $p '.git') | Out-Null
        Get-ProjectTier -RealPath $p -UserProfile $fakeHome | Should Be 'Partial'
    }
    It 'classifies a bare folder as Misc' {
        $p = Join-Path $TestDrive 'bare'
        New-Item -ItemType Directory -Force -Path $p | Out-Null
        Get-ProjectTier -RealPath $p -UserProfile $fakeHome | Should Be 'Misc'
    }
    It 'classifies the home directory as Misc even though it has .claude' {
        New-Item -ItemType Directory -Force -Path (Join-Path $fakeHome '.claude') | Out-Null
        Get-ProjectTier -RealPath $fakeHome -UserProfile $fakeHome | Should Be 'Misc'
        Get-ProjectTier -RealPath ($fakeHome + '\') -UserProfile $fakeHome | Should Be 'Misc'
    }
    It 'classifies null or nonexistent paths as Misc' {
        Get-ProjectTier -RealPath $null -UserProfile $fakeHome | Should Be 'Misc'
        Get-ProjectTier -RealPath (Join-Path $TestDrive 'nope') -UserProfile $fakeHome | Should Be 'Misc'
    }
    It 'requires BOTH CLAUDE.md and memory for AIOS' {
        $p = Join-Path $TestDrive 'claudemd-only'
        New-Item -ItemType Directory -Force -Path $p | Out-Null
        Set-Content -LiteralPath (Join-Path $p 'CLAUDE.md') -Encoding UTF8 -Value '# x'
        Get-ProjectTier -RealPath $p -UserProfile $fakeHome | Should Be 'Misc'
    }
    It 'does not throw when UserProfile is explicitly null' {
        $p = Join-Path $TestDrive 'null-profile-aios'
        New-Item -ItemType Directory -Force -Path (Join-Path $p 'memory') | Out-Null
        Set-Content -LiteralPath (Join-Path $p 'CLAUDE.md') -Encoding UTF8 -Value '# x'
        Get-ProjectTier -RealPath $p -UserProfile $null | Should Be 'AIOS'
    }
}
