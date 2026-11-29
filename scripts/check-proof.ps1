#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$Tool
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
  $log = Join-Path $Repo 'notes\tooling-log.md'
  if (-not (Test-Path -LiteralPath $log -PathType Leaf)) { 'FAIL check-proof missing notes\tooling-log.md'; exit 1 }

  $t = Get-Content -LiteralPath $log -Raw -Encoding utf8
  $lines = @($t -split "`r?`n")

  # one block per tool: a heading, or an explicit tool:/name: line, scopes the labels
  $blocks = @()
  $title = ''
  $body = New-Object System.Collections.Generic.List[string]
  foreach ($line in $lines) {
    $h = [regex]::Match($line, '^#{1,6}\s+(?<t>.+?)\s*$')
    if ($h.Success) {
      $blocks += [pscustomobject]@{ Title = $title; Body = ($body -join "`n") }
      $title = $h.Groups['t'].Value
      $body = New-Object System.Collections.Generic.List[string]
      continue
    }
    $body.Add($line)
  }
  $blocks += [pscustomobject]@{ Title = $title; Body = ($body -join "`n") }

  $toolRe = [regex]::Escape($Tool)
  $block = $blocks | Where-Object { $_.Title -match "(?i)\b$toolRe\b" } | Select-Object -First 1
  if (-not $block) {
    $block = $blocks | Where-Object { $_.Body -match "(?mi)^\s*(tool|name|skill):\s*$toolRe\s*$" } | Select-Object -First 1
  }
  # a one-block log that names the tool is unambiguous
  if (-not $block -and $blocks.Count -eq 1 -and $t -match "(?i)\b$toolRe\b") { $block = $blocks[0] }
  if (-not $block) { "FAIL check-proof no entry for '$Tool' in notes\tooling-log.md"; exit 1 }

  $need = @('version', 'where', 'sha256', 'ran', 'negative')
  $missing = @()
  foreach ($label in $need) {
    if ($block.Body -notmatch "(?mi)^\s*$label\s*(\(\s*[^)]*\))?\s*:\s*\S") { $missing += $label + ':' }
  }

  if ($missing.Count -gt 0) {
    "FAIL check-proof tool=$Tool missing $($missing -join ' ') -- all 5 lines must be present"
    exit 1
  }
  "PASS check-proof tool=$Tool labels=5 where=$(([regex]::Match($block.Body, '(?mi)^\s*where\s*:\s*(?<v>\S.*)$')).Groups['v'].Value.Trim())"
  exit 0
}
catch {
  "FAIL check-proof unexpected: $($_.Exception.Message)"
  exit 1
}
