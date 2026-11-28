#Requires -Version 7.0
# The guide repo checks itself: structure, time honesty, encoding. Run before every commit.
[CmdletBinding()]
param(
    [string]$Guide = (Split-Path -Parent $PSScriptRoot)
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::InputEncoding  = [Text.UTF8Encoding]::new($false)
$OutputEncoding           = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$fail = 0
function Invoke-Check {
    param([string]$Name, [string[]]$Command)
    $out = & $Command[0] $Command[1..($Command.Count - 1)] 2>&1 | Out-String
    $last = ($out.Trim() -split "`r?`n" | Where-Object { $_ -match '^(PASS|FAIL) ' } | Select-Object -Last 1)
    if (-not $last) { $last = "FAIL $Name produced no PASS/FAIL line" }
    Write-Host ("{0,-16} {1}" -f $Name, $last)
    if ($last -like 'FAIL *') { $script:fail++ }
}

Invoke-Check 'paths'  @('pwsh','-NoProfile','-File',"$PSScriptRoot\check-paths.ps1",'-Guide',$Guide)
Invoke-Check 'times'  @('pwsh','-NoProfile','-File',"$PSScriptRoot\check-times.ps1",'-Guide',$Guide)
Invoke-Check 'encoding' @('pwsh','-NoProfile','-File',"$PSScriptRoot\check-encoding.ps1",'-Repo',$Guide,'-Path',$Guide)

# Every stage's gate is a 4-column table; a missing table means the gate was written as prose.
$badTable = 0
Get-ChildItem "$Guide\stages" -Filter '*.md' | ForEach-Object {
    $out = & pwsh -NoProfile -File "$PSScriptRoot\check-table.ps1" -File $_.FullName -Cols 4 -Min 3 2>&1 | Out-String
    if ($out -notmatch 'PASS check-table') { $badTable++; Write-Host ("{0,-16} FAIL no 4-column gate table" -f $_.Name) }
}
if ($badTable -gt 0) { $script:fail++ } else { Write-Host ("{0,-16} {1}" -f 'gate-tables', "PASS all stage gate tables") }

if ($fail -gt 0) { Write-Host "FAIL verify-guide checks-failed=$fail"; exit 1 }
Write-Host "PASS verify-guide paths+times+encoding+tables"
exit 0
