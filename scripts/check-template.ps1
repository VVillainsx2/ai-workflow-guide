#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$File,
  [Parameter(Mandatory)][string]$Template
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

function Get-Headings([string[]]$lines) {
  return @($lines | ForEach-Object {
      $h = [regex]::Match($_, '^(#{1,6})\s+(?<t>.+?)\s*$')
      if ($h.Success) { $h.Groups['t'].Value } else { $null }
    } | Where-Object { $_ })
}

# The template's heading text is explanatory; what must match is the section identity:
# a leading number when there is one, otherwise the wording itself.
function Get-HeadingKey([string]$h) {
  $n = [regex]::Match($h, '^(\d+)\s*[.)]')
  if ($n.Success) { return 'num:' + $n.Groups[1].Value }
  return (($h -replace '\s+', ' ').Trim().ToLowerInvariant())
}

try {
  $tplName = if ($Template.EndsWith('.md')) { $Template } else { $Template + '.md' }
$tplPath = Join-Path (Join-Path $Guide 'templates') $tplName
  # the template is the reference; absent it there is nothing to compare against
  if (-not (Test-Path -LiteralPath $tplPath -PathType Leaf)) { Stop-Precondition "template not found: $tplPath" }

  $full = if ([IO.Path]::IsPathRooted($File)) { $File } else { Join-Path $Repo $File }
  if (-not (Test-Path -LiteralPath $full -PathType Leaf)) { Stop-Precondition "file not found: $full" }

  # placeholder headings (e.g. '# M<N> · <ชื่อ module>') are shapes, not required text
  $want = @(Get-Headings @(Get-Content -LiteralPath $tplPath -Encoding utf8) |
            Where-Object { $_ -notmatch '[<{]' })
  if ($want.Count -eq 0) { Stop-Precondition "template has no headings: $tplPath" }
  $have = @(Get-Headings @(Get-Content -LiteralPath $full -Encoding utf8))

  $at = 0
  foreach ($w in $want) {
    $found = $false
    while ($at -lt $have.Count) {
      $candidate = $have[$at]
      $at++
      if ([string]::Equals((Get-HeadingKey $candidate), (Get-HeadingKey $w), [StringComparison]::OrdinalIgnoreCase)) {
        $found = $true
        break
      }
    }
    if (-not $found) {
      "FAIL check-template missing heading '$w' (from templates\$Template.md), or it is out of order"
      exit 1
    }
  }

  "PASS check-template headings=$($want.Count) template=$Template file=$(Split-Path -Leaf $full)"
  exit 0
}
catch {
  "FAIL check-template unexpected: $($_.Exception.Message)"
  exit 1
}
