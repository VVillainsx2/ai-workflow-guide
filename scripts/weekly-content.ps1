#Requires -Version 7.0
<#
weekly-content.ps1 - one run of the weekly draft loop (manual or scheduled).

Contract (design.md section 3.10):
  * Push-Location $Repo before calling the agent (Task Scheduler starts in System32).
  * The prompt is a template: {{REPO}} / {{OUT}} / {{STAMP}} are substituted at run time,
    so no shop path is ever baked into the product.
  * PASS/FAIL is the last printed line; the exit code carries the diagnosis.
  * -DryRun writes the draft to $Repo\scratch and the log to $S\dryrun; it never touches
    git, runs.jsonl or last-content-sha.txt (so a rehearsal cannot burn the real week).

Exit codes:
  0 = draft exists, 3+ posts, new commit (duplicate content may still be 0 - check-runs
      does not count it)
  2 = agent failed (read the "--- agent ---" block of the log)
  3 = PRECONDITION missing, or the agent produced no draft
  4 = git add failed      5 = git commit failed      6 = nothing to commit
  7 = draft too small (<200 bytes or fewer than 3 "## post N" blocks)
  9 = agent wrote NEEDS-DATA (data missing, nothing committed, no week counted)

Machine state lives only under $env:LOCALAPPDATA\second-brain ($S).
#>
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [ValidateSet('scheduled', 'manual')][string]$Trigger = 'scheduled',
  [switch]$DryRun,
  [string]$TaskName = 'cafe-weekly'
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$S = Join-Path $env:LOCALAPPDATA 'second-brain'
$invariant = [Globalization.CultureInfo]::InvariantCulture   # th-TH would format years as 2569
$stamp = (Get-Date).ToString('yyyy-MM-dd-HHmmss', $invariant)
$start = Get-Date
$runId = "$stamp-$([guid]::NewGuid().ToString('N').Substring(0, 8))"

function Exit-With([string]$message, [int]$code) {
  $message | Write-Output
  exit $code
}

if (-not (Test-Path $Repo)) {
  Exit-With "PRECONDITION repo not found: $Repo" 3
}
$promptCandidates = @(
  (Join-Path $Guide 'templates\weekly-content.prompt.md'),
  (Join-Path $Guide 'prompts\05-weekly-content.md')
)
$promptFile = $promptCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $promptFile) {
  Exit-With "PRECONDITION prompt template missing: $($promptCandidates[0])" 3
}

$agentOut = ''; $agentExit = -1; $gitOut = ''
$gitAddExit = -1; $gitCommitExit = -1
$commitNew = $false; $gitSha = ''; $headBefore = ''
$draftExists = $false; $draftText = ''; $bytes = 0
$needsData = $false; $duplicate = $false; $contentSha = ''; $prevSha = ''
$postCount = 0; $tooSmall = $false
$taskLastRun = 'MISSING'; $taskLastResult = 'MISSING'; $missedWeeks = 'MISSING'
$claudeVersion = 'MISSING'

