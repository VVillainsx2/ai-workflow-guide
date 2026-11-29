#Requires -Version 5.1
# bootstrap.ps1 - machine setup only. ASCII-only by design (design 0.4 / A9).
# Touches exactly three things: ExecutionPolicy CurrentUser, pwsh 7, %LOCALAPPDATA%\second-brain.
# Never creates or writes the guide repo ($G) or the shop repo ($B).

[CmdletBinding()]
param()

$ErrorActionPreference = 'Stop'

# A pwsh 7 parent exports its own module dirs first, so 5.1 resolves incompatible modules
# (Microsoft.PowerShell.Security) and Get-ExecutionPolicy fails. Put the 5.1 modules first.
$v1Modules = Join-Path $env:SystemRoot 'system32\WindowsPowerShell\v1.0\Modules'
if (Test-Path -LiteralPath $v1Modules) {
    $otherModules = @()
    if ($env:PSModulePath) {
        $otherModules = @($env:PSModulePath -split ';' | Where-Object { $_ -and ($_.TrimEnd('\') -ne $v1Modules.TrimEnd('\')) })
    }
    $env:PSModulePath = (@($v1Modules) + $otherModules) -join ';'
}

$script:problems = New-Object System.Collections.Generic.List[string]

function Write-Step {
    param([string]$Message)
    Write-Host ('[bootstrap] ' + $Message)
}

function Add-Problem {
    param([string]$Message)
    $script:problems.Add($Message) | Out-Null
    Write-Host ('[bootstrap] PROBLEM: ' + $Message)
}

# PowerShell 5.1 is the floor because Windows 11 still starts terminals there.
$psVersion = $PSVersionTable.PSVersion
if ($psVersion -lt [version]'5.1') {
    Add-Problem ('Windows PowerShell 5.1 or newer required, found ' + $psVersion)
}
else {
    Write-Step ('Windows PowerShell ' + $psVersion)
}

# RemoteSigned is enough for local scripts and needs no admin; skip when already safe.
$allowed = @('RemoteSigned', 'Unrestricted', 'Bypass')
try {
    $current = [string](Get-ExecutionPolicy -Scope CurrentUser)
    if ($allowed -contains $current) {
        Write-Step ('ExecutionPolicy CurrentUser = ' + $current + ' (ok)')
    }
    else {
        Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
        $after = [string](Get-ExecutionPolicy -Scope CurrentUser)
        if ($allowed -contains $after) {
            Write-Step ('ExecutionPolicy CurrentUser set to ' + $after)
        }
        else {
            Add-Problem ('could not set ExecutionPolicy (CurrentUser = ' + $after + '); either a Group Policy locks it, or PSModulePath is broken (5.1 modules: ' + $v1Modules + ') - run scripts with: pwsh -NoProfile -File <script>')
        }
    }
}
catch {
    Add-Problem ('could not set ExecutionPolicy: ' + $_.Exception.Message + ' - either a Group Policy locks it, or PSModulePath is broken (5.1 modules: ' + $v1Modules + '); open a new terminal, or run scripts with: pwsh -NoProfile -File <script>')
}

# Every other script declares #Requires 7.0, so pwsh 7 must exist before M1 step 3.
$pwsh = Get-Command pwsh -ErrorAction SilentlyContinue
if ($pwsh) {
    Write-Step ('pwsh 7 found: ' + $pwsh.Source)
}
else {
    $winget = Get-Command winget -ErrorAction SilentlyContinue
    if (-not $winget) {
        Add-Problem 'pwsh 7 missing and winget not found - install PowerShell 7 from https://aka.ms/powershell-release?tag=stable'
    }
    else {
        Write-Step 'pwsh 7 missing - installing Microsoft.PowerShell with winget (this can take a few minutes)'
        & $winget.Source install --id Microsoft.PowerShell --source winget --accept-package-agreements --accept-source-agreements --silent
        $code = $LASTEXITCODE
        $pwsh = Get-Command pwsh -ErrorAction SilentlyContinue
        if ($pwsh) {
            Write-Step ('pwsh 7 installed: ' + $pwsh.Source)
        }
        elseif ($code -ne 0) {
            Add-Problem ('winget install failed with exit code ' + $code + ' - install PowerShell 7 from https://aka.ms/powershell-release?tag=stable')
        }
        else {
            Add-Problem 'winget reported success but pwsh is not on PATH - close this terminal, open a new one, then run bootstrap again'
        }
    }
}

# $S holds machine state only; it lives outside both repos on purpose.
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
try {
    if (-not (Test-Path -LiteralPath $S)) {
        New-Item -ItemType Directory -Force -Path $S | Out-Null
    }
    if (Test-Path -LiteralPath $S) {
        Write-Step ('state dir ready: ' + $S)
    }
    else {
        Add-Problem ('could not create state dir: ' + $S)
    }
}
catch {
    Add-Problem ('could not create state dir: ' + $S + ' - ' + $_.Exception.Message)
}

$guide = Split-Path -Parent $PSScriptRoot
Write-Host ''
Write-Host 'Next steps:'
if (Get-Command pwsh -ErrorAction SilentlyContinue) {
    Write-Host '  1. Close this terminal and open a new one (so pwsh 7 is on PATH).'
}
else {
    Write-Host '  1. Install PowerShell 7 (winget install --id Microsoft.PowerShell -e, or the URL above), then close this terminal and open a new one.'
}
Write-Host ('  2. Run: pwsh -NoProfile -File "' + (Join-Path $guide 'scripts\check-machine.ps1') + '" -Profile minimal')

if ($script:problems.Count -gt 0) {
    Write-Output ('FAIL bootstrap ' + ($script:problems -join '; '))
    exit 1
}
Write-Output 'PASS bootstrap'
exit 0
