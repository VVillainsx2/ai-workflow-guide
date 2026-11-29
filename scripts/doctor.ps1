#Requires -Version 7.0
<#
doctor.ps1 - one command that answers "what do I do next" (M0 section 6).

It runs the three health checks the course already owns and then looks for the
artefacts of each module. Order is fixed and cheap-first:
  check-machine minimal (always) -> full (only when $B exists) -> check-remote (only when $B exists)
  -> verify-guide (the guide repo checks itself)
Then: one row per stage (data-driven table below), the FIRST unfinished stage,
and the exact command to run next.

Exit: 0 = guide healthy, 1 = something needs the learner, 3 = precondition missing.
Final line: PASS doctor next=<stage> | FAIL doctor <reason>
#>
[CmdletBinding()]
param(
    [string]$Repo = 'C:\dev\second-brain',
    [string]$Guide = (Split-Path -Parent $PSScriptRoot)
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

try { $Guide = (Resolve-Path -LiteralPath $Guide).Path } catch { }
$State = Join-Path $env:LOCALAPPDATA 'second-brain'
$script:rows = [System.Collections.Generic.List[object]]::new()

# One row per stage: Root picks the path root, Need is the artefact count that must exist.
# Paths are the §3 Artifact files of each stage file; wildcards are allowed (Test-Path -Path).
$stageProbes = @(
    @{ Stage = 1; Root = 'B'; Paths = @('business\costs.md'); Gate = '& "$G\scripts\check-brain.ps1" -Repo $B -Rules costs' }
    @{ Stage = 2; Root = 'B'; Paths = @('business\suppliers.md', 'personal\identity.md', 'notes\walls.md'); Gate = '& "$G\scripts\check-permissions.ps1" -Repo $B' }
    @{ Stage = 3; Root = 'B'; Paths = @('notes\answer-M3-q1.md', 'notes\verify-M3.md'); Gate = '& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q1.md -Min 3' }
    @{ Stage = 4; Root = 'B'; Paths = @('knowledge\competitors\*.md'); Gate = '& "$G\scripts\check-report.ps1" -Repo $B -File knowledge\competitors\<date>-shop-a.md -Rules fields' }
    @{ Stage = 5; Root = 'B'; Paths = @('skills\cafe-copywriter\SKILL.md'); Gate = '& "$G\scripts\check-skill.ps1" -Repo $B -Path skills\cafe-copywriter\SKILL.md' }
    @{ Stage = 6; Root = 'S'; Paths = @('schedule.json', 'runs.jsonl'); Gate = '& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 1' }
    @{ Stage = 7; Root = 'B'; Paths = @('notes\tooling-log.md', 'notes\runbook.md'); Gate = '& "$G\scripts\check-proof.ps1" -Repo $B -Tool <name>' }
    @{ Stage = 8; Root = 'B'; Paths = @('content\plan-*.md', 'product\PRODUCT-NOTES.md'); Gate = '& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3' }
)

$roots = @{ G = $Guide; B = $Repo; S = $State }

function Invoke-Script {
    param([string]$Label, [string[]]$Arguments)
    $prev = $ErrorActionPreference
    $ErrorActionPreference = 'Continue'
    try {
        $out = & pwsh @Arguments 2>&1 | Out-String
        $code = $LASTEXITCODE
    }
    finally { $ErrorActionPreference = $prev }
    $last = ($out.Trim() -split "`r?`n" | Where-Object { $_ -match '^(PASS|FAIL|PRECONDITION) ' } | Select-Object -Last 1)
    if (-not $last) { $last = "FAIL $Label produced no PASS/FAIL line"; $code = 1 }
    $script:rows.Add([pscustomobject]@{ Label = $Label; Line = $last; Code = $code })
    return @{ Code = $code; Line = $last; Output = $out }
}

# --- preconditions: without these nothing below can be true -------------------
if (-not (Test-Path -LiteralPath (Join-Path $Guide 'stages'))) {
    Write-Output ("FAIL doctor guide-missing stages\ not found in $Guide")
    exit 3
}
$stageFiles = @(Get-ChildItem -LiteralPath (Join-Path $Guide 'stages') -Filter '*.md' -File | Sort-Object Name)
if ($stageFiles.Count -eq 0) {
    Write-Output ("FAIL doctor guide-missing no stage files in $Guide\stages")
    exit 3
}
foreach ($name in @('check-machine.ps1', 'check-remote.ps1', 'verify-guide.ps1')) {
    if (-not (Test-Path -LiteralPath (Join-Path $Guide ('scripts\' + $name)))) {
        Write-Output ("FAIL doctor guide-missing scripts\$name")
        exit 3
    }
}

# --- health checks ------------------------------------------------------------
$hasRepo = Test-Path -LiteralPath $Repo

Invoke-Script -Label 'check-machine minimal' -Arguments @('-NoProfile', '-File', (Join-Path $Guide 'scripts\check-machine.ps1'), '-Profile', 'minimal', '-Guide', $Guide) | Out-Null

if ($hasRepo) {
    Invoke-Script -Label 'check-machine full' -Arguments @('-NoProfile', '-File', (Join-Path $Guide 'scripts\check-machine.ps1'), '-Profile', 'full', '-Repo', $Repo, '-Guide', $Guide) | Out-Null
    Invoke-Script -Label 'check-remote' -Arguments @('-NoProfile', '-File', (Join-Path $Guide 'scripts\check-remote.ps1'), '-Repo', $Repo) | Out-Null
}
else {
    $script:rows.Add([pscustomobject]@{ Label = 'check-machine full'; Line = "SKIP no repo at $Repo"; Code = 0 })
    $script:rows.Add([pscustomobject]@{ Label = 'check-remote'; Line = 'SKIP no repo yet'; Code = 0 })
}

Invoke-Script -Label 'verify-guide' -Arguments @('-NoProfile', '-File', (Join-Path $Guide 'scripts\verify-guide.ps1'), '-Guide', $Guide) | Out-Null

# --- stage progress: front matter for the title, probe table for the artefacts --
$titles = @{}
foreach ($file in $stageFiles) {
    $text = [IO.File]::ReadAllText($file.FullName, [Text.UTF8Encoding]::new($false))
    $front = [regex]::Match($text, '(?s)\A---\r?\n(?<fm>.*?)\r?\n---')
    if (-not $front.Success) { continue }
    $num = [regex]::Match($front.Groups['fm'].Value, '(?m)^stage:\s*(?<n>\d+(?:\.\d+)?)')
    $title = [regex]::Match($front.Groups['fm'].Value, '(?m)^title:\s*(?<t>.+)$')
    if ($num.Success) {
        # stage ids may be decimal (2.5, 2.6); the probe table uses the same string keys
        $key = $num.Groups['n'].Value
        if ([double]$key -ge 1) {
            $titles[$key] = @{
                Title = $(if ($title.Success) { $title.Groups['t'].Value.Trim() } else { "stage $key" })
                File  = $file.Name
            }
        }
    }
}

foreach ($probe in $stageProbes) {
    $root = $roots[$probe.Root]
    $found = 0
    foreach ($rel in $probe.Paths) {
        $full = Join-Path $root $rel
        if (Test-Path -Path $full) { $found++ }
    }
    $meta = $titles[([string]$probe.Stage)]
    $script:rows.Add([pscustomobject]@{
            Label = ("stage {0}" -f $probe.Stage)
            Line  = ("artefacts {0}/{1}" -f $found, $probe.Paths.Count)
            Code  = $(if ($found -eq $probe.Paths.Count) { 0 } else { 1 })
        })
    $probe.Found = $found
    $probe.Done = ($found -eq $probe.Paths.Count)
    $probe.Title = $(if ($meta) { $meta.Title } else { "stage $($probe.Stage)" })
    $probe.File = $(if ($meta) { $meta.File } else { '' })
}

# --- report -------------------------------------------------------------------
Write-Host ''
Write-Host ('=== doctor guide={0} repo={1} ===' -f $Guide, $Repo)
Write-Host ('{0,-24} {1}' -f 'รายการ', 'ผล')
foreach ($row in $script:rows) {
    $tag = if ($row.Line -like 'PASS*') { '[OK]' } elseif ($row.Line -like 'SKIP*') { '[--]' } else { '[XX]' }
    Write-Host ('{0,-4} {1,-20} {2}' -f $tag, $row.Label, $row.Line)
}

$machine = @($script:rows | Where-Object { $_.Label -like 'check-machine*' -and $_.Line -like 'FAIL*' })
$guideBad = @($script:rows | Where-Object { $_.Label -eq 'verify-guide' -and $_.Line -like 'FAIL*' })
$remoteBad = @($script:rows | Where-Object { $_.Label -eq 'check-remote' -and $_.Line -like 'FAIL*' })

$next = @($stageProbes | Where-Object { -not $_.Done } | Sort-Object Stage | Select-Object -First 1)
$done = @($stageProbes | Where-Object { $_.Done }).Count

Write-Host ''
Write-Host ('สุขภาพหลักสูตร: {0}/{1} module มี artefact ครบ · verify-guide={2} · check-machine={3} · check-remote={4}' -f `
        $done, $stageProbes.Count,
        $(if ($guideBad.Count -eq 0) { 'PASS' } else { 'FAIL' }),
        $(if ($machine.Count -eq 0) { 'PASS' } else { 'FAIL' }),
        $(if (-not $hasRepo) { 'n/a (ยังไม่มี $B)' } elseif ($remoteBad.Count -eq 0) { 'PASS' } else { 'FAIL' }))

if ($next) {
    Write-Host ''
    Write-Host ('FIRST UNFINISHED: stage {0} — {1}' -f $next.Stage, $next.Title)
    Write-Host ('ARTEFACTS: {0}/{1} มีแล้ว' -f $next.Found, $next.Paths.Count)
    Write-Host ('OPEN: {0}' -f (Join-Path $Guide ('stages\' + $next.File)))
    Write-Host ('RUN:  {0}' -f $next.Gate)
}
else {
    Write-Host ''
    Write-Host 'FIRST UNFINISHED: ไม่มี — ครบทั้ง 8 module'
    Write-Host ('RUN:  & "$G\scripts\verify-guide.ps1" -Guide $G')
}
Write-Host ''

if ($guideBad.Count -gt 0) {
    Write-Output 'FAIL doctor guide-unhealthy'
    exit 1
}
if ($machine.Count -gt 0) {
    Write-Output 'FAIL doctor machine'
    exit 1
}
if ($remoteBad.Count -gt 0) {
    Write-Output ("FAIL doctor remote " + ($remoteBad[0].Line -replace '^FAIL\s*', ''))
    exit 1
}
if (-not $next) {
    Write-Output 'PASS doctor next=done'
    exit 0
}
Write-Output ('PASS doctor next={0}' -f $next.Stage)
exit 0
