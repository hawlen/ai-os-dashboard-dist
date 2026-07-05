# Token usage & credit-equivalent aggregation from Claude Code JSONL
# transcripts. Transcripts are READ-ONLY; the only artifact this module
# writes is the cache file the caller passes in.
# Spec: docs/superpowers/specs/2026-07-05-dashboard-v2-tokens-design.md

# API prices as of TokenPricesAsOf, $/MTok. CacheW assumes the 5-minute-TTL
# rate (1-hour cache writes bill 2x and are understated); Sonnet 5 intro
# pricing (through 2026-08-31) is ignored in favor of standard rates.
# Bump TokenPricesAsOf whenever the table is refreshed; past 180 days the
# dashboard footnote adds a staleness hint.
$script:TokenPricesAsOf = [datetime]'2026-07-05'
$script:TokenPrices = @{
    'claude-fable-5'             = @{ In = 10.0; Out = 50.0; CacheW = 12.50; CacheR = 1.00 }
    'claude-opus-4-8'            = @{ In = 5.0;  Out = 25.0; CacheW = 6.25;  CacheR = 0.50 }
    'claude-opus-4-7'            = @{ In = 5.0;  Out = 25.0; CacheW = 6.25;  CacheR = 0.50 }
    'claude-opus-4-6'            = @{ In = 5.0;  Out = 25.0; CacheW = 6.25;  CacheR = 0.50 }
    'claude-opus-4-5'            = @{ In = 5.0;  Out = 25.0; CacheW = 6.25;  CacheR = 0.50 }
    'claude-sonnet-5'            = @{ In = 3.0;  Out = 15.0; CacheW = 3.75;  CacheR = 0.30 }
    'claude-sonnet-4-6'          = @{ In = 3.0;  Out = 15.0; CacheW = 3.75;  CacheR = 0.30 }
    'claude-haiku-4-5'           = @{ In = 1.0;  Out = 5.0;  CacheW = 1.25;  CacheR = 0.10 }
    'claude-haiku-4-5-20251001'  = @{ In = 1.0;  Out = 5.0;  CacheW = 1.25;  CacheR = 0.10 }
}

function Get-ModelCost {
    param([string]$Model, [long]$In, [long]$Out, [long]$CacheR, [long]$CacheW)
    $p = $script:TokenPrices[$Model]
    if ($null -eq $p) { return $null }
    $dollars = (($In * $p.In) + ($Out * $p.Out) + ($CacheW * $p.CacheW) + ($CacheR * $p.CacheR)) / 1000000
    # AwayFromZero: .NET's default Round() is banker's rounding (round-half-
    # to-even), which would round 0.025 down to 0.02 instead of up to 0.03.
    return [math]::Round($dollars, 2, [System.MidpointRounding]::AwayFromZero)
}

function Get-ModelLabel {
    param([string]$Model)
    return ($Model -replace '^claude-', '')
}

function Test-IsApiEntrypoint {
    param([string]$Entrypoint)
    # Proxy, not a recorded fact: the headless SDK path is API-billed;
    # interactive cli / claude-desktop run on the subscription.
    return ($Entrypoint -eq 'sdk-cli')
}

function Format-TokenCount {
    param([long]$Count)
    if ($Count -ge 1000000000) { return ('{0:0.0}B' -f ($Count / 1000000000.0)) }
    if ($Count -ge 1000000)    { return ('{0:0.0}M' -f ($Count / 1000000.0)) }
    if ($Count -ge 1000)       { return ('{0:0.0}K' -f ($Count / 1000.0)) }
    return [string]$Count
}

