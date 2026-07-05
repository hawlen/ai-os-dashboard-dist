$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Tokens.ps1"

Describe 'Get-ModelCost' {
    It 'computes cost from the price table' {
        # opus-4-8: in $5, out $25, cacheW $6.25, cacheR $0.50 per MTok
        # 1M in + 1M out + 1M cacheW + 1M cacheR = 5 + 25 + 6.25 + 0.50
        Get-ModelCost -Model 'claude-opus-4-8' -In 1000000 -Out 1000000 -CacheR 1000000 -CacheW 1000000 | Should Be 36.75
    }
    It 'rounds to two decimals' {
        # 1000 out on opus-4-8 = 25000/1e6 = 0.025 -> 0.03
        Get-ModelCost -Model 'claude-opus-4-8' -In 0 -Out 1000 -CacheR 0 -CacheW 0 | Should Be 0.03
    }
    It 'returns null for an unknown model' {
        Get-ModelCost -Model 'claude-future-9' -In 5 -Out 5 -CacheR 0 -CacheW 0 | Should BeNullOrEmpty
    }
}

Describe 'Get-ModelLabel' {
    It 'strips the claude- prefix' {
        Get-ModelLabel 'claude-opus-4-8' | Should Be 'opus-4-8'
        Get-ModelLabel '<synthetic>' | Should Be '<synthetic>'
    }
}

Describe 'Format-TokenCount' {
    It 'humanizes counts' {
        Format-TokenCount 950 | Should Be '950'
        Format-TokenCount 12345 | Should Be '12.3K'
        Format-TokenCount 4400000 | Should Be '4.4M'
        Format-TokenCount 2500000000 | Should Be '2.5B'
    }
}

