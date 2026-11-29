#Requires -Version 7.0
<#
check-remote.ps1 - "reversible" is not the same as "not on one machine".

Every safety promise in the course collapses if the laptop is stolen or the disk dies and
nobody notices until that day. This script answers three questions, in order:
  1. is there an upstream branch at all?
  2. can we talk to it?              (git fetch)
  3. is local == upstream?           (0 ahead, 0 behind)

No upstream is not a mystery: print the exact copy-pasteable command instead of telling the
user to "set up a remote".

Exit: 0 = PASS, 1 = FAIL, 3 = PRECONDITION (not a git repo / git missing).
#>
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Remote = 'origin',
  [string]$Branch = 'main'
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

function Exit-With([string]$message, [int]$code) { $message | Write-Output; exit $code }

if (-not (Test-Path $Repo)) { Exit-With "PRECONDITION repo not found: $Repo" 3 }
if (-not (Get-Command git -CommandType Application -ErrorAction SilentlyContinue)) {
  Exit-With 'PRECONDITION git not found on PATH' 3
}

try {
  Push-Location $Repo
  try {
    & git rev-parse --is-inside-work-tree 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Exit-With "PRECONDITION $Repo is not a git repository" 3 }

    $upstream = (& git rev-parse --abbrev-ref '@{u}' 2>$null | Out-String).Trim()
    if ($LASTEXITCODE -ne 0 -or -not $upstream) {
      "FAIL exit=1 no upstream branch for $(git rev-parse --abbrev-ref HEAD)"
      "run this, then re-check: git -C $Repo push -u $Remote $Branch"
      exit 1
    }

    & git fetch --quiet $Remote 2>$null | Out-Null
    if ($LASTEXITCODE -ne 0) { Exit-With "FAIL exit=1 git fetch $Remote failed - check credentials/network, then: git -C $Repo fetch $Remote" 1 }

    $ahead = [int]((& git rev-list --count '@{u}..HEAD' | Out-String).Trim())
    $behind = [int]((& git rev-list --count 'HEAD..@{u}' | Out-String).Trim())
    $head = (& git rev-parse --short HEAD | Out-String).Trim()

    if ($ahead -gt 0) {
      "FAIL exit=1 $ahead commit(s) not pushed to $upstream - run: git -C $Repo push"
      exit 1
    }
    if ($behind -gt 0) {
      "FAIL exit=1 $behind commit(s) on $upstream not local - run: git -C $Repo pull --ff-only"
      exit 1
    }
    "PASS upstream=$upstream head=$head ahead=0 behind=0"
    exit 0
  } finally { Pop-Location }
}
catch {
  "FAIL exit=3 check-remote could not run: $($_.Exception.Message)"
  exit 3
}
