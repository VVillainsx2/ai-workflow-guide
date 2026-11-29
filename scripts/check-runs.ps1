#Requires -Version 7.0
<#
check-runs.ps1 - does the unattended loop actually hold for N consecutive weeks?

What it proves (design.md section 3.11 / M8 gate 1):
  * N runs recorded by the scheduler that succeeded, produced a NEW commit with NEW content,
    started inside the trigger window declared in $S\schedule.json, and are >= MinGapDays
    apart with a first-to-last span >= MinSpanDays.

What it does NOT prove: that nobody pressed the button. Start-ScheduledTask runs the
registered action (which carries -Trigger scheduled) and produces an identical row; only
"press it three Mondays in a row inside the window" remains possible, and that costs more
than just letting it run.

Filter order (rows are dropped, then counted - never "the last N rows"):
  trigger=scheduled -> exit_code=0 -> commit_new -> not duplicate -> content_sha changed
  -> started present -> started inside [trigger day + start, + window_hours]

Exit: 0 = PASS, 1 = FAIL (gap/span), 3 = SKIP (not enough eligible runs yet, PRECONDITION).
#>
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [int]$Consecutive = 3,
  [int]$MinGapDays = 6,
  [int]$MinSpanDays = 12
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$S = Join-Path $env:LOCALAPPDATA 'second-brain'
$runsFile = Join-Path $S 'runs.jsonl'
$schedFile = Join-Path $S 'schedule.json'

if (-not (Test-Path $runsFile)) { "SKIP no run recorded yet ($runsFile)"; "PASS skip exit=3 eligible=0 need=$Consecutive"; exit 3 }
if (-not (Test-Path $schedFile)) {
  "FAIL missing $schedFile - run the registration snippet in M6 step 5 (schedule.json is the producer of the trigger window)"
  exit 1
}

try {
  $cfg = Get-Content $schedFile -Raw -Encoding utf8 | ConvertFrom-Json
  $days = @($cfg.days)
  $startAt = [TimeSpan]::Parse([string]$cfg.start)
  $windowH = [int]$cfg.window_hours
  if ($days.Count -eq 0 -or $windowH -le 0) { throw 'days/window_hours empty' }
} catch {
  "FAIL cannot read $schedFile : $($_.Exception.Message)"; exit 1
}

function Get-TriggerWindowStart([datetime]$d) {
  for ($i = 0; $i -lt 8; $i++) {
    $c = $d.Date.AddDays(-$i).Add($startAt)
    if (($days -contains $c.DayOfWeek.ToString()) -and ($c -le $d)) { return $c }
  }
  return $null
}

# ConvertFrom-Json turns ISO strings into [datetime] on PS7, so accept both shapes and never
# trust the current culture (th-TH would read 2026 as a Buddhist-calendar year).
$invariant = [Globalization.CultureInfo]::InvariantCulture
function ConvertTo-Started([object]$value) {
  if ($value -is [datetime]) { return $value }
  return [datetime]::ParseExact([string]$value, 'yyyy-MM-ddTHH:mm:ss', $invariant)
}
function ConvertTo-RunDate([object]$value) {
  if ($value -is [datetime]) { return $value.Date }
  return [datetime]::ParseExact([string]$value, 'yyyy-MM-dd', $invariant)
}

try {
  $all = @()
  foreach ($line in (Get-Content $runsFile -Encoding utf8)) {
    if (-not $line.Trim()) { continue }
    try { $all += ($line | ConvertFrom-Json) }
    catch { "FAIL $runsFile has a line that is not JSON: $line"; exit 1 }
  }
} catch {
  "FAIL cannot read $runsFile : $($_.Exception.Message)"; exit 1
}

