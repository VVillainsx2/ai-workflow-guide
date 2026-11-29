#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$File,
  [Parameter(Mandatory)][string[]]$Need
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
  $path = if ([IO.Path]::IsPathRooted($File)) { $File } else { Join-Path $Repo $File }
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Stop-Precondition "notes file not found: $path" }

  $t = Get-Content -LiteralPath $path -Raw -Encoding utf8
  # allow "-Need A,B,C" to arrive as one string from a wrapper
  $letters = @($Need | ForEach-Object { $_ -split '[,;\s]+' } | Where-Object { $_ } | ForEach-Object { $_.Trim() } | Where-Object { $_ })

  $bad = 0
  $ok = @()
  foreach ($d in $letters) {
    # section runs from the drill heading to the next heading; design 3.1
    $m = [regex]::Match($t, "(?ms)^#{1,6}[^\r\n]*drill\s*$([regex]::Escape($d))[^\r\n]*\r?\n(?<body>.*?)(?=^#{1,6}\s|\z)")
    if (-not $m.Success) { "FAIL drill $d : no heading like '## drill $d — ...'"; $bad++; continue }
    $b = $m.Groups['body'].Value
    $hasDate = ($b -match '(?m)^date:\s*\d{4}-\d{2}-\d{2}') -or ($m.Value -match '\d{4}-\d{2}-\d{2}')
    $hasCmd  = $b -match '(?m)^cmd:\s*\S'
    $hasObs  = $b -match '(?m)^observed:\s*\S'
    $hasFind = ($b -match '(?m)^finding:\s*\S') -and ($b -match '(?m)^version:\s*\S')
    if (-not ($hasDate -and $hasCmd -and ($hasObs -or $hasFind))) {
      $miss = @()
      if (-not $hasDate) { $miss += 'date:' }
      if (-not $hasCmd)  { $miss += 'cmd:' }
      if (-not ($hasObs -or $hasFind)) { $miss += '(observed: | finding:+version:)' }
      "FAIL drill $d : missing $($miss -join ' + ')"
      $bad++
      continue
    }
    $ok += $d
    "PASS drill $d"
  }

  if ($bad -gt 0) { "FAIL check-notes drills=$($letters.Count) ok=$($ok.Count) fail=$bad"; exit 1 }
  "PASS check-notes drills=$($ok -join ',') count=$($ok.Count) file=$File"
  exit 0
}
catch {
  "FAIL check-notes unexpected: $($_.Exception.Message)"
  exit 1
}
