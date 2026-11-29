#Requires -Version 7.0
[CmdletBinding()]
param(
  [string]$Repo = 'C:\dev\second-brain',
  [string]$Guide = (Split-Path -Parent $PSScriptRoot),
  [Parameter(Mandatory)][string]$Path,
  # test fixtures are deliberately broken; scanning them would always fail
  [string[]]$Exclude = @('tests', '.arena')
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'

try {
  $root = if ([IO.Path]::IsPathRooted($Path)) { $Path } else { Join-Path $Repo $Path }
  # Resolve once so -Guide . still gives an absolute root the tests exclusion can match.
  if (Test-Path -LiteralPath $root) { $root = (Resolve-Path -LiteralPath $root).Path }
  if (-not (Test-Path -LiteralPath $root)) {
    'PRECONDITION path not found: ' + $root
    'FAIL PRECONDITION path=' + $Path
    exit 3
  }

  $strict = [Text.UTF8Encoding]::new($false, $true)
  $files = @(Get-ChildItem -LiteralPath $root -Recurse -File -Filter '*.md' -Force |
             Where-Object { $_.FullName -notmatch '[\\/]\.git[\\/]' } |
             Where-Object {
               $rel = $_.FullName.Substring($root.Length).TrimStart('\', '/')
               $skip = $false
               foreach ($x in $Exclude) { if ($rel -like "$x\*" -or $rel -like "$x/*" -or $rel -eq $x) { $skip = $true } }
               -not $skip
             })
  $bad = 0

  foreach ($f in $files) {
    $bytes = [IO.File]::ReadAllBytes($f.FullName)
    $rel = if ($f.FullName.StartsWith($root, [StringComparison]::OrdinalIgnoreCase)) {
      $f.FullName.Substring($root.Length).TrimStart('\', '/')
    } else { $f.Name }
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
      "FAIL encoding $rel : UTF-8 BOM (EF BB BF)"; $bad++; continue
    }
    if ($bytes.Length -ge 2 -and $bytes[0] -eq 0xFF -and $bytes[1] -eq 0xFE) {
      "FAIL encoding $rel : UTF-16 LE BOM (FF FE)"; $bad++; continue
    }
    try { [void]$strict.GetString($bytes) }
    catch { "FAIL encoding $rel : not valid UTF-8 bytes"; $bad++ }
  }

  "encoding files=$($files.Count) bad=$bad path=$Path"
  if ($bad -gt 0) { "FAIL check-encoding $bad offending file(s)"; exit 1 }
  'PASS check-encoding files=' + $files.Count
  exit 0
}
catch {
  "FAIL check-encoding unexpected: $($_.Exception.Message)"
  exit 1
}
