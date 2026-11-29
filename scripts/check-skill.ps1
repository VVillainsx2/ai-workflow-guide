#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$Path,
  [string[]]$Phrases
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

# Thai has no word breaks, so a phrase is whatever the user would type between commas
function Get-Phrases([string]$text) {
  $tail = $text
  $mk = [regex]::Match($text, '(?i)ใช้เมื่อ|use when|เมื่อผู้ใช้พูดว่า')
  if ($mk.Success) { $tail = $text.Substring($mk.Index + $mk.Length) }
  return @($tail -split '[,，;|/]' | ForEach-Object { $_.Trim().TrimEnd('.', ' ') } | Where-Object { $_.Length -ge 2 })
}

try {
  if (-not (Test-Path -LiteralPath $Repo)) { Stop-Precondition "repo not found: $Repo" }
  $full = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $Repo $Path }
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { Stop-Precondition "SKILL.md not found: $full" }

  $lines = @(Get-Content -LiteralPath $full -Encoding utf8)
  $text = $lines -join "`n"

  if ($lines.Count -gt 60) { "FAIL check-skill $($lines.Count) lines > 60 -- move detail into brand-voice.md"; exit 1 }

  if ($text -notmatch '(?m)^name:\s*\S') { 'FAIL check-skill missing name:'; exit 1 }
  if ($text -notmatch '(?m)^description:\s*\S') { 'FAIL check-skill missing description:'; exit 1 }
  $desc = ([regex]::Match($text, '(?m)^description:\s*(?<d>.+?)\s*$')).Groups['d'].Value

  $wanted = @($Phrases | ForEach-Object { $_ -split '[,;|]' } | Where-Object { $_ } | ForEach-Object { $_.Trim() } | Where-Object { $_ })
  if ($wanted.Count -gt 0) {
    $hits = @($wanted | Where-Object { $desc.IndexOf($_, [StringComparison]::OrdinalIgnoreCase) -ge 0 })
    $mode = 'phrases'
  }
  else {
    $hits = @(Get-Phrases $desc)
    $mode = 'derived'
  }

  $must = ([regex]::Matches($text, 'MUST')).Count
  $never = ([regex]::Matches($text, 'NEVER')).Count
  $huk = ([regex]::Matches($text, 'ห้าม')).Count
  $rules = $must + $never + $huk

  "lines=$($lines.Count) triggers=$($hits.Count) ($mode) MUST=$must NEVER=$never ห้าม=$huk"
  if ($hits.Count -lt 4) {
    "FAIL check-skill description has $($hits.Count) user-typed trigger phrases, need 4 (pass -Phrases a,b,c,d to be explicit)"
    exit 1
  }
  if ($rules -lt 3) { "FAIL check-skill has $rules MUST/NEVER/ห้าม lines, need 3"; exit 1 }

  "PASS check-skill lines=$($lines.Count) triggers=$($hits.Count) rules=$rules"
  exit 0
}
catch {
  "FAIL check-skill unexpected: $($_.Exception.Message)"
  exit 1
}
