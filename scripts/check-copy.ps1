#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [string]$File,
  [switch]$Latest,
  [switch]$Draft
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

# caps: characters of hook+body+cta (hashtags excluded), then tag count
$caps = @{ ig = @{ chars = 2200; tags = 5 }; line = @{ chars = 900; tags = 3 }; sign = @{ chars = 120; tags = 0 } }
$need = @('tone', 'banned-words', 'prices', 'cta', 'length')
$order = @('hook', 'body', 'cta', 'hashtags', 'checklist')
$script:bad = 0

function Test-Block([string]$text, [string]$label) {
  $plat = if ($text -match '(?m)^platform:\s*(ig|line|sign)\s*$') { $matches[1] } else { '' }
  if (-not $plat) { "FAIL $label no 'platform: ig|line|sign' line"; $script:bad++; return }
  $srcLine = if ($text -match '(?m)^sources:\s*(.+)$') { $matches[1].Trim() } else { '' }
  if (-not $srcLine) { "FAIL $label no 'sources:' line"; $script:bad++; return }

  # sections must exist AND appear in the fixed order (rule 13: schema, not vibes)
  $at = @{}
  foreach ($name in $order) {
    $hm = [regex]::Match($text, "(?m)^##[ \t]*$([regex]::Escape($name))[ \t]*\r?$")
    if (-not $hm.Success) { "FAIL $label missing section '## $name'"; $script:bad++; continue }
    $at[$name] = $hm.Index
  }
  if ($at.Count -lt 5) { return }
  for ($i = 1; $i -lt $order.Count; $i++) {
    if ($at[$order[$i]] -lt $at[$order[$i - 1]]) {
      "FAIL $label sections out of order (need $($order -join ' / '))"; $script:bad++; break
    }
  }

  $sec = @{}
  foreach ($name in $order) {
    $pat = '(?ms)^##[ \t]*' + [regex]::Escape($name) + '[ \t]*\r?$(?<body>.*?)(?=^##[ \t]|\z)'
    $m = [regex]::Match($text, $pat)
    $sec[$name] = $m.Groups['body'].Value.Trim("`r", "`n")
  }

  $hookL = @($sec['hook'] -split "`r?`n" | Where-Object { $_.Trim() })
  $bodyL = @($sec['body'] -split "`r?`n" | Where-Object { $_.Trim() })
  $ctaL = @($sec['cta'] -split "`r?`n" | Where-Object { $_.Trim() })
  if ($hookL.Count -ne 1) { "FAIL $label hook must be exactly 1 line (got $($hookL.Count))"; $script:bad++ }
  if ($bodyL.Count -lt 2 -or $bodyL.Count -gt 3) { "FAIL $label body must be 2-3 lines (got $($bodyL.Count))"; $script:bad++ }
  if ($ctaL.Count -ne 1) { "FAIL $label cta must be exactly 1 line (got $($ctaL.Count))"; $script:bad++ }

  $tags = @($sec['hashtags'] -split '\s+' | Where-Object { $_ -match '^#' })
  $cap = $caps[$plat]
  if ($tags.Count -gt $cap.tags) { "FAIL $label $($tags.Count) hashtags > $($cap.tags) ($plat)"; $script:bad++ }

  $visible = (($hookL + $bodyL + $ctaL) -join "`n")
  if ($visible.Length -gt $cap.chars) { "FAIL $label $($visible.Length) chars > $($cap.chars) ($plat)"; $script:bad++ }

  # every number must come from a declared row whose name the copy actually says
  $rows = @()
  foreach ($src in ($srcLine -split ',')) {
    $rel = $src.Trim() -replace '\\', '/'
    if (-not $rel) { continue }
    if ($rel -notmatch '^business/') { "FAIL $label sources must be under business/ ($rel)"; $script:bad++; continue }
    if ($rel -match '(^|/)\.\.(/|$)') { "FAIL $label sources may not traverse upward ($rel)"; $script:bad++; continue }
    $p = Join-Path $Repo $rel
    if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { "FAIL $label sources file missing ($rel)"; $script:bad++; continue }
    $rowCount = 0
    foreach ($l in (Get-Content -LiteralPath $p -Encoding utf8)) {
      if ($l -notmatch '^\s*\|') { continue }
      $cells = @(($l.Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
      if ($cells.Count -lt 2 -or $cells[0] -match '^:?-+:?$') { continue }
      if ($cells[0] -match '^(item|menu|promo|supplier)$') { continue }
      $rows += [pscustomobject]@{ name = $cells[0]; text = ($cells -join ' ') }
      $rowCount++
    }
    if ($rowCount -eq 0) { "FAIL $label sources file has no table rows ($rel)"; $script:bad++ }
  }

  $scan = $visible -replace '\d{1,2}:\d{2}', 'T'
  $priceTokens = 0
  foreach ($t in [regex]::Matches($scan, '\d[\d,]*(?:\.\d+)?%?')) {
    $tok = $t.Value.TrimEnd(',')
    if (-not ($tok -replace '[%,]', '')) { continue }
    $priceTokens++
    $rx = if ($tok -match '%') { [regex]([regex]::Escape($tok)) } else { [regex]"(?<!\d)$([regex]::Escape($tok))(?!\d)" }
    $hit = @($rows | Where-Object { $rx.IsMatch($_.text) })
    if ($hit.Count -eq 0) { "FAIL $label number '$tok' is in no declared source row"; $script:bad++; continue }
    if (-not ($hit | Where-Object { $visible.Contains($_.name) })) {
      "FAIL $label number '$tok' belongs to '$($hit[0].name)' which the copy never names"; $script:bad++
    }
  }

  # checklist is parsed, not trusted; prices and length are re-derived above
  $names = @([regex]::Matches($sec['checklist'], '(?m)^\|\s*([a-z][a-z\-]*)\s*\|\s*(?:PASS|FAIL)\s*\|\s*$') |
             ForEach-Object { $_.Groups[1].Value })
  if (($names -join ',') -ne ($need -join ',')) {
    "FAIL $label checklist rows must be exactly: $($need -join ', ') (got: $($names -join ','))"; $script:bad++
  }
  if ($sec['checklist'] -match '\|\s*FAIL\s*\|') { "FAIL $label checklist declares FAIL"; $script:bad++ }

  if ($script:bad -eq 0) {
    "PASS block $label platform=$plat chars=$($visible.Length)/$($cap.chars) tags=$($tags.Count)/$($cap.tags) prices=$priceTokens"
  }
}

try {
  $p = $null
  if ($File) {
    $p = if ([IO.Path]::IsPathRooted($File)) { $File } else { Join-Path $Repo $File }
    $labelRoot = $File
  }
  elseif ($Latest) {
    $dir = Join-Path $Repo 'inbox'
    $d = Get-ChildItem -LiteralPath $dir -Filter 'weekly-*.md' -File -ErrorAction SilentlyContinue |
         Where-Object { $_.Name -notlike 'weekly-log-*' } |
         Sort-Object LastWriteTime, Name | Select-Object -Last 1
    if (-not $d) { 'FAIL no draft matching inbox\weekly-*.md'; exit 1 }
    Write-Host "picked $($d.Name)"
    $p = $d.FullName
    $labelRoot = $d.Name
  }
  else {
    'FAIL -File <path> or -Latest is required'
    exit 1
  }
  if (-not (Test-Path -LiteralPath $p -PathType Leaf)) { "FAIL missing $p"; exit 1 }

  $all = Get-Content -LiteralPath $p -Raw -Encoding utf8
  $blocks = @()
  if ($Draft) {
    if ($all -match '(?m)^\s*NEEDS-DATA\b') { "FAIL $labelRoot says NEEDS-DATA - not a content draft"; exit 1 }
    $blocks = @([regex]::Matches($all, '(?ms)^##[ \t]*post[ \t]*\d+[ \t]*\r?$(?<b>.*?)(?=^##[ \t]*post[ \t]*\d+[ \t]*\r?$|\z)') |
                ForEach-Object { $_.Groups['b'].Value })
    if ($blocks.Count -lt 3) { "FAIL $labelRoot has $($blocks.Count) '## post N' block(s), need 3"; exit 1 }
  }
  else { $blocks = @($all) }

  for ($i = 0; $i -lt $blocks.Count; $i++) { Test-Block -text $blocks[$i] -label "$labelRoot#$($i+1)" }
  if ($script:bad -gt 0) { "FAIL $($script:bad) problem(s) in $labelRoot"; exit 1 }
  "PASS check-copy $labelRoot blocks=$($blocks.Count)"
  exit 0
}
catch {
  "FAIL check-copy unexpected: $($_.Exception.Message)"
  exit 1
}