function Read-TranscriptTokenDays {
    param([string]$Path)
    $days = @{}
    $seenIds = New-Object 'System.Collections.Generic.HashSet[string]'
    $reader = New-Object System.IO.StreamReader($Path)
    try {
        while ($null -ne ($line = $reader.ReadLine())) {
            # Cheap pre-filter: only assistant usage lines are JSON-parsed.
            if ($line.IndexOf('"usage"') -lt 0) { continue }
            $obj = $null
            try { $obj = ConvertFrom-Json -InputObject $line -ErrorAction Stop } catch { continue }
            if ($null -eq $obj -or $obj.type -ne 'assistant') { continue }
            $msg = $obj.message
            if ($null -eq $msg -or $null -eq $msg.usage) { continue }
            $model = [string]$msg.model
            if (-not $model -or $model -eq '<synthetic>') { continue }
            if ($msg.PSObject.Properties['id'] -and $msg.id) {
                # Streaming writes several lines per API response; count once.
                if (-not $seenIds.Add([string]$msg.id)) { continue }
            }
            $day = '0001-01-01'
            if ($obj.PSObject.Properties['timestamp'] -and $obj.timestamp) {
                try {
                    $day = ([datetimeoffset]::Parse([string]$obj.timestamp)).ToLocalTime().ToString('yyyy-MM-dd')
                } catch { }   # malformed timestamp -> stays in the 0001-01-01 all-time bucket
            }
            if (-not $days.ContainsKey($day)) { $days[$day] = @{} }
            if (-not $days[$day].ContainsKey($model)) {
                $days[$day][$model] = @{ In = [long]0; Out = [long]0; CacheR = [long]0; CacheW = [long]0; Msgs = [long]0;
                    ApiIn = [long]0; ApiOut = [long]0; ApiCacheR = [long]0; ApiCacheW = [long]0 }
            }
            $slot = $days[$day][$model]
            $u = $msg.usage
            if ($u.PSObject.Properties['input_tokens'] -and $null -ne $u.input_tokens) { $slot.In += [long]$u.input_tokens }
            if ($u.PSObject.Properties['output_tokens'] -and $null -ne $u.output_tokens) { $slot.Out += [long]$u.output_tokens }
            if ($u.PSObject.Properties['cache_read_input_tokens'] -and $null -ne $u.cache_read_input_tokens) { $slot.CacheR += [long]$u.cache_read_input_tokens }
            if ($u.PSObject.Properties['cache_creation_input_tokens'] -and $null -ne $u.cache_creation_input_tokens) { $slot.CacheW += [long]$u.cache_creation_input_tokens }
            $slot.Msgs += 1
            if (Test-IsApiEntrypoint ([string]$obj.entrypoint)) {
                if ($u.PSObject.Properties['input_tokens'] -and $null -ne $u.input_tokens) { $slot.ApiIn += [long]$u.input_tokens }
                if ($u.PSObject.Properties['output_tokens'] -and $null -ne $u.output_tokens) { $slot.ApiOut += [long]$u.output_tokens }
                if ($u.PSObject.Properties['cache_read_input_tokens'] -and $null -ne $u.cache_read_input_tokens) { $slot.ApiCacheR += [long]$u.cache_read_input_tokens }
                if ($u.PSObject.Properties['cache_creation_input_tokens'] -and $null -ne $u.cache_creation_input_tokens) { $slot.ApiCacheW += [long]$u.cache_creation_input_tokens }
            }
        }
    } finally {
        $reader.Close()
    }
    return $days
}

function Merge-TokenDays {
    param([object[]]$Sources)
    $merged = @{}
    foreach ($src in @($Sources)) {
        if ($null -eq $src) { continue }
        foreach ($day in @($src.Keys)) {
            if (-not $merged.ContainsKey($day)) { $merged[$day] = @{} }
            foreach ($model in @($src[$day].Keys)) {
                if (-not $merged[$day].ContainsKey($model)) {
                    $merged[$day][$model] = @{ In = [long]0; Out = [long]0; CacheR = [long]0; CacheW = [long]0; Msgs = [long]0;
                        ApiIn = [long]0; ApiOut = [long]0; ApiCacheR = [long]0; ApiCacheW = [long]0 }
                }
                $t = $merged[$day][$model]
                $s = $src[$day][$model]
                $t.In += [long]$s.In; $t.Out += [long]$s.Out
                $t.CacheR += [long]$s.CacheR; $t.CacheW += [long]$s.CacheW
                $t.Msgs += [long]$s.Msgs
                $t.ApiIn += [long]$s.ApiIn; $t.ApiOut += [long]$s.ApiOut
                $t.ApiCacheR += [long]$s.ApiCacheR; $t.ApiCacheW += [long]$s.ApiCacheW
            }
        }
    }
    return $merged
}

