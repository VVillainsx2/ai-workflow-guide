#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$Name
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

function Stop-Precondition([string]$msg) {
  'PRECONDITION ' + $msg
  'FAIL PRECONDITION ' + $msg
  exit 3
}

function Get-NormalizedPath([string]$p) {
  return ((Resolve-Path -LiteralPath $p).Path.TrimEnd('\', '/')).ToLowerInvariant()
}

try {
  if (-not (Test-Path -LiteralPath $Repo)) { Stop-Precondition "repo not found: $Repo" }
  $canon = Join-Path $Repo "skills\$Name"
  $link  = Join-Path $Repo ".claude\skills\$Name"
  # the canonical skill is the reference; no reference means nothing to judge
  if (-not (Test-Path -LiteralPath (Join-Path $canon 'SKILL.md') -PathType Leaf)) { Stop-Precondition "canonical skills\$Name\SKILL.md missing in $Repo" }
  if (-not (Test-Path -LiteralPath (Join-Path $link 'SKILL.md') -PathType Leaf)) { "FAIL .claude\skills\$Name\SKILL.md missing -- create the junction or the copy"; exit 1 }

  $shaCanon = (Get-FileHash -LiteralPath (Join-Path $canon 'SKILL.md') -Algorithm SHA256).Hash
  $shaLink  = (Get-FileHash -LiteralPath (Join-Path $link  'SKILL.md') -Algorithm SHA256).Hash
  $short    = $shaCanon.Substring(0, 12)

  $item = Get-Item -LiteralPath $link -Force
  $targets = @($item.Target | Where-Object { $_ })
  if ($targets.Count -gt 0) {
    $canonNorm = Get-NormalizedPath $canon
    $resolved = @($targets | ForEach-Object {
        $raw = [string]$_
        $abs = if ([IO.Path]::IsPathRooted($raw)) { $raw } else { Join-Path (Split-Path -Parent $link) $raw }
        if (Test-Path -LiteralPath $abs) { Get-NormalizedPath $abs } else { $abs.ToLowerInvariant() }
      })
    if ($resolved -notcontains $canonNorm) {
      "FAIL junction resolves to $($resolved -join ',') (expected $canonNorm)"
      exit 1
    }
    # a junction that points at the right place still has to hold the same bytes
    if ($shaCanon -ne $shaLink) { 'FAIL junction content differs -- remove and re-create the link'; exit 1 }
    "PASS path=junction target=$canonNorm sha=$short"
    exit 0
  }

  # copy mode is allowed, but only if it is proven identical and the sync was logged
  if ($shaCanon -ne $shaLink) {
    "FAIL copy drifted: canonical=$short link=$($shaLink.Substring(0, 12)) -- re-copy and log the sync"
    exit 1
  }
  $log = Join-Path $Repo 'notes\tooling-log.md'
  $logged = (Test-Path -LiteralPath $log -PathType Leaf) -and ((Get-Content -LiteralPath $log -Raw -Encoding utf8) -match [regex]::Escape($short))
  if (-not $logged) {
    "FAIL copy identical but no sync record: add 'sync: $Name sha=$short <date>' to notes\tooling-log.md"
    exit 1
  }
  "PASS path=copy sha=$short sync=logged"
  exit 0
}
catch {
  "FAIL check-skill-link unexpected: $($_.Exception.Message)"
  exit 1
}
