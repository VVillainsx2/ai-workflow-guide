#Requires -Version 7.0
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$File,
  [Parameter(Mandatory)][int]$Cols,
  [Parameter(Mandatory)][int]$Min,
  [int]$Max = 0
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

try {
  if (-not (Test-Path -LiteralPath $File -PathType Leaf)) { Stop-Precondition "file not found: $File" }

  $lines = @(Get-Content -LiteralPath $File -Encoding utf8)
  $tables = 0
  $rows = 0
  $data = 0
  $bad = 0
  $inTable = $false
  $headerSeen = $false

  for ($i = 0; $i -lt $lines.Count; $i++) {
    $line = $lines[$i]
    if ($line -notmatch '^\s*\|') {
      $inTable = $false
      $headerSeen = $false
      continue
    }
    if (-not $inTable) { $tables++; $inTable = $true; $headerSeen = $false }

    # the |---|---| separator is structure, not a data row
    if ($line -match '^\s*\|[\s:|-]+\|?\s*$') { continue }

    $cells = @(($line.Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
    $rows++
    if (-not $headerSeen) { $headerSeen = $true; $rowKind = 'header' }
    else { $data++; $rowKind = 'row' }

    if ($cells.Count -ne $Cols) {
      "FAIL check-table line $($i + 1): $($cells.Count) cells, expected $Cols [$rowKind]"
      $bad++
      continue
    }
    for ($c = 0; $c -lt $cells.Count; $c++) {
      if (-not $cells[$c]) {
        "FAIL check-table line $($i + 1): column $($c + 1) is empty (write 'not_found', not a blank)"
        $bad++
        break
      }
    }
  }

  if ($tables -eq 0) { "FAIL check-table no markdown table in $File"; exit 1 }
  if ($data -lt $Min) { "FAIL check-table $data data rows < -Min $Min"; exit 1 }
  if ($Max -gt 0 -and $data -gt $Max) { "FAIL check-table $data data rows > -Max $Max"; exit 1 }
  if ($bad -gt 0) { "FAIL check-table $bad problem(s) across $tables table(s)"; exit 1 }

  "PASS check-table cols=$Cols rows=$data tables=$tables file=$File"
  exit 0
}
catch {
  "FAIL check-table unexpected: $($_.Exception.Message)"
  exit 1
}
