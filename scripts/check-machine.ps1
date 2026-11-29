#Requires -Version 7.0
# check-machine.ps1 - proves the machine can run the course (design section 3, row check-machine).
# minimal needs no $B; full adds both repos and $S. Read-only except one throwaway file in $B\notes.

[CmdletBinding()]
param(
    [ValidateSet('minimal', 'full')]
    [string]$Profile = 'minimal',
    [string]$Repo = 'C:\dev\second-brain',
    [string]$Guide = (Split-Path -Parent $PSScriptRoot)
)

# Capture before overriding so the report shows what the terminal really had.
$consoleBefore = [Console]::OutputEncoding
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

# Resolve once so -Guide . still yields a drive qualifier for the free-space check.
try { $Guide = (Resolve-Path -LiteralPath $Guide).Path } catch { }

$script:rows = [System.Collections.Generic.List[object]]::new()

function Add-Row {
    param([string]$Name, [string]$Detail, [bool]$Ok, [string]$Fix)
    $script:rows.Add([pscustomobject]@{ Name = $Name; Detail = $Detail; Ok = $Ok; Fix = $Fix })
}

function Test-Check {
    param([string]$Name, [string]$Fix, [scriptblock]$Body)
    try {
        $r = & $Body
        Add-Row -Name $Name -Detail ([string]$r.Detail) -Ok ([bool]$r.Ok) -Fix $Fix
    }
    catch {
        Add-Row -Name $Name -Detail ('error: ' + $_.Exception.Message) -Ok $false -Fix $Fix
    }
}

function Invoke-Native {
    param([string]$Command, [string[]]$Arguments)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & $Command @Arguments 2>&1
        return @{ Code = $LASTEXITCODE; Output = ((@($out) | ForEach-Object { "$_" }) -join "`n").Trim() }
    }
    catch {
        return @{ Code = 1; Output = $_.Exception.Message }
    }
    finally {
        $ErrorActionPreference = $prev
    }
}

function ConvertTo-VersionOrNull {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $m = [regex]::Match($Text, '\d+(?:\.\d+){1,3}')
    if (-not $m.Success) { return $null }
    return [version]$m.Value
}

$execPolicyFix = 'Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force'
$setupFix = 'pwsh -NoProfile -File "' + (Join-Path $Guide 'scripts\setup.ps1') + '" -Profile brain -Root "' + $Repo + '"'

Test-Check -Name 'powershell 5.1' -Fix 'Enable-WindowsOptionalFeature -Online -FeatureName MicrosoftWindowsPowerShellV2Root' -Body {
    $exe = Get-Command powershell.exe -ErrorAction SilentlyContinue
    if (-not $exe) { return @{ Ok = $false; Detail = 'powershell.exe not found' } }
    $v = & $exe.Source -NoProfile -Command '$PSVersionTable.PSVersion.ToString()' 2>$null | Select-Object -First 1
    $ver = ConvertTo-VersionOrNull ([string]$v)
    if (-not $ver) { return @{ Ok = $false; Detail = 'could not read version' } }
    @{ Ok = ($ver -ge [version]'5.1'); Detail = "v$ver" }
}

Test-Check -Name 'ExecutionPolicy' -Fix $execPolicyFix -Body {
    $current = [string](Get-ExecutionPolicy -Scope CurrentUser)
    $ok = @('RemoteSigned', 'Unrestricted', 'Bypass') -contains $current
    @{ Ok = $ok; Detail = "CurrentUser=$current" }
}

Test-Check -Name 'winget' -Fix 'Install "App Installer" from the Microsoft Store, then reopen the terminal' -Body {
    $w = Get-Command winget -ErrorAction SilentlyContinue
    @{ Ok = [bool]$w; Detail = $(if ($w) { $w.Source } else { 'not on PATH' }) }
}

Test-Check -Name 'git >= 2.40' -Fix 'winget install --id Git.Git --source winget' -Body {
    $g = Get-Command git -ErrorAction SilentlyContinue
    if (-not $g) { return @{ Ok = $false; Detail = 'git not on PATH' } }
    $r = Invoke-Native -Command $g.Source -Arguments @('--version')
    $ver = ConvertTo-VersionOrNull $r.Output
    if (-not $ver) { return @{ Ok = $false; Detail = $r.Output } }
    @{ Ok = ($ver -ge [version]'2.40'); Detail = "v$ver" }
}

