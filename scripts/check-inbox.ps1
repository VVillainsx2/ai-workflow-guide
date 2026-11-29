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
  $dir = Join-Path $Repo 'inbox'
  if (-not (Test-Path -LiteralPath $dir)) { Stop-Precondition "no inbox\ folder in $Repo" }

  # top level only: filing a raw file into a subfolder is the passing outcome
  $files = @(Get-ChildItem -LiteralPath $dir -File -Force | Where-Object { $_.Name -notmatch '^\.' } | Sort-Object LastWriteTime)
  $weekly = @($files | Where-Object { $_.Name -like 'weekly-*.md' -and $_.Name -notlike 'weekly-log-*' } | Sort-Object LastWriteTime)
  $newestWeekly = if ($weekly.Count -gt 0) { $weekly[-1].FullName } else { '' }

  $now = Get-Date
  $bad = 0
  $checked = 0
  foreach ($f in $files) {
    if ($f.Name -like 'weekly-log-*') { continue }
    if ($f.Name -like 'NEEDS-HUMAN-*') { continue }
    # a weekly draft is read on its own round, not on the 7-day inbox clock
    if ($f.Name -like 'weekly-*.md' -and $f.FullName -eq $newestWeekly) { continue }

    $checked++
    $age = [int][Math]::Floor(($now - $f.LastWriteTime).TotalDays)
    if ($age -gt 7) {
      "FAIL inbox/$($f.Name): $age days old (limit 7) -- file it or delete it"
      $bad++
    }
  }

  if ($bad -gt 0) { "FAIL check-inbox files=$($files.Count) stale=$bad"; exit 1 }
  "PASS check-inbox files=$($files.Count) checked=$checked stale=0"
  exit 0
}
catch {
  "FAIL check-inbox unexpected: $($_.Exception.Message)"
  exit 1
}
