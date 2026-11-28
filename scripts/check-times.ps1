#Requires -Version 7.0
# check-times.ps1 - proves declared minutes match declared session length (design 2.1, row check-times).
# Read-only. A stage that says 90 minutes and schedules 112 must fail, not look plausible.

[CmdletBinding()]
param(
    [string]$Guide = (Split-Path -Parent $PSScriptRoot)
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$stageDir = Join-Path $Guide 'stages'
$invariant = [Globalization.CultureInfo]::InvariantCulture
$script:problems = [System.Collections.Generic.List[string]]::new()
$numberFormat = '0.##'

$stageFiles = @()
if (Test-Path -LiteralPath $stageDir) {
    $stageFiles = @(Get-ChildItem -LiteralPath $stageDir -Filter '*.md' -File | Sort-Object Name)
}
if ($stageFiles.Count -eq 0) {
    Write-Output ('FAIL check-times no stage files in ' + $stageDir)
    exit 1
}

$rows = [System.Collections.Generic.List[object]]::new()

foreach ($file in $stageFiles) {
    $name = $file.Name
    try {
        $text = [IO.File]::ReadAllText($file.FullName, [Text.UTF8Encoding]::new($false))
    }
    catch {
        $script:problems.Add($name + ': unreadable - ' + $_.Exception.Message)
        continue
    }

    $front = [regex]::Match($text, '(?s)\A---\r?\n(?<fm>.*?)\r?\n---')
    if (-not $front.Success) {
        $script:problems.Add($name + ': no frontmatter block')
        continue
    }
    $fm = $front.Groups['fm'].Value

    $timeMatch = [regex]::Match($fm, '(?m)^time_h:\s*(?<v>[0-9]+(?:\.[0-9]+)?)')
    $timeH = [double]0
    $hasTime = $timeMatch.Success
    if ($hasTime) {
        $timeH = [double]::Parse($timeMatch.Groups['v'].Value, $invariant)
    }
    else {
        $script:problems.Add($name + ': frontmatter has no time_h')
    }

    $sessMatch = [regex]::Match($fm, '(?m)^sessions:\s*\[(?<v>[^\]]*)\]')
    $sessions = @()
    if ($sessMatch.Success) {
        foreach ($part in ($sessMatch.Groups['v'].Value -split ',')) {
            $trimmed = $part.Trim()
            if ($trimmed -match '^\d+$') { $sessions += [int]$trimmed }
        }
    }
    if ($sessions.Count -eq 0) {
        $script:problems.Add($name + ': frontmatter has no sessions: [..]')
    }

    # Only labels inside a step carry minutes; "(20, S2)" and "(90 นาที, S1)" are both legal.
    $labelMatches = [regex]::Matches($text, '\(\s*(?<min>\d+)\s*(?:นาที|min|m)?\s*,\s*S(?<s>\d+)\s*\)')
    if ($labelMatches.Count -eq 0) {
        $script:problems.Add($name + ': no step label "(minutes, S#)"')
    }

    $sums = @{}
    foreach ($label in $labelMatches) {
        $sessNo = [int]$label.Groups['s'].Value
        $minutes = [int]$label.Groups['min'].Value
        if (-not $sums.ContainsKey($sessNo)) { $sums[$sessNo] = 0 }
        $sums[$sessNo] = $sums[$sessNo] + $minutes
    }

    $status = 'OK'
    $computedParts = @()
    $total = 0
    for ($i = 1; $i -le $sessions.Count; $i++) {
        $declared = $sessions[$i - 1]
        if (-not $sums.ContainsKey($i)) {
            $script:problems.Add(('{0}: no step label for S{1}' -f $name, $i))
            $computedParts += ('S{0}=-/{1}' -f $i, $declared)
            $status = 'FAIL'
            continue
        }
        $got = $sums[$i]
        $total += $got
        $minAllowed = [math]::Ceiling($declared * 0.8)
        if ($got -gt $declared) {
            $script:problems.Add(('{0}: S{1} = {2} min > declared {3} min' -f $name, $i, $got, $declared))
            $status = 'FAIL'
        }
        elseif ($got -lt $minAllowed) {
            $script:problems.Add(('{0}: S{1} = {2} min < 80% of {3} min (min {4})' -f $name, $i, $got, $declared, $minAllowed))
            $status = 'FAIL'
        }
        $computedParts += ('S{0}={1}/{2}' -f $i, $got, $declared)
    }

    foreach ($key in $sums.Keys) {
        if ($key -lt 1 -or $key -gt $sessions.Count) {
            $script:problems.Add(('{0}: label uses S{1} but only {2} session(s) declared' -f $name, $key, $sessions.Count))
            $status = 'FAIL'
        }
    }

    $expected = 0
    if ($hasTime) { $expected = $timeH * 60 }
    if ($hasTime) {
        $tolerance = $expected * 0.10
        if ([math]::Abs($total - $expected) -gt $tolerance) {
            $script:problems.Add(('{0}: total {1} min vs time_h*60 = {2} min (allowed +/-10%)' -f $name, $total, $expected))
            $status = 'FAIL'
        }
    }

    $rows.Add([pscustomobject]@{
            Name     = $name
            TimeH    = $(if ($hasTime) { $timeH.ToString($numberFormat, $invariant) } else { '?' })
            Declared = ($sessions -join '/')
            Computed = ($computedParts -join ' ')
            Total    = ('{0}/{1}' -f $total, $expected.ToString($numberFormat, $invariant))
            Status   = $status
        })
}

Write-Host ('guide: ' + $Guide)
Write-Host ('{0,-34} {1,6} {2,-12} {3,-20} {4,-12} {5}' -f 'stage', 'time_h', 'sessions', 'computed', 'total', 'status')
foreach ($row in $rows) {
    Write-Host ('{0,-34} {1,6} {2,-12} {3,-20} {4,-12} {5}' -f $row.Name, $row.TimeH, $row.Declared, $row.Computed, $row.Total, $row.Status)
}
Write-Host ''
foreach ($p in $script:problems) {
    Write-Host ('  ' + $p)
}

if ($script:problems.Count -gt 0) {
    Write-Output ('RESULT: check-times stages={0} violations={1}' -f $stageFiles.Count, $script:problems.Count)
    Write-Output ('FAIL check-times stages={0} violations={1}' -f $stageFiles.Count, $script:problems.Count)
    exit 1
}
Write-Output ('PASS check-times stages={0}' -f $stageFiles.Count)
exit 0
