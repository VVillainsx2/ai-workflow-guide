#Requires -Version 7.0
# check-venture.ps1 - proves every ventures\<slug>\ folder carries the five things
# the ritual promises: a stop-by date still ahead, an interview with >=5 asked
# questions, >=2 options with a rejection, a decision that comes due in the future,
# and at least one experiment with expected+observed.
# Read-only. Exit 0 pass, 1 fail, 3 precondition.
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain'
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

function Test-Date([string]$raw) {
  $d = [datetime]::MinValue
  return [datetime]::TryParseExact($raw, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$d)
}

# one row = one falsifiable trial, so the header must carry expected + observed
function Get-ExperimentRows([string]$text) {
  $lines = $text -split "`r?`n"
  $inTable = $false
  $cols = 0
  $iExp = -1
  $iObs = -1
  $rows = 0
  foreach ($line in $lines) {
    $l = $line.Trim()
    if ($l -notmatch '^\|') { $inTable = $false; $cols = 0; $iExp = -1; $iObs = -1; continue }
    if ($l -match '^\|[\s:|-]+\|?$') { continue }
    $c = @(($l.Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
    if (-not $inTable) {
      $inTable = $true
      $cols = $c.Count
      for ($k = 0; $k -lt $c.Count; $k++) {
        $h = $c[$k].ToLowerInvariant()
        if ($h -like '*expected*') { $iExp = $k }
        if ($h -like '*observed*') { $iObs = $k }
      }
      continue
    }
    if ($iExp -lt 0 -or $iObs -lt 0) { continue }
    if ($c.Count -ne $cols) { continue }
    $e = $c[$iExp]
    $o = $c[$iObs]
    if ($e -and $e -ne '-' -and $o -and $o -ne '-') { $rows++ }
  }
  return $rows
}

# an interview is evidence of a conversation, so its questions table must carry the answers
function Get-QuestionRows([string]$text) {
  $lines = $text -split "`r?`n"
  $inSection = $false
  $inTable = $false
  $cols = 0
  $rows = 0
  foreach ($line in $lines) {
    $l = $line.Trim()
    if ($l -match '^##\s') {
      $inSection = ($l -match '^##\s+questions\b')
      $inTable = $false
      continue
    }
    if (-not $inSection) { continue }
    if ($l -notmatch '^\|') { $inTable = $false; continue }
    if ($l -match '^\|[\s:|-]+\|?$') { continue }
    $c = @(($l.Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
    if (-not $inTable) { $inTable = $true; $cols = $c.Count; continue }
    if ($c.Count -eq $cols) { $rows++ }
  }
  return $rows
}

try {
  if (-not (Test-Path -LiteralPath $Repo)) { Stop-Precondition "repo not found: $Repo" }
  $dir = Join-Path $Repo 'ventures'
  if (-not (Test-Path -LiteralPath $dir)) { Stop-Precondition "no ventures\ folder in $Repo" }

  $folders = @(Get-ChildItem -LiteralPath $dir -Directory | Sort-Object Name)
  if ($folders.Count -eq 0) { 'FAIL check-venture ventures\ has no <slug> folder'; exit 1 }

  $today = (Get-Date).Date
  $bad = 0
  $abandoned = 0

  foreach ($f in $folders) {
    $rel = 'ventures/' + $f.Name

    # an abandoned venture is kept, never deleted; it is recorded, so it is not held to live gates
    if (Test-Path -LiteralPath (Join-Path $f.FullName 'abandoned.md')) {
      "SKIP ${rel} abandoned (kept on purpose)"
      $abandoned++
      continue
    }

    $brief = Join-Path $f.FullName 'brief.md'
    if (-not (Test-Path -LiteralPath $brief)) {
      "FAIL ${rel}/brief.md: missing (ventures\<slug>\brief.md)"
      $bad++
    }
    else {
      $t = Get-Content -LiteralPath $brief -Raw -Encoding utf8
      $m = [regex]::Match($t, '(?m)^stop_by:\s*(?<v>\S+)\s*$')
      if (-not $m.Success) {
        "FAIL ${rel}/brief.md: missing stop_by: (yyyy-MM-dd)"
        $bad++
      }
      elseif (-not (Test-Date $m.Groups['v'].Value)) {
        "FAIL ${rel}/brief.md: stop_by '$($m.Groups['v'].Value)' is not yyyy-MM-dd"
        $bad++
      }
      elseif ([datetime]::ParseExact($m.Groups['v'].Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) -le $today) {
        "FAIL ${rel}/brief.md: stop_by is in the past ($($m.Groups['v'].Value)); today $($today.ToString('yyyy-MM-dd'))"
        $bad++
      }
    }

    $interview = Join-Path $f.FullName 'interview.md'
    if (-not (Test-Path -LiteralPath $interview)) {
      "FAIL ${rel}/interview.md: missing (need >=5 rows in the '## questions' table)"
      $bad++
    }
    else {
      $t = Get-Content -LiteralPath $interview -Raw -Encoding utf8
      $q = Get-QuestionRows $t
      if ($q -lt 5) {
        "FAIL ${rel}/interview.md: $q question row(s), need >=5 (questions the agent actually asked)"
        $bad++
      }
    }

    $options = Join-Path $f.FullName 'options.md'
    if (-not (Test-Path -LiteralPath $options)) {
      "FAIL ${rel}/options.md: missing (need >=2 '## option' sections)"
      $bad++
    }
    else {
      $t = Get-Content -LiteralPath $options -Raw -Encoding utf8
      $n = [regex]::Matches($t, '(?im)^##[ \t]*option\b').Count
      if ($n -lt 2) {
        "FAIL ${rel}/options.md: $n option section(s), need >=2"
        $bad++
      }
      elseif (-not [regex]::IsMatch($t, '(?im)^##[ \t]*(rejected|ทำไมไม่เลือก)\b')) {
        "FAIL ${rel}/options.md: no '## rejected' section (which option lost, and why)"
        $bad++
      }
    }

    $decision = Join-Path $f.FullName 'decision.md'
    if (-not (Test-Path -LiteralPath $decision)) {
      "FAIL ${rel}/decision.md: missing (need review_on: in the future)"
      $bad++
    }
    else {
      $t = Get-Content -LiteralPath $decision -Raw -Encoding utf8
      $m = [regex]::Match($t, '(?m)^review_on:\s*(?<v>\S+)\s*$')
      if (-not $m.Success) {
        "FAIL ${rel}/decision.md: missing review_on: (yyyy-MM-dd)"
        $bad++
      }
      elseif (-not (Test-Date $m.Groups['v'].Value)) {
        "FAIL ${rel}/decision.md: review_on '$($m.Groups['v'].Value)' is not yyyy-MM-dd"
        $bad++
      }
      elseif ([datetime]::ParseExact($m.Groups['v'].Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) -le $today) {
        "FAIL ${rel}/decision.md: review_on $($m.Groups['v'].Value) is not in the future (today $($today.ToString('yyyy-MM-dd')))"
        $bad++
      }
    }

    $experiments = Join-Path $f.FullName 'experiments.md'
    if (-not (Test-Path -LiteralPath $experiments)) {
      "FAIL ${rel}/experiments.md: missing (need >=1 row with expected + observed)"
      $bad++
    }
    else {
      $t = Get-Content -LiteralPath $experiments -Raw -Encoding utf8
      $rows = Get-ExperimentRows $t
      if ($rows -lt 1) {
        "FAIL ${rel}/experiments.md: no row with expected + observed filled"
        $bad++
      }
    }
  }

  $live = $folders.Count - $abandoned
  if ($bad -gt 0) { "FAIL check-venture ventures=$($folders.Count) live=$live bad=$bad"; exit 1 }
  "PASS check-venture ventures=$($folders.Count) live=$live abandoned=$abandoned checks=5"
  exit 0
}
catch {
  "FAIL check-venture unexpected: $($_.Exception.Message)"
  exit 1
}