Describe 'Read-TranscriptTokenDays' {
    # Helper: write ASCII lines with LF endings so byte length is predictable.
    function Write-Jsonl {
        param([string]$Path, [string[]]$Lines)
        [IO.File]::WriteAllText($Path, (($Lines -join "`n") + "`n"))
    }

    It 'aggregates assistant usage lines by day and model' {
        $f = Join-Path $TestDrive 't1.jsonl'
        Write-Jsonl $f @(
            '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"m1","model":"claude-opus-4-8","usage":{"input_tokens":10,"output_tokens":20,"cache_read_input_tokens":30,"cache_creation_input_tokens":40}}}',
            '{"type":"assistant","timestamp":"2026-07-01T11:00:00Z","message":{"id":"m2","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":2,"cache_read_input_tokens":3,"cache_creation_input_tokens":4}}}',
            '{"type":"assistant","timestamp":"2026-07-02T09:00:00Z","message":{"id":"m3","model":"claude-sonnet-5","usage":{"input_tokens":5,"output_tokens":6,"cache_read_input_tokens":7,"cache_creation_input_tokens":8}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        # NOTE: timestamps are UTC; local date may differ by timezone. Derive
        # expected keys the same way the implementation does.
        $d1 = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        $d2 = ([datetimeoffset]::Parse('2026-07-02T09:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        $days[$d1]['claude-opus-4-8'].In | Should Be 11
        $days[$d1]['claude-opus-4-8'].Out | Should Be 22
        $days[$d1]['claude-opus-4-8'].CacheR | Should Be 33
        $days[$d1]['claude-opus-4-8'].CacheW | Should Be 44
        $days[$d1]['claude-opus-4-8'].Msgs | Should Be 2
        $days[$d2]['claude-sonnet-5'].Out | Should Be 6
    }
    It 'dedups repeated message ids within a file' {
        $f = Join-Path $TestDrive 't2.jsonl'
        Write-Jsonl $f @(
            '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"dup","model":"claude-opus-4-8","usage":{"input_tokens":10,"output_tokens":20,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}',
            '{"type":"assistant","timestamp":"2026-07-01T10:00:01Z","message":{"id":"dup","model":"claude-opus-4-8","usage":{"input_tokens":10,"output_tokens":20,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        $d = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        $days[$d]['claude-opus-4-8'].Out | Should Be 20
        $days[$d]['claude-opus-4-8'].Msgs | Should Be 1
    }
    It 'excludes synthetic and non-assistant lines, skips malformed lines' {
        $f = Join-Path $TestDrive 't3.jsonl'
        Write-Jsonl $f @(
            '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"s1","model":"<synthetic>","usage":{"input_tokens":9,"output_tokens":9,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}',
            '{"type":"user","timestamp":"2026-07-01T10:00:00Z","message":{"usage":{"output_tokens":9}}}',
            'this line has "usage" but is not json',
            '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"ok","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":2,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        $d = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        $days.Keys.Count | Should Be 1
        $days[$d].Keys.Count | Should Be 1
        $days[$d]['claude-opus-4-8'].Out | Should Be 2
    }
    It 'buckets lines without a parseable timestamp under 0001-01-01' {
        $f = Join-Path $TestDrive 't4.jsonl'
        Write-Jsonl $f @(
            '{"type":"assistant","message":{"id":"n1","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":2,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        $days['0001-01-01']['claude-opus-4-8'].Out | Should Be 2
    }
    It 'skips lines whose model is json null' {
        $f = Join-Path $TestDrive 't5.jsonl'
        Write-Jsonl $f @(
            '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"x1","model":null,"usage":{"input_tokens":9,"output_tokens":9,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}',
            '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"x2","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":2,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        $d = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        # exactly one bucket: no '' key for the null-model line
        $days.Keys.Count | Should Be 1
        $days[$d].Keys.Count | Should Be 1
        $days[$d]['claude-opus-4-8'].Out | Should Be 2
    }
    It 'buckets a present-but-unparseable timestamp under 0001-01-01' {
        $f = Join-Path $TestDrive 't6.jsonl'
        Write-Jsonl $f @(
            '{"type":"assistant","timestamp":"not-a-date","message":{"id":"b1","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":2,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        $days['0001-01-01']['claude-opus-4-8'].Out | Should Be 2
        $days['0001-01-01']['claude-opus-4-8'].Msgs | Should Be 1
    }
}

Describe 'Merge-TokenDays' {
    It 'sums counters across sources' {
        $a = @{ '2026-07-01' = @{ 'claude-opus-4-8' = @{ In = [long]1; Out = [long]2; CacheR = [long]3; CacheW = [long]4; Msgs = [long]1 } } }
        $b = @{ '2026-07-01' = @{ 'claude-opus-4-8' = @{ In = [long]10; Out = [long]20; CacheR = [long]30; CacheW = [long]40; Msgs = [long]2 } }
                '2026-07-02' = @{ 'claude-sonnet-5' = @{ In = [long]5; Out = [long]6; CacheR = [long]0; CacheW = [long]0; Msgs = [long]1 } } }
        $m = Merge-TokenDays -Sources @($a, $b, $null)
        $m['2026-07-01']['claude-opus-4-8'].Out | Should Be 22
        $m['2026-07-01']['claude-opus-4-8'].Msgs | Should Be 3
        $m['2026-07-02']['claude-sonnet-5'].Out | Should Be 6
    }
}

Describe 'ConvertTo-TokenStats' {
    $today = [datetime]'2026-07-05'
    $days = @{
        '2026-07-01' = @{   # inside 30d window
            'claude-opus-4-8' = @{ In = [long]1000000; Out = [long]3000000; CacheR = [long]0; CacheW = [long]0; Msgs = [long]5 }
        }
        '2026-01-01' = @{   # outside window
            'claude-sonnet-5' = @{ In = [long]0; Out = [long]1000000; CacheR = [long]0; CacheW = [long]0; Msgs = [long]2 }
            'claude-future-9' = @{ In = [long]0; Out = [long]0; CacheR = [long]0; CacheW = [long]0; Msgs = [long]1 }
        }
    }
    $stats = ConvertTo-TokenStats -Days $days -Today $today

    It 'computes share on output tokens' {
        # total out = 4M; opus 3M -> 75%, sonnet 1M -> 25%, future 0 -> 0%
        ($stats.Models | Where-Object { $_.Model -eq 'claude-opus-4-8' }).SharePct | Should Be 75
        ($stats.Models | Where-Object { $_.Model -eq 'claude-sonnet-5' }).SharePct | Should Be 25
    }
    It 'sorts rows by output descending' {
        $stats.Models[0].Model | Should Be 'claude-opus-4-8'
    }
    It 'windows the 30-day figures' {
        $stats.TotalOut | Should Be 4000000
        $stats.Out30d | Should Be 3000000
        # opus all-time: 1M in ($5) + 3M out ($75) = $80; 30d equals all-time here
        ($stats.Models | Where-Object { $_.Model -eq 'claude-opus-4-8' }).Cost | Should Be 80
        # sonnet is outside the window: Cost30d present but zero
        ($stats.Models | Where-Object { $_.Model -eq 'claude-sonnet-5' }).Cost30d | Should Be 0
        $stats.TotalCost | Should Be 95   # 80 + sonnet 1M out at $15
        $stats.Cost30d | Should Be 80
    }
    It 'flags unknown models and never guesses their cost' {
        $stats.HasUnknownModels | Should Be $true
        ($stats.Models | Where-Object { $_.Model -eq 'claude-future-9' }).Cost | Should BeNullOrEmpty
    }
    It 'returns null for null or empty days' {
        ConvertTo-TokenStats -Days $null | Should BeNullOrEmpty
        ConvertTo-TokenStats -Days @{} | Should BeNullOrEmpty
    }
    It 'flags stale prices only when the price table is over 180 days old at render time' {
        $d = @{ '2026-07-01' = @{ 'claude-opus-4-8' = @{ In = [long]0; Out = [long]1; CacheR = [long]0; CacheW = [long]0; Msgs = [long]1 } } }
        # price table as-of 2026-07-05: fresh same-day, stale well past 180 days
        (ConvertTo-TokenStats -Days $d -Today ([datetime]'2026-07-05')).PricesStale | Should Be $false
        (ConvertTo-TokenStats -Days $d -Today ([datetime]'2027-02-01')).PricesStale | Should Be $true
    }
    It 'counts an unknown model with in-window tokens in Out30d and SharePct but never costs it' {
        $d = @{
            '2026-07-01' = @{   # inside 30d window
                'claude-opus-4-8' = @{ In = [long]0; Out = [long]1000000; CacheR = [long]0; CacheW = [long]0; Msgs = [long]1 }
                'claude-future-9' = @{ In = [long]0; Out = [long]1000000; CacheR = [long]0; CacheW = [long]0; Msgs = [long]1 }
            }
        }
        $s = ConvertTo-TokenStats -Days $d -Today ([datetime]'2026-07-05')
        $s.Out30d | Should Be 2000000
        $unknown = $s.Models | Where-Object { $_.Model -eq 'claude-future-9' }
        $unknown.SharePct | Should Be 50
        $unknown.Cost | Should BeNullOrEmpty
        $unknown.Cost30d | Should BeNullOrEmpty
        $s.HasUnknownModels | Should Be $true
    }
}

Describe 'Update-TokenCache' {
    function Write-JsonlFile {
        param([string]$Path, [string[]]$Lines)
        [IO.File]::WriteAllText($Path, (($Lines -join "`n") + "`n"))
    }
    $usageLine = '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"c1","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":7,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
    $d1 = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')

    It 'parses transcripts and writes the cache file' {
        $proj = Join-Path $TestDrive 'cacheproj1'
        New-Item -ItemType Directory -Force -Path $proj | Out-Null
        Write-JsonlFile (Join-Path $proj 's.jsonl') @($usageLine)
        $cache = Join-Path $TestDrive 'cache1.json'
        $result = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        $result['cacheproj1'][$d1]['claude-opus-4-8'].Out | Should Be 7
        Test-Path $cache | Should Be $true
    }
    It 'reuses cached aggregates without re-reading an unchanged file' {
        $proj = Join-Path $TestDrive 'cacheproj2'
        New-Item -ItemType Directory -Force -Path $proj | Out-Null
        $file = Join-Path $proj 's.jsonl'
        Write-JsonlFile $file @($usageLine)
        $cache = Join-Path $TestDrive 'cache2.json'
        $r1 = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        # Overwrite the file with same-length garbage and restore the mtime:
        # if the second run still reports Out=7, it did NOT re-read the file.
        $fi = Get-Item $file
        $mtime = $fi.LastWriteTimeUtc
        [IO.File]::WriteAllText($file, ('x' * $fi.Length))
        (Get-Item $file).LastWriteTimeUtc = $mtime
        $r2 = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        $r2['cacheproj2'][$d1]['claude-opus-4-8'].Out | Should Be 7
    }
    It 'reparses when the file size changes' {
        $proj = Join-Path $TestDrive 'cacheproj3'
        New-Item -ItemType Directory -Force -Path $proj | Out-Null
        $file = Join-Path $proj 's.jsonl'
        Write-JsonlFile $file @($usageLine)
        $cache = Join-Path $TestDrive 'cache3.json'
        $r1 = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        $second = $usageLine -replace '"c1"', '"c2"'
        Write-JsonlFile $file @($usageLine, $second)
        $r2 = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        $r2['cacheproj3'][$d1]['claude-opus-4-8'].Out | Should Be 14
    }
    It 'rebuilds silently from a wrong-version cache file' {
        $proj = Join-Path $TestDrive 'wrongver'
        New-Item -ItemType Directory -Force -Path $proj | Out-Null
        $file = Join-Path $proj 's.jsonl'
        $line = '{"type":"assistant","timestamp":"2026-07-01T10:00:00Z","message":{"id":"w1","model":"claude-opus-4-8","usage":{"input_tokens":1,"output_tokens":7,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        [IO.File]::WriteAllText($file, $line + "`n")
        $cache = Join-Path $TestDrive 'wv-cache.json'
        $fi = Get-Item $file
        # Poisoned version-3 cache matching the file's size+mtime: if the
        # version gate breaks, Out comes back as 999.
        $poison = @{ version = 3; files = @{ $fi.FullName = @{
            size = $fi.Length; mtimeUtc = $fi.LastWriteTimeUtc.ToString('o')
            days = @{ '2026-07-01' = @{ 'claude-opus-4-8' = @{ In=0;Out=999;CacheR=0;CacheW=0;Msgs=1 } } } } } }
        Set-Content -LiteralPath $cache -Encoding UTF8 -Value (ConvertTo-Json $poison -Depth 10 -Compress)
        $r = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        $d = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        $r['wrongver'][$d]['claude-opus-4-8'].Out | Should Be 7
        (Get-Content -LiteralPath $cache -Encoding UTF8 -Raw | ConvertFrom-Json).version | Should Be 2
    }
    It 'rebuilds silently from a corrupt cache file' {
        $proj = Join-Path $TestDrive 'cacheproj4'
        New-Item -ItemType Directory -Force -Path $proj | Out-Null
        Write-JsonlFile (Join-Path $proj 's.jsonl') @($usageLine)
        $cache = Join-Path $TestDrive 'cache4.json'
        Set-Content -LiteralPath $cache -Encoding UTF8 -Value 'this is not json'
        $result = Update-TokenCache -CachePath $cache -ProjectDirs @(Get-Item $proj)
        $result['cacheproj4'][$d1]['claude-opus-4-8'].Out | Should Be 7
    }
}

Describe 'Test-IsApiEntrypoint' {
    It 'classifies sdk-cli as API and others as subscription' {
        Test-IsApiEntrypoint 'sdk-cli' | Should Be $true
        Test-IsApiEntrypoint 'claude-desktop' | Should Be $false
        Test-IsApiEntrypoint 'cli' | Should Be $false
        Test-IsApiEntrypoint '' | Should Be $false
    }
}

Describe 'Read-TranscriptTokenDays entrypoint split' {
    function Write-Jsonl2 { param([string]$Path,[string[]]$Lines) [IO.File]::WriteAllText($Path, (($Lines -join "`n") + "`n")) }
    It 'buckets Api* counters by entrypoint' {
        $f = Join-Path $TestDrive 'ep.jsonl'
        Write-Jsonl2 $f @(
          '{"type":"assistant","entrypoint":"claude-desktop","timestamp":"2026-07-01T10:00:00Z","message":{"id":"s1","model":"claude-opus-4-8","usage":{"input_tokens":100,"output_tokens":200,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}',
          '{"type":"assistant","entrypoint":"sdk-cli","timestamp":"2026-07-01T10:00:00Z","message":{"id":"a1","model":"claude-opus-4-8","usage":{"input_tokens":10,"output_tokens":20,"cache_read_input_tokens":0,"cache_creation_input_tokens":0}}}'
        )
        $days = Read-TranscriptTokenDays -Path $f
        $d = ([datetimeoffset]::Parse('2026-07-01T10:00:00Z')).ToLocalTime().ToString('yyyy-MM-dd')
        $slot = $days[$d]['claude-opus-4-8']
        $slot.Out | Should Be 220
        $slot.ApiOut | Should Be 20
        $slot.ApiIn | Should Be 10
    }
}

Describe 'ConvertTo-TokenStats real spend' {
    It 'reports real API spend, hypothetical worth, and the sub/api output split' {
        $days = @{ '2026-07-01' = @{ 'claude-opus-4-8' = @{
            In=[long]0; Out=[long]4000000; CacheR=[long]0; CacheW=[long]0; Msgs=[long]3
            ApiIn=[long]0; ApiOut=[long]1000000; ApiCacheR=[long]0; ApiCacheW=[long]0 } } }
        $s = ConvertTo-TokenStats -Days $days -Today ([datetime]'2026-07-05')
        # hypothetical worth = 4M out * $25 = $100 (unchanged behaviour)
        $s.TotalCost | Should Be 100
        # real spend = 1M API out * $25 = $25
        $s.RealSpend | Should Be 25
        $s.RealSpend30d | Should Be 25
        $s.ApiOut | Should Be 1000000
        $s.SubOut | Should Be 3000000
    }
}
