#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$File,
  [ValidateSet('fields', 'confidence')][string]$Rules = 'fields'
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

# fixed competitor schema (prompts/04-competitor-report.md must use these keys)
$fields = [ordered]@{
  'name'           = @('name', 'ชื่อร้าน', 'ชื่อ')
  'address'        = @('address', 'ที่อยู่')
  'hours'          = @('hours', 'เวลาเปิด', 'opening')
  'price_range'    = @('price_range', 'ช่วงราคา')
  'signature_item' = @('signature_item', 'signature', 'เมนูเด่น')
  'promo'          = @('promo', 'โปรโมชัน', 'โปร')
  'atmosphere'     = @('atmosphere', 'บรรยากาศ')
  'social'         = @('social', 'โซเชียล', 'ช่องทาง')
  'difference'     = @('difference', 'จุดที่เราต่าง', 'จุดต่าง')
  'provenance'     = @('provenance', 'ที่มา')
}

function Find-Section($sections, $aliases) {
  foreach ($s in $sections) {
    foreach ($a in $aliases) {
      if ($s.title.IndexOf($a, [StringComparison]::OrdinalIgnoreCase) -ge 0) { return $s }
    }
  }
  return $null
}

try {
  $p = if ([IO.Path]::IsPathRooted($File)) { $File } else { Join-Path $Repo $File }
  if (-not (Test-Path -LiteralPath $p -PathType Leaf)) {
    'FAIL check-report missing ' + $File
    exit 1
  }
  $text = Get-Content -LiteralPath $p -Raw -Encoding utf8
  $heads = [regex]::Matches($text, '(?m)^(#{1,6})[ \t]*(.+?)[ \t]*$')
  $sections = @()
  for ($i = 0; $i -lt $heads.Count; $i++) {
    $start = $heads[$i].Index + $heads[$i].Length
    $end = if ($i + 1 -lt $heads.Count) { $heads[$i + 1].Index } else { $text.Length }
    $sections += [pscustomobject]@{ title = $heads[$i].Groups[2].Value; body = $text.Substring($start, $end - $start) }
  }

  $bad = 0
  $label = Split-Path $p -Leaf

  if ($Rules -eq 'fields') {
    foreach ($key in $fields.Keys) {
      $sec = Find-Section $sections $fields[$key]
      if (-not $sec) { "FAIL report $label missing field '$key'"; $bad++; continue }
      $src = [regex]::Match($sec.body, '(?m)^\s*source:\s*(\S.*)$')
      $nf = [regex]::IsMatch($sec.body, '(?im)^\s*(?:[-*]\s*)?not_found\s*$')
      if ($src.Success -and $src.Groups[1].Value.Trim()) {
        $acc = [regex]::Match($sec.body, '(?m)^\s*accessed:\s*(\d{4}-\d{2}-\d{2})\s*$')
        if (-not $acc.Success) { "FAIL report $label field '$key' has source: but no accessed: yyyy-mm-dd"; $bad++; continue }
        [datetime]$dt = [datetime]::MinValue
        $parsed = [datetime]::TryParseExact($acc.Groups[1].Value, 'yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture, 'None', [ref]$dt)
        if (-not $parsed) { "FAIL report $label field '$key' accessed '$($acc.Groups[1].Value)' is not a real date"; $bad++; continue }
        if ($dt.Date -gt (Get-Date).Date) { "FAIL report $label field '$key' accessed is in the future"; $bad++ }
      }
      elseif ($nf) { }
      else { "FAIL report $label field '$key' has neither 'source:' nor 'not_found'"; $bad++ }
    }
  }
  else {
    $sec = Find-Section $sections @('confidence')
    if (-not $sec) { "FAIL report $label missing '## confidence' section"; $bad++ }
    else {
      $rows = @($sec.body -split "`r?`n" | Where-Object { $_ -match '(?i)\b(high|medium|low)\b' })
      "confidence rows=$($rows.Count)"
      if ($rows.Count -lt 3) { "FAIL report $label confidence has $($rows.Count) row(s), need 3"; $bad++ }
      foreach ($r in $rows) {
        $reason = ($r -replace '(?i)\b(high|medium|low)\b', '') -replace '[|\s\-:]', ''
        if ($reason.Length -lt 3) {
          "FAIL report $label confidence row has no reason: $($r.Trim())"; $bad++
        }
      }
    }
  }

  if ($bad -gt 0) { "FAIL check-report $bad problem(s) in $label (rules=$Rules)"; exit 1 }
  "PASS check-report $label rules=$Rules fields=10"
  exit 0
}
catch {
  "FAIL check-report unexpected: $($_.Exception.Message)"
  exit 1
}