Test-Check -Name 'node >= 20' -Fix 'winget install --id OpenJS.NodeJS.LTS --source winget' -Body {
    $n = Get-Command node -ErrorAction SilentlyContinue
    if (-not $n) { return @{ Ok = $false; Detail = 'node not on PATH' } }
    $r = Invoke-Native -Command $n.Source -Arguments @('--version')
    $ver = ConvertTo-VersionOrNull $r.Output
    if (-not $ver) { return @{ Ok = $false; Detail = $r.Output } }
    @{ Ok = ($ver.Major -ge 20); Detail = "v$ver" }
}

Test-Check -Name 'free space 15GB' -Fix ('Free at least 15 GB on the guide drive: Settings > System > Storage') -Body {
    if (-not (Test-Path -LiteralPath $Guide)) { return @{ Ok = $false; Detail = "guide path missing: $Guide" } }
    $qualifier = Split-Path -Qualifier $Guide
    $driveName = $qualifier.TrimEnd(':')
    $d = Get-PSDrive -Name $driveName -ErrorAction Stop
    $freeGb = [math]::Round(($d.Free / 1GB), 1)
    @{ Ok = ($freeGb -ge 15); Detail = "$qualifier free=${freeGb}GB" }
}

Test-Check -Name 'guide path ascii' -Fix 'Move the guide to C:\dev\ai-workflow-guide (no Thai characters, no spaces)' -Body {
    $bad = [regex]::IsMatch($Guide, '[^\x20-\x7E]') -or $Guide.Contains(' ')
    @{ Ok = (-not $bad); Detail = $Guide }
}

Test-Check -Name 'console thai' -Fix 'Use Windows Terminal (UTF-8 console); the script already sets [Console]::OutputEncoding' -Body {
    $probe = 'ทดสอบภาษาไทย ๑๒๓ กาแฟ'
    $enc = [Console]::OutputEncoding
    $back = $enc.GetString($enc.GetBytes($probe))
    @{ Ok = ($back -eq $probe); Detail = "console=$($consoleBefore.WebName) -> utf-8" }
}

