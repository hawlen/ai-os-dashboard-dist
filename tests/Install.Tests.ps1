$here = Split-Path -Parent $MyInvocation.MyCommand.Path
$repo = Split-Path -Parent $here
. "$repo\lib\Install.ps1"

Describe 'Find-Chrome' {
    It 'returns the chrome path when a probe root contains chrome.exe' {
        $root = Join-Path $TestDrive 'pf'
        $appDir = Join-Path $root 'Google\Chrome\Application'
        New-Item -ItemType Directory -Force -Path $appDir | Out-Null
        Set-Content -LiteralPath (Join-Path $appDir 'chrome.exe') -Encoding UTF8 -Value 'stub'
        Find-Chrome -ProbeRoots @($root) | Should Be (Join-Path $appDir 'chrome.exe')
    }
    It 'returns the FIRST matching root when several are given' {
        $r1 = Join-Path $TestDrive 'r1'; $r2 = Join-Path $TestDrive 'r2'
        foreach ($r in @($r1, $r2)) {
            $d = Join-Path $r 'Google\Chrome\Application'
            New-Item -ItemType Directory -Force -Path $d | Out-Null
            Set-Content -LiteralPath (Join-Path $d 'chrome.exe') -Encoding UTF8 -Value 'stub'
        }
        Find-Chrome -ProbeRoots @($r1, $r2) | Should Be (Join-Path $r1 'Google\Chrome\Application\chrome.exe')
    }
    It 'returns nothing when no probe root has chrome' {
        $empty = Join-Path $TestDrive 'empty'
        New-Item -ItemType Directory -Force -Path $empty | Out-Null
        Find-Chrome -ProbeRoots @($empty) | Should BeNullOrEmpty
    }
    It 'skips null and empty roots without erroring' {
        Find-Chrome -ProbeRoots @($null, '') | Should BeNullOrEmpty
    }
    It 'tolerates a repeated probe root (dedupes identical roots)' {
        $root = Join-Path $TestDrive 'dup'
        $appDir = Join-Path $root 'Google\Chrome\Application'
        New-Item -ItemType Directory -Force -Path $appDir | Out-Null
        Set-Content -LiteralPath (Join-Path $appDir 'chrome.exe') -Encoding UTF8 -Value 'stub'
        Find-Chrome -ProbeRoots @($root, $root) | Should Be (Join-Path $appDir 'chrome.exe')
    }
}

Describe 'Get-ShortcutArguments' {
    It 'builds Chrome-mode arguments with -NoOpen then Start-Process' {
        $argStr = Get-ShortcutArguments -RepoRoot 'C:\repo' -ChromePath 'C:\chrome\chrome.exe'
        $argStr | Should Be '-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -Command "& ''C:\repo\generate.ps1'' -NoOpen; Start-Process ''C:\chrome\chrome.exe'' ''C:\repo\dashboard.html''"'
    }
    It 'builds default-browser arguments (no -NoOpen, no Start-Process) when Chrome is absent' {
        $argStr = Get-ShortcutArguments -RepoRoot 'C:\repo'
        $argStr | Should Be '-NoProfile -ExecutionPolicy Bypass -WindowStyle Minimized -Command "& ''C:\repo\generate.ps1''"'
    }
}

Describe 'Install-DashboardShortcut' {
    It 'creates a .lnk targeting powershell with the expected arguments' {
        $desk = Join-Path $TestDrive 'desktop1'
        $lnk = Install-DashboardShortcut -RepoRoot 'C:\repo' -DesktopPath $desk -ChromePath 'C:\chrome\chrome.exe'
        Test-Path -LiteralPath $lnk | Should Be $true
        $shell = New-Object -ComObject WScript.Shell
        $sc = $shell.CreateShortcut($lnk)
        $sc.TargetPath | Should Be (Join-Path $PSHOME 'powershell.exe')
        $sc.Arguments  | Should Be (Get-ShortcutArguments -RepoRoot 'C:\repo' -ChromePath 'C:\chrome\chrome.exe')
        $sc.WorkingDirectory | Should Be 'C:\repo'
    }
    It 'is idempotent - a second run leaves exactly one shortcut' {
        $desk = Join-Path $TestDrive 'desktop2'
        Install-DashboardShortcut -RepoRoot 'C:\repo' -DesktopPath $desk | Out-Null
        Install-DashboardShortcut -RepoRoot 'C:\repo' -DesktopPath $desk | Out-Null
        (Get-ChildItem -LiteralPath $desk -Filter '*.lnk').Count | Should Be 1
    }
    It 'omits Start-Process when no Chrome path is given' {
        $desk = Join-Path $TestDrive 'desktop3'
        $lnk = Install-DashboardShortcut -RepoRoot 'C:\repo' -DesktopPath $desk
        $shell = New-Object -ComObject WScript.Shell
        $sc = $shell.CreateShortcut($lnk)
        $sc.Arguments | Should Not Match 'Start-Process'
    }
}
