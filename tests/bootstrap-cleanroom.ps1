#Requires -Version 7.0
# tests\bootstrap-cleanroom.ps1 - reproduces a pwsh 7 PSModulePath inherited by Windows
# PowerShell 5.1 and proves scripts\bootstrap.ps1 survives it (DEFECTS 2026-11-29, M1 bootstrap).
#
# Two runs under powershell.exe 5.1, both with PATH stripped of pwsh 7, git, node, npm,
# GitHub CLI, WindowsApps and Program Files\PowerShell so winget/pwsh cannot be found:
#   1. PSModulePath = one non-existent directory (the broken inheritance as described)
#   2. PSModulePath = a real pwsh 7 module dir that holds an incompatible
#      Microsoft.PowerShell.Security (what this machine actually inherits)
# Nothing is installed; LOCALAPPDATA and USERPROFILE point at a temp dir removed at the end.
#
#   pwsh -NoProfile -File tests\bootstrap-cleanroom.ps1

param([switch]$KeepTemp)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$ErrorActionPreference = 'Stop'

$repo = Split-Path -Parent $PSScriptRoot
$bootstrap = Join-Path $repo 'scripts\bootstrap.ps1'
$powershell = Join-Path $env:SystemRoot 'System32\WindowsPowerShell\v1.0\powershell.exe'

function Fail-Cleanroom {
    param([string]$Why)
    Write-Output ('FAIL bootstrap-cleanroom ' + $Why)
    exit 1
}

if (-not (Test-Path -LiteralPath $bootstrap)) { Fail-Cleanroom 'missing scripts\bootstrap.ps1' }
if (-not (Test-Path -LiteralPath $powershell)) { Fail-Cleanroom 'Windows PowerShell 5.1 not found' }

$strip = '(?i)powershell\\7|\\git\\|nodejs|npm|GitHub CLI|WindowsApps|Program Files\\PowerShell'
$strippedPath = (@($env:PATH -split ';' | Where-Object { $_.Trim() -and ($_ -notmatch $strip) }) -join ';')
$realModulePath = [string]$env:PSModulePath

$tempRoot = Join-Path ([IO.Path]::GetTempPath()) ('bootstrap-cleanroom-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
$fakeLocal = Join-Path $tempRoot 'LocalAppData'
$fakeProfile = Join-Path $tempRoot 'UserProfile'
$noModuleDir = Join-Path $tempRoot 'no-such-module-dir'
New-Item -ItemType Directory -Force -Path $fakeLocal, $fakeProfile | Out-Null

$saved = @{
    PATH         = $env:PATH
    PSModulePath = $env:PSModulePath
    LOCALAPPDATA = $env:LOCALAPPDATA
    USERPROFILE  = $env:USERPROFILE
}

function Invoke-BootstrapChild {
    param([string]$ModulePath)
    $env:PATH = $strippedPath
    $env:PSModulePath = $ModulePath
    $env:LOCALAPPDATA = $fakeLocal
    $env:USERPROFILE = $fakeProfile
    $out = @(& $powershell -NoProfile -ExecutionPolicy Bypass -File $bootstrap 2>&1 | ForEach-Object { [string]$_ })
    $code = $LASTEXITCODE
    return [pscustomobject]@{ Text = ($out -join "`n"); Code = $code }
}

function Assert-CleanRun {
    param([string]$Label, [string]$ModulePath, [System.Collections.Generic.List[string]]$Problems)
    $r = Invoke-BootstrapChild $ModulePath
    if ($r.Text -match 'could not be loaded') {
        $Problems.Add($Label + ': module load failure (' + (($r.Text -split "`n" | Where-Object { $_ -match 'could not be loaded' } | Select-Object -First 1).Trim()) + ')')
    }
    if ($r.Text -notmatch 'pwsh 7 missing') {
        $Problems.Add($Label + ': expected the graceful "pwsh 7 missing" stop')
    }
    if ($r.Code -ne 1) {
        $Problems.Add($Label + ': expected exit 1, got ' + $r.Code)
    }
}

try {
    # Refuse to run if the stripped PATH can still reach winget: bootstrap would install.
    $env:PATH = $strippedPath
    $probe = [string](& $powershell -NoProfile -Command "if (Get-Command winget -ErrorAction SilentlyContinue) { 'FOUND' } else { 'ABSENT' }")
    if ($probe.Trim() -ne 'ABSENT') { Fail-Cleanroom 'winget still reachable on the stripped PATH; refusing to run bootstrap' }

    # A pwsh 7 module dir that ships an incompatible Microsoft.PowerShell.Security is the real leak.
    $leakDir = $null
    foreach ($p in @($realModulePath -split ';')) {
        if ($p.Trim() -and (Test-Path -LiteralPath (Join-Path $p 'Microsoft.PowerShell.Security'))) { $leakDir = $p.Trim(); break }
    }

    $problems = [System.Collections.Generic.List[string]]::new()
    Assert-CleanRun 'broken-inheritance' $noModuleDir $problems
    $runs = 1
    if ($leakDir) {
        Assert-CleanRun 'pwsh7-leak' $leakDir $problems
        $runs = 2
    }

    if ($problems.Count -gt 0) { Fail-Cleanroom ($problems -join '; ') }
    Write-Output ('PASS bootstrap-cleanroom runs=' + $runs)
    exit 0
}
finally {
    $env:PATH = $saved.PATH
    $env:PSModulePath = $saved.PSModulePath
    $env:LOCALAPPDATA = $saved.LOCALAPPDATA
    $env:USERPROFILE = $saved.USERPROFILE
    if (-not $KeepTemp) {
        Remove-Item -LiteralPath $tempRoot -Recurse -Force -ErrorAction SilentlyContinue
    }
}