function ConvertTo-TokenStats {
    param($Days, [datetime]$Today = (Get-Date))
    if ($null -eq $Days -or @($Days.Keys).Count -eq 0) { return $null }
    $cutoff = $Today.Date.AddDays(-29)
    $allTime = @{}
    $window = @{}
    foreach ($day in @($Days.Keys)) {
        $inWindow = $false
        $parsed = $null
        try { $parsed = [datetime]::ParseExact($day, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) } catch { }
        if ($null -ne $parsed -and $parsed -ge $cutoff) { $inWindow = $true }
        foreach ($model in @($Days[$day].Keys)) {
            $s = $Days[$day][$model]
            if (-not $allTime.ContainsKey($model)) {
                $allTime[$model] = @{ In = [long]0; Out = [long]0; CacheR = [long]0; CacheW = [long]0;
                    ApiIn = [long]0; ApiOut = [long]0; ApiCacheR = [long]0; ApiCacheW = [long]0 }
            }
            $t = $allTime[$model]
            $t.In += [long]$s.In; $t.Out += [long]$s.Out; $t.CacheR += [long]$s.CacheR; $t.CacheW += [long]$s.CacheW
            $t.ApiIn += [long]$s.ApiIn; $t.ApiOut += [long]$s.ApiOut; $t.ApiCacheR += [long]$s.ApiCacheR; $t.ApiCacheW += [long]$s.ApiCacheW
            if ($inWindow) {
                if (-not $window.ContainsKey($model)) {
                    $window[$model] = @{ In = [long]0; Out = [long]0; CacheR = [long]0; CacheW = [long]0;
                        ApiIn = [long]0; ApiOut = [long]0; ApiCacheR = [long]0; ApiCacheW = [long]0 }
                }
                $w = $window[$model]
                $w.In += [long]$s.In; $w.Out += [long]$s.Out; $w.CacheR += [long]$s.CacheR; $w.CacheW += [long]$s.CacheW
                $w.ApiIn += [long]$s.ApiIn; $w.ApiOut += [long]$s.ApiOut; $w.ApiCacheR += [long]$s.ApiCacheR; $w.ApiCacheW += [long]$s.ApiCacheW
            }
        }
    }
    if (@($allTime.Keys).Count -eq 0) { return $null }
    $totalOut = [long]0
    foreach ($model in @($allTime.Keys)) { $totalOut += $allTime[$model].Out }
    $rows = New-Object System.Collections.Generic.List[object]
    $totalCost = [double]0; $cost30 = [double]0; $out30 = [long]0; $hasUnknown = $false
    foreach ($model in @($allTime.Keys)) {
        $t = $allTime[$model]
        $share = 0
        if ($totalOut -gt 0) { $share = [int][math]::Round(($t.Out / [double]$totalOut) * 100) }
        $cost = Get-ModelCost -Model $model -In $t.In -Out $t.Out -CacheR $t.CacheR -CacheW $t.CacheW
        $c30 = $null
        if ($window.ContainsKey($model)) {
            $w = $window[$model]
            $out30 += [long]$w.Out
            $c30 = Get-ModelCost -Model $model -In $w.In -Out $w.Out -CacheR $w.CacheR -CacheW $w.CacheW
        } elseif ($null -ne $cost) {
            $c30 = [double]0
        }
        if ($null -eq $cost) { $hasUnknown = $true }
        else {
            $totalCost += [double]$cost
            if ($null -ne $c30) { $cost30 += [double]$c30 }
        }
        $rows.Add([pscustomobject]@{
            Model = $model; Label = (Get-ModelLabel $model)
            In = [long]$t.In; Out = [long]$t.Out; CacheR = [long]$t.CacheR; CacheW = [long]$t.CacheW
            SharePct = $share; Cost = $cost; Cost30d = $c30
        })
    }
    $realSpend = [double]0; $realSpend30 = [double]0; $apiOut = [long]0
    foreach ($model in @($allTime.Keys)) {
        $t = $allTime[$model]
        $apiOut += [long]$t.ApiOut
        $rc = Get-ModelCost -Model $model -In $t.ApiIn -Out $t.ApiOut -CacheR $t.ApiCacheR -CacheW $t.ApiCacheW
        if ($null -ne $rc) { $realSpend += [double]$rc }
        if ($window.ContainsKey($model)) {
            $w = $window[$model]
            $rc30 = Get-ModelCost -Model $model -In $w.ApiIn -Out $w.ApiOut -CacheR $w.ApiCacheR -CacheW $w.ApiCacheW
            if ($null -ne $rc30) { $realSpend30 += [double]$rc30 }
        }
    }
    return [pscustomobject]@{
        Models           = @($rows | Sort-Object Out -Descending)
        TotalOut         = $totalOut
        Out30d           = $out30
        TotalCost        = [math]::Round($totalCost, 2, [System.MidpointRounding]::AwayFromZero)
        Cost30d          = [math]::Round($cost30, 2, [System.MidpointRounding]::AwayFromZero)
        HasUnknownModels = $hasUnknown
        PricesStale      = (($Today.Date - $script:TokenPricesAsOf).TotalDays -gt 180)
        RealSpend        = [math]::Round($realSpend, 2, [System.MidpointRounding]::AwayFromZero)
        RealSpend30d     = [math]::Round($realSpend30, 2, [System.MidpointRounding]::AwayFromZero)
        ApiOut           = $apiOut
        SubOut           = ($totalOut - $apiOut)
    }
}

