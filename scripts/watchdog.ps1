#Requires -Version 7.0
<#
watchdog.ps1 - makes a dead automation visible.

A heartbeat that only records "the script ran" is the mechanism that guarantees nobody
notices. So this script asks three questions, in this order:
  1. has a scheduled run ever succeeded?            ($S\last-success.txt missing)
  2. is the last success older than 7 days?         (> one missed weekly slot)
  3. did the latest scheduled run fail?             (last row in runs.jsonl with exit != 0)

Any "yes" -> write $Repo\inbox\NEEDS-HUMAN-<date>.md (exit 2).
No "yes"  -> delete the flag (it must disappear on its own; nobody should have to remember).

last-success.txt is the real heartbeat; last-run.txt only says when the wrapper last ran
and has no right to clear the flag.

Exit: 0 = healthy, 2 = flag written, 3 = PRECONDITION (state dir not bootstrapped yet).
#>
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain'
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$S = Join-Path $env:LOCALAPPDATA 'second-brain'
$okFile = Join-Path $S 'last-success.txt'
$runsFile = Join-Path $S 'runs.jsonl'
$flag = Join-Path $Repo ('inbox\NEEDS-HUMAN-' + (Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) + '.md')

if (-not (Test-Path $Repo)) { "PRECONDITION repo not found: $Repo"; "FAIL exit=3 precondition repo"; exit 3 }
if (-not (Test-Path $S)) {
  "PRECONDITION state dir $S does not exist - run bootstrap.ps1 first"
  "FAIL exit=3 precondition state"
  exit 3
}

try {
  $why = @()

  if (-not (Test-Path $okFile)) {
    $why += 'no successful scheduled run ever recorded (last-success.txt missing)'
  } else {
    $age = ((Get-Date) - (Get-Item $okFile).LastWriteTime).TotalDays
    if ($age -gt 7) { $why += ('last success {0:N1} days ago (a weekly task was expected)' -f $age) }
  }

  if (Test-Path $runsFile) {
    $scheduled = @(
      Get-Content $runsFile -Encoding utf8 |
        Where-Object { $_.Trim() } |
        ForEach-Object { $_ | ConvertFrom-Json } |
        Where-Object { $_.trigger -eq 'scheduled' }
    )
    $lastScheduled = $scheduled | Select-Object -Last 1
    if ($lastScheduled -and $lastScheduled.exit_code -ne 0) {
      $why += "latest scheduled run failed: run_id=$($lastScheduled.run_id) exit_code=$($lastScheduled.exit_code)"
    }
  } else {
    $why += 'no runs.jsonl - the wrapper never wrote a row'
  }

  if ($why.Count -gt 0) {
    New-Item -ItemType Directory -Force (Split-Path $flag) | Out-Null
    Set-Content -Path $flag -Encoding utf8NoBOM -Value (@(
        '# NEEDS HUMAN - weekly loop',
        "checked: $((Get-Date).ToString('s'))",
        "repo:    $Repo"
      ) + ($why | ForEach-Object { "reason:  $_" }) + @(
        'next:    Get-ScheduledTaskInfo -TaskName cafe-weekly | Format-List LastRunTime,LastTaskResult,NumberOfMissedRuns',
        "log:     $Repo\inbox\weekly-log-*.md",
        "runbook: $Repo\notes\runbook.md"
      ))
    "FAIL $($why.Count) reason(s) - wrote $flag"
    exit 2
  }

  if (Test-Path $flag) { Remove-Item $flag -Force }
  "PASS no flag, last success ok"
  exit 0
}
catch {
  "FAIL exit=3 watchdog could not evaluate: $($_.Exception.Message)"
  exit 3
}
