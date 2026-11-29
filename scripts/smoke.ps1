#Requires -Version 7.0
<#
smoke.ps1 - the weekly 10-minute canary (design.md section 6.1).

Runs the same three cold questions every week against the brain, checks that every citation
they emit points at a real, non-blank line, and prints the operational evidence a human would
otherwise ask for one command at a time: the last three runs.jsonl rows, the NEEDS-HUMAN
flags, and Get-ScheduledTaskInfo for both registered tasks (cafe-weekly + cafe-watchdog).

Answers are machine state: $S\smoke\<date>\qN.md. The report is a repo artifact:
$Repo\inbox\smoke-<date>.md.

-Min 1 and no -RequireNumber on purpose: correct answers cite prose lines (e.g. AGENTS.md:3),
so demanding a number would fail a good answer.

Exit: 0 = all three questions answered with valid citations, 1 = at least one failed,
      3 = PRECONDITION (repo missing, claude not resolvable, state not bootstrapped).
#>
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [string]$TaskName = 'cafe-weekly',
  [string]$WatchdogTaskName = 'cafe-watchdog'
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$S = Join-Path $env:LOCALAPPDATA 'second-brain'
$today = (Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
$dayDir = Join-Path $S ('smoke\' + $today)
$report = Join-Path $Repo ('inbox\smoke-' + $today + '.md')

# The three canary questions are fixed text, not generated: the whole point is that the same
# question is asked every week so a capability regression is visible as a diff.
$questions = @(
  'cite-structure: Which three files define what an agent may write in this repo? Answer in Thai, one line per file, each line ending with path:line.',
  'cite-source: Which file holds the numbers this week''s content plan must come from? Answer in Thai with path:line.',
  'cite-rule: Which line states the rule for files that hold prices? Answer in Thai with path:line.'
)

function Exit-With([string]$message, [int]$code) { $message | Write-Output; exit $code }

if (-not (Test-Path $Repo)) { Exit-With "PRECONDITION repo not found: $Repo" 3 }
if (-not (Test-Path $S)) { Exit-With "PRECONDITION state dir $S missing - run bootstrap.ps1 first" 3 }

try {
  $pathFile = Join-Path $S 'claude-path.txt'
  $claudeExe = ''
  if (Test-Path $pathFile) { $claudeExe = (Get-Content $pathFile -Raw).Trim() }
  if (-not $claudeExe -or -not (Test-Path $claudeExe)) {
    $found = @(Get-Command claude -CommandType Application -ErrorAction SilentlyContinue) | Select-Object -First 1
    if (-not $found) { Exit-With "PRECONDITION claude not found on PATH and no valid $pathFile" 3 }
    $claudeExe = $found.Source
    Set-Content $pathFile -Value $claudeExe
  }

  New-Item -ItemType Directory -Force $dayDir, (Split-Path $report) | Out-Null
  $citationsScript = Join-Path $Guide 'scripts\check-citations.ps1'
  if (-not (Test-Path $citationsScript)) {
    Exit-With "PRECONDITION check-citations.ps1 missing at $citationsScript" 3
  }

  $lines = @("# smoke $today", "repo: $Repo", "claude: $claudeExe", '')
  $failures = 0

  for ($i = 0; $i -lt $questions.Count; $i++) {
    $q = $questions[$i]
    $answerFile = Join-Path $dayDir ('q' + ($i + 1) + '.md')
    $agentExit = -1; $answer = ''
    Push-Location $Repo
    try {
      $answer = (& $claudeExe -p $q --allowedTools 'Read,Grep,Glob' 2>&1 | Out-String)
      $agentExit = $LASTEXITCODE
    } finally { Pop-Location }
    Set-Content -Path $answerFile -Value $answer

    $citeExit = 1; $citeOut = ''
    try {
      $citeOut = (& $citationsScript -Repo $Repo -Answer $answerFile -Min 1 2>&1 | Out-String)
      $citeExit = $LASTEXITCODE
    } catch { $citeOut = "check-citations threw: $($_.Exception.Message)"; $citeExit = 1 }

    $ok = ($agentExit -eq 0) -and ($citeExit -eq 0)
    if (-not $ok) { $failures++ }
    $lines += @(
      "## q$($i + 1) $($q.Split(':')[0])",
      "agent_exit: $agentExit  check_citations_exit: $citeExit  verdict: $(if ($ok) { 'ok' } else { 'attention' })",
      "answer: $answerFile",
      (($citeOut.Trim() -split "`r?`n") | Select-Object -Last 1),
      ''
    )
    ("q{0} agent_exit={1} citations_exit={2} {3}" -f ($i + 1), $agentExit, $citeExit, $(if ($ok) { 'ok' } else { 'ATTENTION' }))
  }

  # last three runs.jsonl rows - the same evidence check-runs reads, shown raw
  $runsFile = Join-Path $S 'runs.jsonl'
  $lines += @('## last 3 runs.jsonl')
  $tail = @()
  if (Test-Path $runsFile) {
    $tail = @(Get-Content $runsFile -Encoding utf8 | Where-Object { $_.Trim() } | Select-Object -Last 3)
  }
  if ($tail.Count -eq 0) { $lines += 'none' }
  foreach ($row in $tail) {
    try {
      $o = $row | ConvertFrom-Json
      $lines += ('{0} started={1} trigger={2} exit={3} commit_new={4} sha={5}' -f $o.run_id, $o.started, $o.trigger, $o.exit_code, $o.commit_new, $o.content_sha)
    } catch { $lines += "unparseable: $row" }
  }

  # NEEDS-HUMAN flags
  $lines += @('', '## NEEDS-HUMAN flags')
  $flags = @(Get-ChildItem (Join-Path $Repo 'inbox') -Filter 'NEEDS-HUMAN-*.md' -ErrorAction SilentlyContinue)
  if ($flags.Count -eq 0) { $lines += 'none' } else { $lines += $flags.Name }

  # both tasks: if either is missing or stale the loop is not what the user thinks it is
  $lines += @('', '## scheduled tasks')
  foreach ($name in @($TaskName, $WatchdogTaskName)) {
    try {
      $ti = Get-ScheduledTaskInfo -TaskName $name -ErrorAction Stop
      $lines += ('{0}: last_run={1} last_result={2} missed={3}' -f $name, $ti.LastRunTime.ToString('s'), $ti.LastTaskResult, $ti.NumberOfMissedRuns)
    } catch {
      $lines += ('{0}: MISSING (Get-ScheduledTaskInfo failed)' -f $name)
      $failures++
    }
  }

  Set-Content -Path $report -Value $lines
  if ($failures -gt 0) { "FAIL $failures finding(s) - report: $report"; exit 1 }
  "PASS 3 questions cited, report: $report"
  exit 0
}
catch {
  "FAIL exit=1 smoke crashed: $($_.Exception.Message)"
  exit 1
}
