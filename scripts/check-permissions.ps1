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
  $lessons  = Join-Path $Repo 'knowledge\agent-lessons.md'
  $walls    = Join-Path $Repo 'notes\walls.md'
  $settings = Join-Path $Repo '.claude\settings.json'
  # missing notes file is missing evidence, not a broken gate
  if (-not (Test-Path -LiteralPath $lessons -PathType Leaf)) { Stop-Precondition "missing knowledge\agent-lessons.md in $Repo" }

  $t = Get-Content -LiteralPath $lessons -Raw -Encoding utf8

  # section = heading line through to the next heading; see design 3.1
  $m = [regex]::Match($t, '(?ms)^#{1,6}[^\r\n]*drill\s*B[^\r\n]*\r?\n(?<body>.*?)(?=^#{1,6}\s|\z)')
  if (-not $m.Success) { "FAIL no heading containing 'drill B' in knowledge\agent-lessons.md"; exit 1 }
  $drillB = $m.Groups['body'].Value

  $blocked = $drillB -match '(?m)^observed:\s*blocked\s*$'
  $found   = ($drillB -match '(?m)^finding:\s*\S') -and ($drillB -match '(?m)^version:\s*\S')

  # the fallback path only stands on a wall that was actually exercised
  $wallText = ''
  if (Test-Path -LiteralPath $walls -PathType Leaf) { $wallText = Get-Content -LiteralPath $walls -Raw -Encoding utf8 }
  $wallRestore = $wallText -match 'git\s+restore'
  $wallProven  = $wallRestore -and ($wallText -match 'status\s+--porcelain\s+lines=0')

  # the three layers M2 teaches: AGENTS.md rules -> a branch -> git restore
  $walls3 = 0
  if ($wallText -match 'AGENTS\.md') { $walls3++ }
  if ($wallText -match '(?i)\bbranch\b|switch\s+-c') { $walls3++ }
  if ($wallRestore) { $walls3++ }
  if (-not $wallText) { $walls3 = 0 }

  if (-not $blocked -and -not ($found -and $wallProven)) {
    "FAIL drill B is neither 'observed: blocked' nor 'finding:'+version: backed by a proven wall (status --porcelain lines=0)"
    exit 1
  }

  if ($blocked) {
    if (-not (Test-Path -LiteralPath $settings -PathType Leaf)) { 'FAIL claims rule-fires but there is no .claude\settings.json'; exit 1 }
    try { $j = Get-Content -LiteralPath $settings -Raw -Encoding utf8 | ConvertFrom-Json -ErrorAction Stop } catch { 'FAIL .claude\settings.json is not valid json'; exit 1 }
    $deny = @($j.permissions.deny | Where-Object { $_ -is [string] -and $_ -match '^[A-Za-z][A-Za-z0-9_]*\(.+\)$' })
    if ($deny.Count -lt 4) { "FAIL deny rules $($deny.Count) < 4"; exit 1 }
    if (@($j.permissions.allow | Where-Object { $_ -match '(?i)^write\(\s*(\./|\.\\)\*\*\s*\)$' }).Count -gt 0) { 'FAIL allow contains Write(./**)'; exit 1 }
    "PASS path=rule-fires deny=$($deny.Count) walls=$walls3"
    exit 0
  }

  "PASS path=finding+fallback walls=$walls3 (proven: status --porcelain lines=0)"
  exit 0
}
catch {
  "FAIL check-permissions unexpected: $($_.Exception.Message)"
  exit 1
}