try {
  New-Item -ItemType Directory -Force $S | Out-Null

  if ($DryRun) {
    $outDir = Join-Path $Repo 'scratch'
    $logDir = Join-Path $S 'dryrun'
    $rel = "scratch/weekly-$stamp.md"
  } else {
    $outDir = Join-Path $Repo 'inbox'
    $logDir = Join-Path $Repo 'inbox'
    $rel = "inbox/weekly-$stamp.md"
  }
  New-Item -ItemType Directory -Force $outDir, $logDir | Out-Null
  $out = Join-Path $Repo $rel
  $log = Join-Path $logDir "weekly-log-$stamp.md"

  # ---- pinned claude path (cache in $S; a stale node path is re-resolved, not fatal) ----
  $pathFile = Join-Path $S 'claude-path.txt'
  $claudeExe = ''
  if (Test-Path $pathFile) { $claudeExe = (Get-Content $pathFile -Raw).Trim() }
  if (-not $claudeExe -or -not (Test-Path $claudeExe)) {
    $found = @(Get-Command claude -CommandType Application -ErrorAction SilentlyContinue) | Select-Object -First 1
    if (-not $found) {
      Exit-With "PRECONDITION claude not on PATH and no valid $pathFile" 3
    }
    $claudeExe = $found.Source
    Set-Content $pathFile -Value $claudeExe
  }

  $raw = Get-Content $promptFile -Raw -Encoding utf8
  $prompt = $raw.Replace('{{REPO}}', $Repo).Replace('{{OUT}}', $out).Replace('{{STAMP}}', $stamp)
  $allowed = 'Read,Write,Grep,Glob'   # no git, no bash: only the wrapper touches git

  if (-not $DryRun) {
    Push-Location $Repo
    try {
      $headBefore = (& git rev-parse HEAD 2>$null | Out-String).Trim()
      if ($LASTEXITCODE -ne 0) { throw 'not a git repository (or no HEAD commit)' }
    } finally { Pop-Location }
  }

  # Evidence that Task Scheduler started this run: LastRunTime read at this second.
  try {
    $ti = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction Stop
    $taskLastRun = $ti.LastRunTime.ToString('s')
    $taskLastResult = [string]$ti.LastTaskResult
    $missedWeeks = [string]$ti.NumberOfMissedRuns
  } catch { }

  Push-Location $Repo
  try {
    $agentOut = (& $claudeExe -p $prompt --permission-mode acceptEdits --allowedTools $allowed 2>&1 | Out-String)
    $agentExit = $LASTEXITCODE
  } finally { Pop-Location }
  try { $claudeVersion = ((& $claudeExe --version 2>&1 | Out-String).Trim() -split "`r?`n")[0] } catch { $claudeVersion = 'MISSING' }

  $draftExists = Test-Path $out
  if ($draftExists) {
    $draftText = Get-Content $out -Raw -Encoding utf8
    $bytes = (Get-Item $out).Length
  }

  # 1) "data missing" is a failure that needs a human, not a draft that counts as a week
  $needsData = $draftExists -and ($draftText -match '(?m)^\s*NEEDS-DATA\b')

  # 2) duplicate content: the filename changes every second, the body does not
  $norm = ($draftText -replace '(?m)^\s*(stamp|date|generated|run_id):.*$', '') -replace '\s+', ' '
  if ($draftExists) {
    $hash = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($norm.Trim()))
    $contentSha = ([BitConverter]::ToString($hash) -replace '-', '').ToLower().Substring(0, 16)
  }
  $prevShaFile = Join-Path $S 'last-content-sha.txt'
  if (Test-Path $prevShaFile) { $prevSha = (Get-Content $prevShaFile -Raw).Trim() }
  $duplicate = [bool]($draftExists -and $contentSha -and ($contentSha -eq $prevSha))

  # 3) minimum shape: three "## post N" blocks
  $postCount = ([regex]::Matches($draftText, '(?m)^## post \d')).Count
  $tooSmall = $draftExists -and (($bytes -lt 200) -or ($postCount -lt 3))

  # neither a "data missing" note nor a half-written draft belongs in the repo: the wrapper
  # commits only a complete draft, everything else is a diagnosed non-success
  $skipCommit = $needsData -or $tooSmall
  if (-not $DryRun -and $draftExists -and -not $skipCommit) {
    Push-Location $Repo
    try {
      $gitOut += (& git add -- $rel 2>&1 | Out-String); $gitAddExit = $LASTEXITCODE
      if ($gitAddExit -eq 0) {
        $gitOut += (& git commit -m "chore(weekly): draft $stamp" 2>&1 | Out-String); $gitCommitExit = $LASTEXITCODE
      }
      $gitSha = (& git rev-parse HEAD 2>$null | Out-String).Trim()
    } finally { Pop-Location }
  }
  if ($DryRun -or $skipCommit) { $gitAddExit = 0; $gitCommitExit = 0 }
  $commitNew = [bool]($gitSha -and ($gitSha -ne $headBefore))

  $exitCode = 0
  if     ($agentExit -ne 0)            { $exitCode = 2 }
  elseif (-not $draftExists)           { $exitCode = 3 }
  elseif ($needsData)                  { $exitCode = 9 }
  elseif ($tooSmall)                   { $exitCode = 7 }
  elseif ($gitAddExit -ne 0)           { $exitCode = 4 }
  elseif ($gitCommitExit -ne 0)        { $exitCode = 5 }
  elseif (-not $DryRun -and -not $commitNew) { $exitCode = 6 }

  $watchdogLastRun = 'MISSING'
  try { $watchdogLastRun = (Get-ScheduledTaskInfo -TaskName 'cafe-watchdog' -ErrorAction Stop).LastRunTime.ToString('s') } catch { }

  $finished = Get-Date
  $durationS = [int]($finished - $start).TotalSeconds

  $header = @"
