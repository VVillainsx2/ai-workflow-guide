#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot)
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

try {
  if (-not (Test-Path -LiteralPath $Repo)) { Stop-Precondition "repo not found: $Repo" }
  $dir = Join-Path $Repo 'decisions'
  if (-not (Test-Path -LiteralPath $dir)) { Stop-Precondition "no decisions\ folder in $Repo" }

  $files = @(Get-ChildItem -LiteralPath $dir -File -Filter '*.md' | Sort-Object Name)
  if ($files.Count -eq 0) { 'FAIL check-decisions decisions\ has no .md records'; exit 1 }

  $today = (Get-Date).Date
  $bad = 0
  foreach ($f in $files) {
    $t = Get-Content -LiteralPath $f.FullName -Raw -Encoding utf8
    $m = [regex]::Match($t, '(?m)^review_on:\s*(?<v>\S+)\s*$')
    if (-not $m.Success) {
      "FAIL decisions/$($f.Name): missing review_on: (yyyy-MM-dd)"
      $bad++
      continue
    }
    $raw = $m.Groups['v'].Value
    $d = [datetime]::MinValue
    $ok = [datetime]::TryParseExact($raw, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, [Globalization.DateTimeStyles]::None, [ref]$d)
    if (-not $ok) {
      "FAIL decisions/$($f.Name): review_on '$raw' is not yyyy-MM-dd"
      $bad++
      continue
    }
    if ($d.Date -le $today) {
      "FAIL decisions/$($f.Name): review_on $raw is not in the future (today $($today.ToString('yyyy-MM-dd')))"
      $bad++
    }
  }

  if ($bad -gt 0) { "FAIL check-decisions files=$($files.Count) bad=$bad"; exit 1 }
  "PASS check-decisions files=$($files.Count) all review_on in the future"
  exit 0
}
catch {
  "FAIL check-decisions unexpected: $($_.Exception.Message)"
  exit 1
}
