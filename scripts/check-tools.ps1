#Requires -Version 7.0
<#
check-tools.ps1 - monthly drift check (design.md section 6.1): is the tool we depend on still the
tool we documented?

Three comparisons:
  1. installed  : `claude --version` (first version token)
  2. published  : `npm view @anthropic-ai/claude-code version`  (null when npm is offline)
  3. contract   : `claude --help` now vs $Repo\notes\cli-contract.md, via Compare-Object,
                  capped at 40 lines of output

Drift is not automatically a failure: new flags are information. What fails the check is
losing something the contract says exists (a flag the guide relies on), or being unable to
read the installed tool at all. A version behind the published one is reported as
`update-available` but does not fail - upgrading is a decision, not a gate.

Every run appends one block to $Repo\notes\tooling-log.md (gitignored, machine-bound).

Exit: 0 = contract intact, 1 = contract lost flags / claude unreadable / npm check failed,
      3 = PRECONDITION (repo has no notes\cli-contract.md yet - that is M1 step 7's output).
#>
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Package = '@anthropic-ai/claude-code'
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

function Exit-With([string]$message, [int]$code) { $message | Write-Output; exit $code }

if (-not (Test-Path $Repo)) { Exit-With "PRECONDITION repo not found: $Repo" 3 }
$contract = Join-Path $Repo 'notes\cli-contract.md'
$logFile = Join-Path $Repo 'notes\tooling-log.md'
$hasContract = Test-Path $contract

try {
  $claude = @(Get-Command claude -CommandType Application -ErrorAction SilentlyContinue) | Select-Object -First 1
  if (-not $claude) { Exit-With 'PRECONDITION claude not found on PATH - nothing to compare' 3 }

  $installedRaw = (& $claude.Source --version 2>&1 | Out-String)
  $installed = if ($installedRaw -match '(\d+\.\d+\.\d+[^\s]*)') { $Matches[1] } else { 'UNKNOWN' }

  $published = 'unavailable'
  $npmOk = $false
  try {
    $npmRaw = (& npm view $Package version 2>&1 | Out-String).Trim()
    if ($LASTEXITCODE -eq 0 -and $npmRaw -match '^\d') { $published = $npmRaw; $npmOk = $true }
  } catch { }
  $behind = ($npmOk -and $installed -ne 'UNKNOWN' -and $installed -ne $published)

  $helpNow = (& $claude.Source --help 2>&1 | Out-String)

  $missingFlags = @()
  $diffLines = @()
  if ($hasContract) {
    $contractText = Get-Content $contract -Raw -Encoding utf8
    $flagsInContract = [regex]::Matches($contractText, '--[a-z][a-z0-9-]+') |
      ForEach-Object { $_.Value } | Sort-Object -Unique
    $missingFlags = @($flagsInContract | Where-Object { $helpNow -notmatch [regex]::Escape($_) })

    $before = ($contractText -split "`r?`n")
    $after = ($helpNow -split "`r?`n")
    $diff = @(Compare-Object $before $after)
    $diffLines = @($diff | Select-Object -First 40 | ForEach-Object {
        '{0} {1}' -f $(if ($_.SideIndicator -eq '<=') { 'contract-only' } else { 'help-only   ' }), $_.InputObject.TrimEnd()
      })
  }

  New-Item -ItemType Directory -Force (Split-Path $logFile) | Out-Null
  $block = @(
    '',
    ('## tools check {0}' -f (Get-Date).ToString('s')),
    ('package: {0}' -f $Package),
    ('installed: {0}' -f $installed),
    ('published: {0}' -f $published),
    ('version_state: {0}' -f $(if (-not $npmOk) { 'npm-unreachable' } elseif ($behind) { 'update-available' } else { 'current-or-newer' })),
    ('cli_contract: {0}' -f $(if ($hasContract) { "compared, changed-lines=$($diffLines.Count), lost-flags=$($missingFlags.Count)" } else { 'not-recorded' })),
    ('where: {0}' -f $claude.Source)
  )
  if ($missingFlags.Count -gt 0) { $block += ('lost_flags: {0}' -f ($missingFlags -join ' ')) }
  if ($diffLines.Count -gt 0) { $block += 'diff:'; $block += ($diffLines | ForEach-Object { "  $_" }) }
  Add-Content -Path $logFile -Value $block

  "installed=$installed published=$published behind=$behind npm_ok=$npmOk contract=$hasContract lost_flags=$($missingFlags.Count) diff_lines=$($diffLines.Count)"
  if ($diffLines.Count -gt 0) {
    '--- cli-contract vs current --help (first 40) ---'
    $diffLines
  }

  if (-not $hasContract) {
    "PRECONDITION $contract missing - record it in M1 step 7 (claude --help > notes\cli-contract.md), then re-run"
    "FAIL exit=3 no cli-contract baseline (tooling-log appended with installed/published)"
    exit 3
  }
  if (-not $npmOk) { "FAIL exit=1 npm view $Package version failed - registry unreachable or npm missing; installed=$installed"; exit 1 }
  if (-not $helpNow.Trim()) { 'FAIL exit=1 claude --help produced no output'; exit 1 }
  if ($missingFlags.Count -gt 0) {
    "FAIL exit=1 $($missingFlags.Count) flag(s) recorded in the contract no longer exist: $($missingFlags -join ', ')"
    exit 1
  }
  "PASS installed=$installed published=$published drift_lines=$($diffLines.Count)"
  exit 0
}
catch {
  "FAIL exit=1 check-tools crashed: $($_.Exception.Message)"
  exit 1
}