run_id: $runId
started: $($start.ToString('s'))  finished: $($finished.ToString('s'))  duration_s: $durationS
trigger: $Trigger  dry_run: $($DryRun.IsPresent)  task_name: $TaskName
pwsh: $($PSVersionTable.PSVersion)  claude: $claudeVersion  claude_path: $claudeExe
task_last_run: $taskLastRun  task_last_result: $taskLastResult  missed_weeks: $missedWeeks
agent_exit: $agentExit  git_add_exit: $gitAddExit  git_commit_exit: $gitCommitExit
commit_new: $commitNew  git_sha: $gitSha  head_before: $headBefore
draft_file: $out  draft_exists: $draftExists  file_bytes: $bytes  exit_code: $exitCode
post_count: $postCount  needs_data: $needsData  duplicate: $duplicate  content_sha: $contentSha  prev_sha: $prevSha
repo: $Repo  guide: $Guide  watchdog_last_run: $watchdogLastRun
"@
  Set-Content -Path $log -Value ($header + "`n--- git ---`n" + $gitOut + "`n--- agent ---`n" + $agentOut)

  if (-not $DryRun) {
    [pscustomobject]@{
      run_id = $runId; date = (Get-Date).ToString('yyyy-MM-dd', $invariant); started = $start.ToString('s')
      finished = $finished.ToString('s'); duration_s = $durationS; trigger = $Trigger
      agent_exit = $agentExit; git_add_exit = $gitAddExit; git_commit_exit = $gitCommitExit
      commit_new = $commitNew; git_sha = $gitSha; missed_weeks = $missedWeeks
      exit_code = $exitCode; draft_exists = $draftExists; draft_file = $rel
      post_count = $postCount; needs_data = $needsData; duplicate = $duplicate
      content_sha = $contentSha; task_last_run = $taskLastRun; task_last_result = $taskLastResult
    } | ConvertTo-Json -Compress | Add-Content -Path (Join-Path $S 'runs.jsonl')
    Set-Content (Join-Path $S 'last-run.txt') -Value (Get-Date).ToString('o')
    if ($exitCode -eq 0 -and $Trigger -eq 'scheduled') {
      Set-Content (Join-Path $S 'last-success.txt') -Value (Get-Date).ToString('o')
    }
    if ($exitCode -eq 0) { Set-Content $prevShaFile -Value $contentSha }
  }

  if ($exitCode -eq 0) {
    "PASS exit=0 draft=$rel bytes=$bytes posts=$postCount sha=$contentSha duplicate=$duplicate commit_new=$commitNew dry_run=$($DryRun.IsPresent)"
    exit 0
  }
  "FAIL exit=$exitCode agent=$agentExit draft=$draftExists needs_data=$needsData bytes=$bytes posts=$postCount duplicate=$duplicate git_add=$gitAddExit git_commit=$gitCommitExit commit_new=$commitNew log=$log"
  exit $exitCode
}
catch {
  Exit-With "FAIL exit=2 unexpected: $($_.Exception.Message)" 2
}
