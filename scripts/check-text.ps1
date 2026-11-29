#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$Path,
  [Parameter(Mandatory)][string]$Against
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

# line endings are not evidence; text that differs is (mojibake survives valid UTF-8)
function Normalize-Text([string]$s) {
  if ($null -eq $s) { return '' }
  $n = $s -replace "`r`n", "`n" -replace "`r", "`n"
  return $n.TrimEnd("`n")
}

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

try {
  $full = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $Repo $Path }
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { Stop-Precondition "current file not found: $full" }
  if (-not (Test-Path -LiteralPath $Repo)) { Stop-Precondition "repo not found: $Repo" }
  if (-not (Get-Command git -ErrorAction SilentlyContinue)) { Stop-Precondition 'git not on PATH' }

  $repoFull = (Resolve-Path -LiteralPath $Repo).Path.TrimEnd('\', '/')
  $fileFull = (Resolve-Path -LiteralPath $full).Path
  if (-not $fileFull.StartsWith($repoFull + '\', [StringComparison]::OrdinalIgnoreCase) -and
      -not $fileFull.StartsWith($repoFull + '/', [StringComparison]::OrdinalIgnoreCase)) {
    Stop-Precondition "file is outside -Repo: $fileFull"
  }
  $rel = ($fileFull.Substring($repoFull.Length).TrimStart('\', '/')) -replace '\\', '/'

  & git -C $Repo rev-parse --git-dir *> $null
  if ($LASTEXITCODE -ne 0) { Stop-Precondition "not a git repo: $Repo" }
  & git -C $Repo rev-parse --verify --quiet ($Against + '^{commit}') *> $null
  if ($LASTEXITCODE -ne 0) { Stop-Precondition "git ref not found: $Against" }
  & git -C $Repo cat-file -e ($Against + ':' + $rel) *> $null
  if ($LASTEXITCODE -ne 0) { Stop-Precondition "no copy of $rel at $Against (file is new / not committed)" }

  $refLines = & git -C $Repo show ($Against + ':' + $rel)
  if ($LASTEXITCODE -ne 0) { Stop-Precondition "git show failed for $Against`:$rel" }
  $refText = Normalize-Text (($refLines | ForEach-Object { "$_" }) -join "`n")
  $curText = Normalize-Text (Get-Content -LiteralPath $full -Raw -Encoding utf8)

  if ($curText -ceq $refText) {
    "PASS check-text $rel unchanged vs $Against"
    exit 0
  }

  $a = $refText -split "`n"
  $b = $curText -split "`n"
  $at = 1
  $limit = [Math]::Min($a.Count, $b.Count)
  while ($at -le $limit -and $a[$at - 1] -ceq $b[$at - 1]) { $at++ }
  $was = if ($at -le $a.Count) { $a[$at - 1] } else { '<end of file>' }
  $now = if ($at -le $b.Count) { $b[$at - 1] } else { '<end of file>' }
  $clip = { param($s) if ($s.Length -gt 60) { $s.Substring(0, 60) + '...' } else { $s } }
  "FAIL check-text $rel differs at line $at (ref=$Against)"
  "  was: $(& $clip $was)"
  "  now: $(& $clip $now)"
  'FAIL check-text text changed, not just line endings'
  exit 1
}
catch {
  "FAIL check-text unexpected: $($_.Exception.Message)"
  exit 1
}