if ($Profile -eq 'full') {
    Test-Check -Name 'pwsh 7' -Fix 'winget install --id Microsoft.PowerShell --source winget' -Body {
        $p = Get-Command pwsh -ErrorAction SilentlyContinue
        if (-not $p) { return @{ Ok = $false; Detail = 'pwsh not on PATH' } }
        $r = Invoke-Native -Command $p.Source -Arguments @('-NoProfile', '-Command', '$PSVersionTable.PSVersion.ToString()')
        $ver = ConvertTo-VersionOrNull $r.Output
        if (-not $ver) { return @{ Ok = $false; Detail = $r.Output } }
        @{ Ok = ($ver.Major -ge 7); Detail = "v$ver" }
    }

    Test-Check -Name 'claude CLI' -Fix 'npm i -g @anthropic-ai/claude-code' -Body {
        $c = Get-Command claude -ErrorAction SilentlyContinue
        @{ Ok = [bool]$c; Detail = $(if ($c) { $c.Source } else { 'not on PATH' }) }
    }

    Test-Check -Name 'gh auth' -Fix 'gh auth login --web' -Body {
        $gh = Get-Command gh -ErrorAction SilentlyContinue
        if (-not $gh) { return @{ Ok = $false; Detail = 'gh not on PATH' } }
        $r = Invoke-Native -Command $gh.Source -Arguments @('auth', 'status')
        @{ Ok = ($r.Code -eq 0); Detail = $(if ($r.Code -eq 0) { 'logged in' } else { ($r.Output -split "`n")[0] }) }
    }

    Test-Check -Name 'brain 10 folders' -Fix $setupFix -Body {
        if (-not (Test-Path -LiteralPath $Repo)) { return @{ Ok = $false; Detail = "repo missing: $Repo" } }
        $wanted = @('personal', 'business', 'knowledge', 'knowledge\competitors', 'decisions', 'inbox', 'skills', 'content', 'scratch', 'notes')
        $missing = @($wanted | Where-Object { -not (Test-Path -LiteralPath (Join-Path $Repo $_)) })
        @{ Ok = ($missing.Count -eq 0); Detail = $(if ($missing.Count -eq 0) { '10/10' } else { 'missing: ' + ($missing -join ', ') }) }
    }

    Test-Check -Name 'guide git HEAD' -Fix ('git -C "' + $Guide + '" add -A; git -C "' + $Guide + '" commit -m "init"') -Body {
        if (-not (Test-Path -LiteralPath (Join-Path $Guide '.git'))) { return @{ Ok = $false; Detail = 'not a git repo' } }
        $g = Get-Command git -ErrorAction SilentlyContinue
        if (-not $g) { return @{ Ok = $false; Detail = 'git not on PATH' } }
        $r = Invoke-Native -Command $g.Source -Arguments @('-C', $Guide, 'rev-parse', '--verify', 'HEAD')
        @{ Ok = ($r.Code -eq 0); Detail = $(if ($r.Code -eq 0) { 'HEAD ' + $r.Output.Substring(0, [Math]::Min(7, $r.Output.Length)) } else { 'no commit yet' }) }
    }

    Test-Check -Name 'guide-version sha' -Fix ('(git -C "' + $Guide + '" rev-parse --short HEAD).Trim() | Set-Content (Join-Path $env:LOCALAPPDATA "second-brain\guide-version.txt")') -Body {
        $stateDir = Join-Path $env:LOCALAPPDATA 'second-brain'
        $file = Join-Path $stateDir 'guide-version.txt'
        if (-not (Test-Path -LiteralPath $file)) { return @{ Ok = $false; Detail = "missing $file" } }
        $sha = ([IO.File]::ReadAllText($file)).Trim()
        @{ Ok = ($sha -match '^[0-9a-fA-F]{7,40}$'); Detail = "sha=$sha" }
    }

    Test-Check -Name 'thai roundtrip $B\notes' -Fix $setupFix -Body {
        $notes = Join-Path $Repo 'notes'
        if (-not (Test-Path -LiteralPath $notes)) { return @{ Ok = $false; Detail = 'notes\ missing - run setup.ps1' } }
        $probe = 'ทดสอบภาษาไทย ๑๒๓ กาแฟ'
        $tmp = Join-Path $notes 'thai-roundtrip.tmp'
        try {
            [IO.File]::WriteAllText($tmp, $probe, [Text.UTF8Encoding]::new($false))
            $back = [IO.File]::ReadAllText($tmp, [Text.UTF8Encoding]::new($false))
            $bytes = [IO.File]::ReadAllBytes($tmp)
            $bom = ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF)
            @{ Ok = (($back -eq $probe) -and (-not $bom)); Detail = $(if ($back -ne $probe) { 'read-back differs' } elseif ($bom) { 'BOM found' } else { 'utf8-no-bom ok' }) }
        }
        finally {
            if (Test-Path -LiteralPath $tmp) { Remove-Item -LiteralPath $tmp -Force -ErrorAction SilentlyContinue }
        }
    }
}

Write-Host ''
Write-Host ('=== check-machine ({0}) ===' -f $Profile)
Write-Host ('{0,-4} {1,-24} {2}' -f 'สถานะ', 'รายการตรวจ', 'ค่า / รายละเอียด')
foreach ($row in $script:rows) {
    $tag = if ($row.Ok) { '[OK]' } else { '[XX]' }
    Write-Host ('{0,-4} {1,-24} {2}' -f $tag, $row.Name, $row.Detail)
    if (-not $row.Ok -and $row.Fix) {
        Write-Host ('     fix: {0}' -f $row.Fix)
    }
}

$failed = @($script:rows | Where-Object { -not $_.Ok })
Write-Host ''
Write-Output ('RESULT: FAIL={0} PASS={1}' -f $failed.Count, ($script:rows.Count - $failed.Count))
if ($failed.Count -gt 0) {
    Write-Output ('FAIL check-machine profile={0} failed={1}' -f $Profile, $failed.Count)
    exit 1
}
Write-Output ('PASS check-machine profile={0} checks={1}' -f $Profile, $script:rows.Count)
exit 0
