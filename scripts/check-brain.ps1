#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\cafe-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [ValidateSet('costs', 'personal', 'all')][string]$Rules = 'all'
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

try {
  if (-not (Test-Path -LiteralPath $Repo)) { 'PRECONDITION repo not found: ' + $Repo; 'FAIL PRECONDITION repo=' + $Repo; exit 3 }

  $costRows = 0; $costBad = 0
  $pFiles = 0; $pBad = 0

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

  # personal: a file of prose is not a brain — facts are numbered lines
  if ($Rules -in 'personal', 'all') {
    $pDir = Join-Path $Repo 'personal'
    $files = @()
    if (Test-Path -LiteralPath $pDir) {
      $files = @(Get-ChildItem -LiteralPath $pDir -Recurse -File -Filter '*.md' -Force | Sort-Object FullName)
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

  $totalBad = $costBad + $pBad
  "costs rows=$costRows bad=$costBad | personal files=$pFiles bad=$pBad (rules=$Rules)"
  if ($totalBad -gt 0) { "FAIL check-brain $totalBad problem(s)"; exit 1 }
  'PASS check-brain costs rows=' + $costRows + ' personal files=' + $pFiles
  exit 0
}
catch {
  "FAIL check-brain unexpected: $($_.Exception.Message)"
  exit 1
}
