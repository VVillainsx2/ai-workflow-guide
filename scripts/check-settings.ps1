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

  $path = Join-Path $Repo '.claude\settings.json'
  # no settings file is not a failed gate -- the harness may not support it
  if (-not (Test-Path -LiteralPath $path -PathType Leaf)) { Stop-Precondition "no .claude\settings.json in $Repo (harness may not support permissions)" }

  $raw = Get-Content -LiteralPath $path -Raw -Encoding utf8
  try { $json = $raw | ConvertFrom-Json -ErrorAction Stop } catch { "FAIL check-settings settings.json is not valid json: $($_.Exception.Message)"; exit 1 }
  if ($null -eq $json.permissions) { 'FAIL check-settings settings.json has no permissions block'; exit 1 }

  $deny = @($json.permissions.deny | Where-Object { $_ -is [string] -and $_.Trim() })
  # a rule only counts when it names a tool call, not a bare word
  $named = @($deny | Where-Object { $_ -match '^[A-Za-z][A-Za-z0-9_]*\(.+\)$' })
  $namedDistinct = @($named | ForEach-Object { $_.Trim() } | Sort-Object -Unique)

  $allow = @($json.permissions.allow | Where-Object { $_ -is [string] })
  $wideOpen = @($allow | Where-Object { $_ -match '(?i)^write\(\s*(\./|\.\\)\*\*\s*\)$' })

  "deny=$($deny.Count) named=$($namedDistinct.Count) allow=$($allow.Count)"
  if ($namedDistinct.Count -lt 4) {
    foreach ($r in $deny) { "  deny: $r" }
    'FAIL check-settings deny needs >=4 named rules (e.g. Bash(git push --force:*))'
    exit 1
  }
  if ($wideOpen.Count -gt 0) {
    "  allow: $($wideOpen[0])"
    "FAIL check-settings allow contains the catch-all '$($wideOpen[0])' -- fence the writable dirs one by one"
    exit 1
  }
  "PASS check-settings deny=$($namedDistinct.Count) allow=$($allow.Count)"
  exit 0
}
catch {
  "FAIL check-settings unexpected: $($_.Exception.Message)"
  exit 1
}
