function Get-ProjectTier {
    param(
        [string]$RealPath,
        [string]$UserProfile = $env:USERPROFILE
    )
    if ([string]::IsNullOrWhiteSpace($RealPath)) { return 'Misc' }
    if (-not (Test-Path -LiteralPath $RealPath)) { return 'Misc' }
    # The home dir contains ~/.claude itself; without this guard it would
    # classify as Partial. Spec pins it to Misc.
    if (-not [string]::IsNullOrEmpty($UserProfile) -and $RealPath.TrimEnd('\') -eq $UserProfile.TrimEnd('\')) { return 'Misc' }
    $hasClaudeMd = Test-Path -LiteralPath (Join-Path $RealPath 'CLAUDE.md')
    $hasMemory = Test-Path -LiteralPath (Join-Path $RealPath 'memory')
    if ($hasClaudeMd -and $hasMemory) { return 'AIOS' }
    $hasDotClaude = Test-Path -LiteralPath (Join-Path $RealPath '.claude')
    $hasGit = Test-Path -LiteralPath (Join-Path $RealPath '.git')
    if ($hasDotClaude -or $hasGit) { return 'Partial' }
    return 'Misc'
}