$rows = @()
$eligible = @()
$prevSha = ''
foreach ($row in $all) {
  $why = ''
  if     ($row.trigger -ne 'scheduled')          { $why = 'trigger!=scheduled' }
  elseif ($row.exit_code -ne 0)                  { $why = "exit_code=$($row.exit_code)" }
  elseif (-not $row.commit_new)                  { $why = 'commit_new=false' }
  elseif ($row.duplicate)                        { $why = 'flagged duplicate' }
  elseif (-not $row.content_sha)                 { $why = 'no content_sha' }
  elseif ($row.content_sha -eq $prevSha)         { $why = 'duplicate content (same sha as previous row)' }
  elseif (-not $row.started)                     { $why = 'no started field' }
  else {
    try { $st = ConvertTo-Started $row.started }
    catch { $st = $null; $why = 'started is not parseable' }
    if (-not $why) {
      $w = Get-TriggerWindowStart $st
      if (-not $w) { $why = 'no trigger window' }
      else {
        $offsetH = ($st - $w).TotalHours
        if ($offsetH -lt 0 -or $offsetH -gt $windowH) {
          $why = ('outside window ({0:N1}h after {1})' -f $offsetH, $w.ToString('s'))
        }
      }
    }
  }
  if ($row.content_sha) { $prevSha = $row.content_sha }
  $rows += [pscustomobject]@{ run = $row; why = $why }
  if (-not $why) { $eligible += $row }
}

"window: days=$($days -join ',') start=$($cfg.start) window_hours=$windowH  gap>=$MinGapDays span>=$MinSpanDays need=$Consecutive"
"rows=$($all.Count) eligible=$($eligible.Count)"
"run_id                       started               date         exit  verdict"
foreach ($r in $rows) {
  $o = $r.run
  $verdict = if ($r.why) { "skip: $($r.why)" } else { 'counted' }
  $startedText = try { (ConvertTo-Started $o.started).ToString('yyyy-MM-ddTHH:mm:ss', $invariant) } catch { [string]$o.started }
  $dateText = try { (ConvertTo-RunDate $o.date).ToString('yyyy-MM-dd', $invariant) } catch { [string]$o.date }
  '  {0,-26} {1,-21} {2,-12} {3,-5} {4}' -f $o.run_id, $startedText, $dateText, $o.exit_code, $verdict
}
"discarded=$(@($rows | Where-Object { $_.why }).Count) counted=$($eligible.Count)"

if ($eligible.Count -lt $Consecutive) {
  "SKIP $($eligible.Count) eligible run(s) < $Consecutive - a weekly loop needs $Consecutive runs that are $MinGapDays+ days apart, started inside the trigger window"
  "PASS skip exit=3 eligible=$($eligible.Count) need=$Consecutive"
  exit 3
}

$last = @($eligible | Select-Object -Last $Consecutive)
$bad = 0
for ($k = 1; $k -lt $last.Count; $k++) {
  $gap = ((ConvertTo-RunDate $last[$k].date) - (ConvertTo-RunDate $last[$k - 1].date)).Days
  if ($gap -lt $MinGapDays) {
    "FAIL gap $gap day(s) between $((ConvertTo-RunDate $last[$k - 1].date).ToString('yyyy-MM-dd', $invariant)) and $((ConvertTo-RunDate $last[$k].date).ToString('yyyy-MM-dd', $invariant)) < $MinGapDays"
    $bad++
  }
}
$span = ((ConvertTo-RunDate $last[-1].date) - (ConvertTo-RunDate $last[0].date)).Days
if ($span -lt $MinSpanDays) {
  "FAIL span $span day(s) < $MinSpanDays - this is not $Consecutive consecutive weeks"
  $bad++
}
foreach ($o in $last) { "counted: $((ConvertTo-RunDate $o.date).ToString('yyyy-MM-dd', $invariant)) started=$((ConvertTo-Started $o.started).ToString('yyyy-MM-ddTHH:mm:ss', $invariant)) sha=$($o.content_sha)" }
if ($bad) { "FAIL $bad gap/span problem(s)"; exit 1 }
"PASS consecutive=$Consecutive gap>=$MinGapDays span=$span"
exit 0
