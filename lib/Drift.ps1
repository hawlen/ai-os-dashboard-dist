# File-level drift vs the local template clone. No git required -- works the
# same for git and non-git projects. Read-only.

function Get-NormalizedContent {
    param([string]$Path)
    $raw = Get-Content -LiteralPath $Path -Encoding UTF8 -Raw
    if ($null -eq $raw) { return '' }
    return ($raw -replace "`r`n", "`n").TrimEnd("`n")
}

function Compare-TemplateDrift {
    param(
        [string]$TemplatePath,
        [string]$ProjectPath
    )
    $results = New-Object System.Collections.Generic.List[object]
    $tplRoot = $TemplatePath.TrimEnd('\')
    $templateRel = @{}
    Get-ChildItem -LiteralPath $tplRoot -Recurse -File | ForEach-Object {
        $rel = $_.FullName.Substring($tplRoot.Length + 1)
        if ($rel -notlike '.git\*') { $templateRel[$rel] = $_.FullName }
    }

    foreach ($rel in ($templateRel.Keys | Sort-Object)) {
        $projFile = Join-Path $ProjectPath $rel
        if (-not (Test-Path -LiteralPath $projFile)) {
            $results.Add([pscustomobject]@{ RelativePath = $rel; Verdict = 'missing'; LineDelta = $null })
            continue
        }
        $t = Get-NormalizedContent -Path $templateRel[$rel]
        $p = Get-NormalizedContent -Path $projFile
        if ($t -ceq $p) {
            $results.Add([pscustomobject]@{ RelativePath = $rel; Verdict = 'same'; LineDelta = 0 })
        } else {
            $delta = @($p -split "`n").Count - @($t -split "`n").Count
            $results.Add([pscustomobject]@{ RelativePath = $rel; Verdict = 'modified'; LineDelta = $delta })
        }
    }

    # Added-on-top: project files inside directories the template owns.
    $templateDirs = @($templateRel.Keys | ForEach-Object { Split-Path $_ -Parent } |
        Where-Object { $_ } | Sort-Object -Unique)
    foreach ($dir in $templateDirs) {
        $projDir = Join-Path $ProjectPath $dir
        if (-not (Test-Path -LiteralPath $projDir)) { continue }
        foreach ($pf in @(Get-ChildItem -LiteralPath $projDir -File)) {
            $rel = Join-Path $dir $pf.Name
            if (-not $templateRel.ContainsKey($rel)) {
                $results.Add([pscustomobject]@{ RelativePath = $rel; Verdict = 'added'; LineDelta = $null })
            }
        }
    }
    return $results.ToArray()
}
