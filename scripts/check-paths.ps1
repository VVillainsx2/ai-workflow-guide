#Requires -Version 7.0
# check-paths.ps1 - enforces the path/variable contract of the guide (design section 3, row check-paths).
# Read-only. One line per violation so a failure is diagnosable without rerunning.

[CmdletBinding()]
param(
    [string]$Guide = (Split-Path -Parent $PSScriptRoot)
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$scriptDir = Join-Path $Guide 'scripts'
$stageDir = Join-Path $Guide 'stages'
$script:violations = [System.Collections.Generic.List[string]]::new()

function Add-Violation {
    param([string]$Where, [string]$Message)
    $script:violations.Add($Where + ': ' + $Message)
}

function Get-LineNumber {
    param([string]$Text, [int]$Index)
    $safe = [Math]::Min([Math]::Max($Index, 0), $Text.Length)
    return ($Text.Substring(0, $safe) -split "`n").Count
}

$stageFiles = @()
if (Test-Path -LiteralPath $stageDir) {
    $stageFiles = @(Get-ChildItem -LiteralPath $stageDir -Filter '*.md' -File | Sort-Object Name)
}
if ($stageFiles.Count -eq 0) {
    Add-Violation 'stages' ('no stage files in ' + $stageDir)
}

foreach ($file in $stageFiles) {
    try {
        $text = [IO.File]::ReadAllText($file.FullName, [Text.UTF8Encoding]::new($false))
    }
    catch {
        Add-Violation $file.Name ('unreadable: ' + $_.Exception.Message)
        continue
    }

    # $S undeclared once wrote guide-version.txt to C:\ - the first block must set all three.
    $block = [regex]::Match($text, '(?ms)^```[^\r\n]*\r?\n(?<body>.*?)^```')
    if (-not $block.Success) {
        Add-Violation $file.Name 'no fenced code block (design 0.5)'
    }
    else {
        $body = $block.Groups['body'].Value
        foreach ($name in @('G', 'B', 'S')) {
            if (-not [regex]::IsMatch($body, ('(?m)^\s*\$' + $name + '\s*='))) {
                Add-Violation $file.Name ('first code block does not declare $' + $name)
            }
        }
    }

    foreach ($m in [regex]::Matches($text, '(?m)(?:^|[;&|])\s*(?:&\s+)?scripts\\[^\s"'']+')) {
        Add-Violation $file.Name ('line ' + (Get-LineNumber $text $m.Index) + ': bare scripts\ command (use $G\scripts\...)')
    }

    $reported = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($m in [regex]::Matches($text, '(?i)scripts[\\/](?<n>[A-Za-z0-9_.\-]+\.ps1)')) {
        $name = $m.Groups['n'].Value
        if (-not $reported.Add($name)) { continue }
        if (-not (Test-Path -LiteralPath (Join-Path $scriptDir $name))) {
            Add-Violation $file.Name ('references missing script ' + $name)
        }
    }

    foreach ($m in [regex]::Matches($text, '(?i)Set-Location\s+[''"]?C:\\dev\\')) {
        Add-Violation $file.Name ('line ' + (Get-LineNumber $text $m.Index) + ': Set-Location C:\dev\ (scripts must take -Repo / -Guide)')
    }
}

$psFiles = @()
if (Test-Path -LiteralPath $scriptDir) {
    $psFiles = @(Get-ChildItem -LiteralPath $scriptDir -Filter '*.ps1' -File | Sort-Object Name)
}
if ($psFiles.Count -eq 0) {
    Add-Violation 'scripts' ('no scripts in ' + $scriptDir)
}

foreach ($file in $psFiles) {
    try {
        $bytes = [IO.File]::ReadAllBytes($file.FullName)
        $text = [IO.File]::ReadAllText($file.FullName, [Text.UTF8Encoding]::new($false))
    }
    catch {
        Add-Violation $file.Name ('unreadable: ' + $_.Exception.Message)
        continue
    }

    # Windows PowerShell 5.1 reads a BOM-less .ps1 as CP874 on Thai locale; non-ASCII bytes turn to garbage.
    if ($text -match '#Requires -Version 5\.1') {
        $high = 0
        foreach ($b in $bytes) {
            if ($b -gt 127) { $high++ }
        }
        if ($high -gt 0) {
            Add-Violation $file.Name ("${high} byte(s) >0x7F but the file declares #Requires 5.1")
        }
    }

    if (-not [regex]::IsMatch($text, '(?m)^[^\r\n]*["'']PASS ')) {
        Add-Violation $file.Name 'no line printing a PASS result'
    }
    if (-not [regex]::IsMatch($text, '(?m)^[^\r\n]*["'']FAIL ')) {
        Add-Violation $file.Name 'no line printing a FAIL result'
    }
}

Write-Host ('guide: ' + $Guide)
Write-Host ('stages={0} scripts={1}' -f $stageFiles.Count, $psFiles.Count)
foreach ($v in $script:violations) {
    Write-Host ('  ' + $v)
}
Write-Host ''
if ($script:violations.Count -gt 0) {
    Write-Output ('RESULT: check-paths violations={0}' -f $script:violations.Count)
    Write-Output ('FAIL check-paths violations={0}' -f $script:violations.Count)
    exit 1
}
Write-Output ('PASS check-paths stages={0} scripts={1}' -f $stageFiles.Count, $psFiles.Count)
exit 0