function ConvertFrom-CachedDays {
    param($Cached)
    $days = @{}
    if ($null -eq $Cached) { return $days }
    foreach ($dayProp in $Cached.PSObject.Properties) {
        $days[$dayProp.Name] = @{}
        foreach ($modelProp in $dayProp.Value.PSObject.Properties) {
            $v = $modelProp.Value
            $days[$dayProp.Name][$modelProp.Name] = @{
                In = [long]$v.In; Out = [long]$v.Out
                CacheR = [long]$v.CacheR; CacheW = [long]$v.CacheW; Msgs = [long]$v.Msgs
                ApiIn = [long]($v.ApiIn); ApiOut = [long]($v.ApiOut)
                ApiCacheR = [long]($v.ApiCacheR); ApiCacheW = [long]($v.ApiCacheW)
            }
        }
    }
    return $days
}

function Update-TokenCache {
    param([string]$CachePath, [object[]]$ProjectDirs)
    $oldFiles = @{}
    if (Test-Path -LiteralPath $CachePath) {
        try {
            $loaded = Get-Content -LiteralPath $CachePath -Encoding UTF8 -Raw | ConvertFrom-Json
            if ($null -ne $loaded -and $loaded.version -eq 2 -and $loaded.PSObject.Properties['files'] -and $null -ne $loaded.files) {
                foreach ($prop in $loaded.files.PSObject.Properties) { $oldFiles[$prop.Name] = $prop.Value }
            }
        } catch { $oldFiles = @{} }   # corrupt cache: rebuild from scratch
    }
    $newFiles = @{}
    $byProject = @{}
    foreach ($dir in @($ProjectDirs)) {
        if ($null -eq $dir) { continue }
        $jsonl = @(Get-ChildItem -LiteralPath $dir.FullName -Filter *.jsonl -File -ErrorAction SilentlyContinue)
        $parsedCount = 0
        foreach ($f in $jsonl) {
            # Size/mtime are stat'd before the read: if a transcript is appended
            # mid-run, this entry is stamped pre-read and the next run simply
            # reparses (self-healing) — do not "fix" by re-statting after parse.
            # Both sides of the mtime check are .ToString('o') strings; keep it
            # a string comparison.
            $mtime = $f.LastWriteTimeUtc.ToString('o')
            $days = $null
            if ($oldFiles.ContainsKey($f.FullName)) {
                $cached = $oldFiles[$f.FullName]
                if ([long]$cached.size -eq [long]$f.Length -and [string]$cached.mtimeUtc -eq $mtime) {
                    $days = ConvertFrom-CachedDays -Cached $cached.days
                }
            }
            if ($null -eq $days) {
                $days = Read-TranscriptTokenDays -Path $f.FullName
                $parsedCount++
            }
            $newFiles[$f.FullName] = @{ size = [long]$f.Length; mtimeUtc = $mtime; days = $days }
            if (-not $byProject.ContainsKey($dir.Name)) {
                $byProject[$dir.Name] = New-Object System.Collections.Generic.List[object]
            }
            $byProject[$dir.Name].Add($days)
        }
        if ($parsedCount -gt 0) {
            Write-Host ('Tokens: parsed {0} transcript(s) in {1}' -f $parsedCount, $dir.Name)
        }
    }
    $json = ConvertTo-Json -InputObject @{ version = 2; files = $newFiles } -Depth 10 -Compress
    Set-Content -LiteralPath $CachePath -Value $json -Encoding UTF8
    $result = @{}
    foreach ($name in @($byProject.Keys)) {
        $result[$name] = Merge-TokenDays -Sources $byProject[$name].ToArray()
    }
    return $result
}
