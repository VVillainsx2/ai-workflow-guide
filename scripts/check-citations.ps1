#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$Answer,
  [Parameter(Mandatory)][int]$Min,
  [switch]$RequireNumber
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

try {
  $answerPath = if ([IO.Path]::IsPathRooted($Answer)) { $Answer } else { Join-Path $Repo $Answer }
  if (-not (Test-Path -LiteralPath $answerPath)) {
    'PRECONDITION answer file not found: ' + $answerPath
    'FAIL PRECONDITION answer=' + $Answer
    exit 3
  }
  if (-not (Test-Path -LiteralPath $Repo)) {
    'PRECONDITION repo not found: ' + $Repo
    'FAIL PRECONDITION repo=' + $Repo
    exit 3
  }

  $text = Get-Content -LiteralPath $answerPath -Raw -Encoding utf8
  $rx = [regex]'(?<![A-Za-z0-9_./\\-])((?:[A-Za-z]:)?[A-Za-z0-9_.\\/-]+\.(?:md|markdown|txt|csv|json|jsonl|ya?ml|ps1)):(\d+)'
  $cites = [regex]::Matches($text, $rx)
  $cache = @{}
  $bad = 0

  foreach ($m in $cites) {
    $raw = $m.Groups[1].Value + ':' + $m.Groups[2].Value
    $rel = $m.Groups[1].Value
    $n = [int]$m.Groups[2].Value
    $full = if ([IO.Path]::IsPathRooted($rel)) { $rel } else { Join-Path $Repo $rel }
    if (-not $cache.ContainsKey($full)) {
      $cache[$full] = if (Test-Path -LiteralPath $full -PathType Leaf) { @(Get-Content -LiteralPath $full -Encoding utf8) } else { $null }
    }
    $lines = $cache[$full]
    if ($null -eq $lines) { "FAIL cite $raw : file does not exist"; $bad++; continue }
    if ($n -lt 1 -or $n -gt $lines.Count) { "FAIL cite $raw : line $n outside 1..$($lines.Count)"; $bad++; continue }
    $lineText = [string]$lines[$n - 1]
    if (-not $lineText.Trim()) { "FAIL cite $raw : line $n is blank"; $bad++; continue }
    if ($RequireNumber -and $lineText -notmatch '\d') { "FAIL cite $raw : line $n has no number"; $bad++ }
  }

  "citations=$($cites.Count) min=$Min bad=$bad keepnumber=$($RequireNumber.IsPresent)"
  if ($bad -gt 0) { "FAIL check-citations $bad bad citation(s) in $Answer"; exit 1 }
  if ($cites.Count -lt $Min) { "FAIL check-citations $($cites.Count) citation(s) < min $Min"; exit 2 }
  "PASS check-citations $($cites.Count) citation(s) >= $Min in $Answer"
  exit 0
}
catch {
  "FAIL check-citations unexpected: $($_.Exception.Message)"
  exit 1
}
