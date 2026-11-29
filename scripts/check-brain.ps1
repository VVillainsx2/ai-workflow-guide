#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [ValidateSet('costs', 'personal', 'recipes', 'private', 'all')][string]$Rules = 'all'
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

try {
  if (-not (Test-Path -LiteralPath $Repo)) { 'PRECONDITION repo not found: ' + $Repo; 'FAIL PRECONDITION repo=' + $Repo; exit 3 }

  $costRows = 0; $costBad = 0
  $pFiles = 0; $pBad = 0
  $prTracked = 0; $prBad = 0
  $recRows = 0; $recBad = 0

  # costs: unit + source non-empty and price numeric, or the agent invented a number
  if ($Rules -in 'costs', 'all') {
    $costsPath = Join-Path $Repo 'business\costs.md'
    if (-not (Test-Path -LiteralPath $costsPath)) {
      'FAIL check-brain missing business\costs.md'
      exit 1
    }
    $lines = @(Get-Content -LiteralPath $costsPath -Encoding utf8)
    $headerAt = -1; $col = @{}
    for ($i = 0; $i -lt $lines.Count; $i++) {
      if ($lines[$i] -match '^\s*\|.*\bcost_thb\b') {
        $cells = @(($lines[$i].Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim().ToLowerInvariant() })
        for ($c = 0; $c -lt $cells.Count; $c++) { if (-not $col.ContainsKey($cells[$c])) { $col[$cells[$c]] = $c } }
        $headerAt = $i
        break
      }
    }
    if ($headerAt -lt 0) { 'FAIL check-brain business\costs.md has no table header containing cost_thb'; exit 1 }
    foreach ($need in 'item', 'unit', 'cost_thb', 'source') {
      if (-not $col.ContainsKey($need)) { "FAIL check-brain costs.md header missing column '$need'"; exit 1 }
    }
    for ($i = $headerAt + 1; $i -lt $lines.Count; $i++) {
      $line = $lines[$i]
      if ($line -notmatch '^\s*\|') { continue }
      if ($line -match '^\s*\|[\s:|-]+\|?\s*$') { continue }
      $cells = @(($line.Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
      $costRows++
      $rowNo = $i + 1
      $unit = if ($col['unit'] -lt $cells.Count) { $cells[$col['unit']] } else { '' }
      $src = if ($col['source'] -lt $cells.Count) { $cells[$col['source']] } else { '' }
      $price = if ($col['cost_thb'] -lt $cells.Count) { $cells[$col['cost_thb']] } else { '' }
      if (-not $unit -or $unit -in '-', '?', 'n/a') { "FAIL check-brain costs.md:$rowNo unit is empty"; $costBad++ }
      if (-not $src -or $src -in '-', '?', 'n/a') { "FAIL check-brain costs.md:$rowNo source is empty"; $costBad++ }
      $bare = $price -replace '[,\s]', '' -replace '฿', '' -replace 'บาท', ''
      if ($bare -notmatch '^\d+(\.\d+)?$') { "FAIL check-brain costs.md:$rowNo price '$price' is not numeric"; $costBad++ }
    }
    if ($costRows -eq 0) { 'FAIL check-brain costs.md has no data rows'; $costBad++ }
  }

  # recipes: dose per cup + unit + source, or per-cup cost cannot be computed at all
  if ($Rules -in 'recipes', 'all') {
    $recipesPath = Join-Path $Repo 'business\recipes.md'
    if (-not (Test-Path -LiteralPath $recipesPath)) {
      'FAIL check-brain missing business\recipes.md'
      exit 1
    }
    $lines = @(Get-Content -LiteralPath $recipesPath -Encoding utf8)
    $headerAt = -1; $col = @{}
    for ($i = 0; $i -lt $lines.Count; $i++) {
      if ($lines[$i] -match '^\s*\|.*\bdose\b') {
        $cells = @(($lines[$i].Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim().ToLowerInvariant() })
        for ($c = 0; $c -lt $cells.Count; $c++) { if (-not $col.ContainsKey($cells[$c])) { $col[$cells[$c]] = $c } }
        $headerAt = $i
        break
      }
    }
    if ($headerAt -lt 0) { 'FAIL check-brain business\recipes.md has no table header containing dose'; exit 1 }
    foreach ($need in 'item', 'dose', 'unit', 'source') {
      if (-not $col.ContainsKey($need)) { "FAIL check-brain recipes.md header missing column '$need'"; exit 1 }
    }
    for ($i = $headerAt + 1; $i -lt $lines.Count; $i++) {
      $line = $lines[$i]
      if ($line -notmatch '^\s*\|') { continue }
      if ($line -match '^\s*\|[\s:|-]+\|?\s*$') { continue }
      $cells = @(($line.Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
      $recRows++
      $rowNo = $i + 1
      $name = if ($col['item'] -lt $cells.Count) { $cells[$col['item']] } else { '' }
      $unit = if ($col['unit'] -lt $cells.Count) { $cells[$col['unit']] } else { '' }
      $src = if ($col['source'] -lt $cells.Count) { $cells[$col['source']] } else { '' }
      $dose = if ($col['dose'] -lt $cells.Count) { $cells[$col['dose']] } else { '' }
      if (-not $name) { "FAIL check-brain recipes.md:$rowNo item is empty"; $recBad++ }
      $bare = $dose -replace '[,\s]', ''
      if ($bare -notmatch '^\d+(\.\d+)?$') { "FAIL check-brain recipes.md:$rowNo dose '$dose' is not numeric"; $recBad++ }
      if (-not $unit -or $unit -in '-', '?', 'n/a') { "FAIL check-brain recipes.md:$rowNo unit is empty"; $recBad++ }
      if (-not $src -or $src -in '-', '?', 'n/a') { "FAIL check-brain recipes.md:$rowNo source is empty"; $recBad++ }
    }
    if ($recRows -eq 0) { 'FAIL check-brain recipes.md has no data rows'; $recBad++ }
  }

  # personal: a file of prose is not a brain — facts are numbered lines
  if ($Rules -in 'personal', 'all') {
    $pDir = Join-Path $Repo 'personal'
    $files = @()
    if (Test-Path -LiteralPath $pDir) {
      # personal\private\ is fenced: never read it to grade the brain (owner-only content)
      # week-plan.md is a generated 4-column table (graded by check-table), not a file of numbered facts
      $files = @(Get-ChildItem -LiteralPath $pDir -Recurse -File -Filter '*.md' -Force |
          Where-Object { $_.FullName -notmatch '\\private\\' -and $_.Name -ne 'week-plan.md' } | Sort-Object FullName)
    }
    if ($files.Count -eq 0) { 'FAIL check-brain personal\ has no .md files'; $pBad++ }
    foreach ($f in $files) {
      $pFiles++
      $body = Get-Content -LiteralPath $f.FullName -Raw -Encoding utf8
      $facts = @($body -split "`r?`n" | Where-Object { $_ -match '^\s*(?:\d+[.)]|[-*]\s+\d+[.)])\s+\S' })
      if ($facts.Count -lt 5) {
        "FAIL check-brain personal/$($f.Name) has $($facts.Count) numbered facts, need 5"
        $pBad++
      }
    }
  }

  # private: the fence is only real if git never tracks personal\private\ (force-add is the usual leak)
  if ($Rules -in 'private', 'all') {
    $git = Get-Command git -ErrorAction SilentlyContinue
    $isRepo = $false
    if ($git) {
      & $git.Source -C $Repo rev-parse --git-dir 2>$null | Out-Null
      $isRepo = ($LASTEXITCODE -eq 0)
    }
    if (-not $isRepo) {
      if ($Rules -eq 'private') {
        'PRECONDITION not a git repo: ' + $Repo
        'FAIL PRECONDITION repo=' + $Repo
        exit 3
      }
      'private skipped: not a git repo'
    }
    else {
      $tracked = @(& $git.Source -C $Repo ls-files -- 'personal/private' 2>$null | Where-Object { $_.Trim() })
      $prTracked = $tracked.Count
      if ($prTracked -gt 0) {
        foreach ($t in $tracked) { "FAIL check-brain $t is tracked by git -- personal/private must stay local" }
        $prBad++
      }
    }
  }

  if ($Rules -eq 'private') {
    "private tracked=$prTracked bad=$prBad"
    if ($prBad -gt 0) { "FAIL check-brain $prBad problem(s)"; exit 1 }
    'PASS check-brain private tracked=0'
    exit 0
  }

  if ($Rules -eq 'recipes') {
    "recipes rows=$recRows bad=$recBad"
    if ($recBad -gt 0) { "FAIL check-brain $recBad problem(s)"; exit 1 }
    'PASS check-brain recipes rows=' + $recRows
    exit 0
  }

  $totalBad = $costBad + $pBad + $prBad + $recBad
  "costs rows=$costRows bad=$costBad | recipes rows=$recRows bad=$recBad | personal files=$pFiles bad=$pBad | private tracked=$prTracked bad=$prBad (rules=$Rules)"
  if ($totalBad -gt 0) { "FAIL check-brain $totalBad problem(s)"; exit 1 }
  'PASS check-brain costs rows=' + $costRows + ' recipes rows=' + $recRows + ' personal files=' + $pFiles
  exit 0
}
catch {
  "FAIL check-brain unexpected: $($_.Exception.Message)"
  exit 1
}
