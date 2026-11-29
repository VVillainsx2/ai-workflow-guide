#Requires -Version 7.0
<#
gate.ps1 - run every row of one stage's §4 Gate table and report honestly.

  & "$G\scripts\gate.ps1" -Stage 1 -Repo $B -Guide $G            # all rows
  & "$G\scripts\gate.ps1" -Stage 1 -Repo $B -Guide $G -DryRun    # list what would run
  & "$G\scripts\gate.ps1" -Stage 1 -Repo $B -Guide $G -Only 3    # one row

The stage file is found by front-matter `stage:` (1, 2, 2.5, 2.6 ... 9). Every
4-cell row of the gate table (เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)
is executed in a child pwsh where $G/$B/$S are defined, so the commands run
unchanged; the caller's working directory is never touched.

Verdict per row, in this order:
  PASS    expected cell carries a literal `PASS ...`  -> output contains it
  FAIL    expected cell starts with FAIL              -> output contains it + exit != 0
  MANUAL  expected cell is prose (a date shape, a git subject, a count) -> a human must
          read it; printed with the exact expected text, never counted as a failure
  SKIP    a file/dir the command needs is missing, or the command still has a <placeholder>
          -> printed with the missing path, never a silent pass

Stages whose §4 is not a gate table (M0 "## 4. 8 module") fall back to the single
producer command quoted in the stage body plus the first `PASS ...` literal in that
file - M0's real gate is `PASS check-machine profile=minimal`.

Exit: 0 = fail=0, 1 = at least one row failed, 3 = precondition/parse error.
Final line: PASS gate stage=<n> pass=<a> fail=0 | FAIL gate stage=<n> fail=<b>
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Stage,
    [string]$Repo = 'C:\dev\second-brain',
    [string]$Guide = (Split-Path -Parent $PSScriptRoot),
    [int]$Only = 0,
    [switch]$DryRun
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
[Console]::InputEncoding  = [Text.UTF8Encoding]::new($false)
$OutputEncoding           = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Continue'

function Stop-Precondition([string]$msg) {
    'PRECONDITION ' + $msg
    'FAIL PRECONDITION ' + $msg
    exit 3
}

function Limit([string]$Text, [int]$Width) {
    $t = ($Text -replace '\s+', ' ').Trim()
    if ($t.Length -le $Width) { return $t }
    return $t.Substring(0, $Width - 1) + '…'
}

# ---------------------------------------------------------------- scope: $G/$B/$S
try { $Guide = (Resolve-Path -LiteralPath $Guide).Path } catch { Stop-Precondition "guide not found: $Guide" }
if (Test-Path -LiteralPath $Repo) { try { $Repo = (Resolve-Path -LiteralPath $Repo).Path } catch { } }

$G = $Guide
$B = $Repo
$S = Join-Path $env:LOCALAPPDATA 'second-brain'

$stagesDir = Join-Path $G 'stages'
if (-not (Test-Path -LiteralPath $stagesDir -PathType Container)) { Stop-Precondition "stages\ not found in $G" }

$wanted = [decimal]0
if (-not [decimal]::TryParse($Stage, [Globalization.NumberStyles]::Number, [Globalization.CultureInfo]::InvariantCulture, [ref]$wanted)) {
    Stop-Precondition "stage $Stage is not a number"
}

# ---------------------------------------------------------------- find the stage file
$stageFile = $null
$stageText = ''
foreach ($file in @(Get-ChildItem -LiteralPath $stagesDir -Filter '*.md' -File | Sort-Object Name)) {
    $text = [IO.File]::ReadAllText($file.FullName, [Text.UTF8Encoding]::new($false))
    $front = [regex]::Match($text, '(?s)\A---\r?\n(?<fm>.*?)\r?\n---')
    if (-not $front.Success) { continue }
    $num = [regex]::Match($front.Groups['fm'].Value, '(?m)^stage:\s*(?<n>\d+(?:\.\d+)?)')
    if (-not $num.Success) { continue }
    $value = [decimal]::Parse($num.Groups['n'].Value, [Globalization.CultureInfo]::InvariantCulture)
    if ($value -eq $wanted) {
        $stageFile = $file
        $stageText = $text
        break
    }
}
if (-not $stageFile) { Stop-Precondition "stage $Stage not found" }

$lines = @($stageText -split "\r?\n")

# ---------------------------------------------------------------- §4 sections
function Get-Section([string[]]$All, [int]$Start) {
    $end = $All.Count
    for ($i = $Start + 1; $i -lt $All.Count; $i++) {
        if ($All[$i] -match '^## ') { $end = $i; break }
    }
    return $end
}

$sections = [System.Collections.Generic.List[object]]::new()
for ($i = 0; $i -lt $lines.Count; $i++) {
    if ($lines[$i] -match '^##\s+4\.') {
        $sections.Add([pscustomobject]@{ Start = $i; End = (Get-Section $lines $i); Heading = $lines[$i] })
    }
}

function Get-TableRows([string[]]$All, [int]$Start, [int]$End) {
    $rows = [System.Collections.Generic.List[object]]::new()
    $inTable = $false
    $headerSeen = $false
    for ($i = $Start; $i -lt $End; $i++) {
        $line = $All[$i]
        if ($line -notmatch '^\s*\|') { $inTable = $false; $headerSeen = $false; continue }
        if ($line -match '^\s*\|[\s:|-]+\|?\s*$') { continue }
        $raw = @(($line.Trim().Trim('|') -split '\|') | ForEach-Object { ($_.Trim() -replace '&#124;', '|') })
        if (-not $headerSeen) { $headerSeen = $true; continue }
        if ($raw.Count -ne 4) { continue }
        $rows.Add([pscustomobject]@{
                Condition   = $raw[0].Replace('`', '')
                Producer    = $raw[1].Replace('`', '')
                Command     = $raw[2].Replace('`', '')
                ExpectedRaw = $raw[3]
                Expected    = $raw[3].Replace('`', '')
            })
    }
    return $rows
}

$gateRows = [System.Collections.Generic.List[object]]::new()
$gateHeading = ''
foreach ($section in $sections) {
    $candidate = @(Get-TableRows $lines $section.Start $section.End)
    if ($candidate.Count -eq 0) { continue }
    if ($section.Heading -match '^##\s+4\.\s*Gate') {
        $gateHeading = $section.Heading
        foreach ($r in $candidate) { $gateRows.Add($r) }
        break
    }
    # heading without the word Gate (e.g. "## 4. 8 module"): only accept a table that holds commands
    $runnable = @($candidate | Where-Object { $_.Command -match '&\s+"|git\s|\$[GBS]\\|Test-Path|Get-[A-Z]|Select-String|pwsh' })
    if ($runnable.Count -gt 0) {
        $gateHeading = $section.Heading
        foreach ($r in $candidate) { $gateRows.Add($r) }
        break
    }
}

# ---------------------------------------------------------------- fallback: stage has no gate table
$fallbackNote = ''
if ($gateRows.Count -eq 0) {
    $artifact = [regex]::Match($stageText, '(?m)^artifact:\s*(?<a>.+)$')
    $producer = [regex]::Match($stageText, '(?m)^\s*(?:&\s*)?(?:pwsh(?:\.exe)?\s+(?:-NoProfile\s+)?(?:-File\s+)?)?["'']?(?<path>(?:\$G\\)?scripts\\[\w.-]+\.ps1)["'']?(?<args>[^\r\n]*)')
    $literal = [regex]::Match($stageText, '`(?<p>PASS [^`]*)`')
    if (-not $literal.Success) { $literal = [regex]::Match($stageText, '(?<![\w-])(?<p>PASS [A-Za-z0-9_.=/,+ -]+?)\s*(?=[\r\n]|$)') }
    if ($producer.Success -and $literal.Success) {
        $path = $producer.Groups['path'].Value -replace '^scripts\\', '$G\scripts\'
        $tail = ($producer.Groups['args'].Value -replace '`', '').Trim()
        $gateRows.Add([pscustomobject]@{
                Condition   = "stage $($Stage): ไม่มีตาราง §4 Gate — gate ของ stage นี้คือ producer ที่อ้างในเนื้อหา"
                Producer    = 'เนื้อหาของ stage นี้ (§2)'
                Command     = ('& "' + $path + '"' + $(if ($tail) { ' ' + $tail } else { '' }))
                ExpectedRaw = '`' + $literal.Groups['p'].Value.Trim() + '`'
                Expected    = $literal.Groups['p'].Value.Trim()
            })
        $fallbackNote = "stage $($Stage) has no gate table; used the producer command written in the stage body"
    }
    elseif ($artifact.Success) {
        $gateRows.Add([pscustomobject]@{
                Condition   = "stage $($Stage): ไม่มีตาราง §4 Gate — อ่าน artifact นี้ด้วยตา"
                Producer    = 'front matter artifact:'
                Command     = ''
                ExpectedRaw = $artifact.Groups['a'].Value.Trim()
                Expected    = $artifact.Groups['a'].Value.Trim()
            })
        $fallbackNote = "stage $($Stage) has no gate table and no producer command; artifact printed as MANUAL"
    }
    else {
        Stop-Precondition "no gate table in stage $($Stage) ($($stageFile.Name))"
    }
}

# ---------------------------------------------------------------- helpers
function Get-SubCommands([string]$Command) {
    # cells glue 2-3 commands together with Thai prose ("แล้วรันซ้ำด้วย", "(ทาง (ข) เปลี่ยนเป็น ...)")
    $parts = @(($Command -split '\s*<br\s*/?>\s*|\s+·\s+|\s+แล้ว\S*\s+') | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' })
    $out = [System.Collections.Generic.List[string]]::new()
    foreach ($part in $parts) {
        if ($part -match '^-[A-Za-z]+\s' -and $out.Count -gt 0) {
            # "แล้วรันซ้ำด้วย -File other.md" = same command, one argument replaced
            $flag = ([regex]::Match($part, '^-(?<f>[A-Za-z]+)')).Groups['f'].Value
            $value = $part.Substring($flag.Length + 1).Trim()
            $pattern = "(?i)(-$flag\s+)(""[^""]*""|'[^']*'|\S+)"
            if ($out[$out.Count - 1] -match $pattern) {
                $out[$out.Count - 1] = [regex]::Replace($out[$out.Count - 1], $pattern, ('${1}' + $value), 1)
            }
            continue
        }
        if ($part -notmatch '^(?:&|git\s|pwsh\b|foreach\b|Test-Path\b|\$[A-Za-z_]\w*\s*=|[A-Z][A-Za-z]+-[A-Z][A-Za-z]+\b)') { continue }
        # trailing Thai prose inside a command cell ("(ต้องเห็น PASS ... สองครั้ง)") is not part of the command
        $thai = [regex]::Match($part, '[\u0E00-\u0E7F]')
        if ($thai.Success) {
            $part = $part.Substring(0, $thai.Index).Trim().TrimEnd('(', ' ', '·')
            if ($part -eq '') { continue }
        }
        $out.Add($part)
    }
    if ($out.Count -eq 0) { return @() }
    return @($out)
}

function Get-ExpectedLiterals([string]$ExpectedRaw, [string]$Expected) {
    $literals = @([regex]::Matches($ExpectedRaw, '`(?<p>PASS [^`]*)`') | ForEach-Object { $_.Groups['p'].Value.Trim() })
    if ($literals.Count -eq 0) {
        $literals = @([regex]::Matches($Expected, '(?<![\w-])(PASS [A-Za-z0-9_.=/,+ -]+?)(?=\s*(?:หรือ|และ|ต้อง|ถ้า|\(|$))') | ForEach-Object { $_.Groups[1].Value.Trim() })
    }
    return @($literals | Where-Object { $_ })
}

function Get-NeededPaths([string]$Command) {
    $found = [System.Collections.Generic.List[string]]::new()
    foreach ($m in [regex]::Matches($Command, '\$(?<r>[GBS])(?<rest>(?:\\[^"''\s;|)]*)?)')) {
        $rest = $m.Groups['rest'].Value
        if ($rest -match '\$') { continue }
        $root = switch ($m.Groups['r'].Value) { 'G' { $G } 'B' { $B } 'S' { $S } }
        $rest = $rest.TrimStart('\')
        $found.Add($(if ($rest) { Join-Path $root $rest } else { $root }))
    }
    foreach ($m in [regex]::Matches($Command, '-(?:File|Answer|Path|Template)\s+(?<v>"[^"]+"|[^\s]+)')) {
        $v = $m.Groups['v'].Value.Trim('"')
        if ($v -match '[<\$]') { continue }
        if ($v -match '\\|\.\w+$') { $found.Add((Join-Path $B $v)) }
    }
    return @($found | Select-Object -Unique)
}

function Invoke-GateCommand([string]$Command) {
    $quote = { param($s) "'" + ($s -replace "'", "''") + "'" }
    $template = @'
$ErrorActionPreference = 'Continue'
$G = <<G>>
$B = <<B>>
$S = <<S>>
$global:LASTEXITCODE = $null
$gateOk = $true
try {
    $gateText = & {
<<CMD>>
    } *>&1 | Out-String
} catch {
    $gateOk = $false
    $gateText = ($_ | Out-String)
}
$gateText | Write-Output
$gateCode = $LASTEXITCODE
if ($null -eq $gateCode) { if ($gateOk) { exit 0 } else { exit 1 } }
exit [int]$gateCode
'@
    $body = $template.Replace('<<G>>', (& $quote $G)).Replace('<<B>>', (& $quote $B)).Replace('<<S>>', (& $quote $S)).Replace('<<CMD>>', $Command)
    $encoded = [Convert]::ToBase64String([Text.Encoding]::Unicode.GetBytes($body))
    $out = & pwsh -NoProfile -NonInteractive -EncodedCommand $encoded 2>&1 | Out-String
    return [pscustomobject]@{ Output = $out; Code = $LASTEXITCODE }
}

function Get-LastLine([string]$Output) {
    $all = @($Output -split "\r?\n" | Where-Object { $_.Trim() -ne '' })
    if ($all.Count -eq 0) { return '' }
    $verdict = @($all | Where-Object { $_ -match '^\s*(PASS|FAIL|PRECONDITION|SKIP) ' })
    if ($verdict.Count -gt 0) { return $verdict[-1].Trim() }
    return $all[-1].Trim()
}

# ---------------------------------------------------------------- build result rows
$rows = [System.Collections.Generic.List[object]]::new()

# -Only must decide before anything runs: some gate commands have side effects (watchdog, smoke)
$plan = [System.Collections.Generic.List[object]]::new()
if (-not (Test-Path -LiteralPath $B)) { $plan.Add([pscustomobject]@{ Kind = 'repo'; Row = $null }) }
foreach ($row in $gateRows) { $plan.Add([pscustomobject]@{ Kind = 'gate'; Row = $row }) }
if ($Only -gt 0 -and $Only -gt $plan.Count) {
    Stop-Precondition "row $Only not found (1..$($plan.Count)) in stage $Stage"
}

for ($index = 1; $index -le $plan.Count; $index++) {
    if ($Only -gt 0 -and $index -ne $Only) { continue }
    $item = $plan[$index - 1]
    if ($item.Kind -eq 'repo') {
        $rows.Add([pscustomobject]@{
                Index     = $index
                Condition = "precondition: repo `$B` มีอยู่จริง"
                Producer  = 'bootstrap.ps1 / gh repo clone (M1 ข้อ 5)'
                Command   = 'Test-Path $B'
                Expected  = 'True'
                Result    = 'SKIP'
                Actual    = "SKIP missing $B"
            })
        continue
    }

    $row = $item.Row
    $sub = Get-SubCommands $row.Command
    $joined = ($sub -join "`n")
    $entry = [pscustomobject]@{
        Index     = $index
        Condition = $row.Condition
        Producer  = $row.Producer
        Command   = $joined
        Expected  = $row.Expected
        Result    = ''
        Actual    = ''
    }

    if ($joined -eq '') {
        $entry.Result = 'MANUAL'
        $entry.Actual = $row.Expected
        $rows.Add($entry)
        continue
    }

    $placeholders = @([regex]::Matches($joined, '<(?<p>[A-Za-z][A-Za-z0-9_-]*)>') | ForEach-Object { $_.Groups['p'].Value })
    $missing = @(Get-NeededPaths $joined | Where-Object { -not (Test-Path -LiteralPath $_) })

    if ($placeholders.Count -gt 0) {
        $entry.Result = 'SKIP'
        $entry.Actual = ('SKIP placeholder must be replaced: ' + (($placeholders | Select-Object -Unique) -join ','))
    }
    elseif ($missing.Count -gt 0) {
        $entry.Result = 'SKIP'
        $entry.Actual = 'SKIP missing ' + ($missing -join ' ')
    }
    else {
        $literals = @(Get-ExpectedLiterals $row.ExpectedRaw $row.Expected)
        $trimmed = $row.Expected.Trim()
        if ($literals.Count -gt 0) {
            if ($DryRun) {
                $entry.Result = 'DRY'
                $entry.Actual = ('expect ' + ($literals -join ' | '))
            }
            else {
                $run = Invoke-GateCommand $joined
                $flat = ($run.Output -replace '\s+', ' ')
                $hit = @($literals | Where-Object { $flat.Contains(($_ -replace '\s+', ' ')) })
                # `PASS skip exit=3` names its own exit code; every other PASS literal expects exit 0
                $wantExit = [regex]::Match($row.Expected, 'exit=(?<n>\d+)')
                $exitOk = if ($wantExit.Success) { $run.Code -eq [int]$wantExit.Groups['n'].Value } else { $run.Code -eq 0 }
                $entry.Actual = ('exit=' + $run.Code + ' ' + (Get-LastLine $run.Output))
                if ($hit.Count -gt 0) {
                    # show the line that satisfied the gate, not just the last verdict line
                    $wanted = @($hit | ForEach-Object { $_ -replace '\s+', ' ' })
                    $line = @($run.Output -split "\r?\n" | Where-Object { $n = $_ -replace '\s+', ' '; @($wanted | Where-Object { $n.Contains($_) }).Count -gt 0 } | Select-Object -Last 1)
                    if ($line.Count -gt 0) { $entry.Actual = ('exit=' + $run.Code + ' ' + $line[-1].Trim()) }
                }
                if ($hit.Count -gt 0 -and $exitOk) {
                    $entry.Result = 'PASS'
                }
                else {
                    $pre = @($run.Output -split "\r?\n" | Where-Object { $_ -match '^PRECONDITION ' } | Select-Object -Last 1)
                    if ($pre.Count -gt 0) {
                        $entry.Result = 'SKIP'
                        $entry.Actual = 'SKIP ' + $pre[-1].Trim()
                    }
                    else {
                        $entry.Result = 'FAIL'
                        $entry.Actual = ('exit=' + $run.Code + ' ' + (Get-LastLine $run.Output))
                    }
                }
            }
        }
        elseif ($trimmed -match '^FAIL') {
            if ($DryRun) {
                $entry.Result = 'DRY'
                $entry.Actual = ('expect ' + $trimmed)
            }
            else {
                $run = Invoke-GateCommand $joined
                $flat = ($run.Output -replace '\s+', ' ')
                $entry.Result = $(if ($flat.Contains(($trimmed -replace '\s+', ' ')) -and $run.Code -ne 0) { 'PASS' } else { 'FAIL' })
                $entry.Actual = ('exit=' + $run.Code + ' ' + (Get-LastLine $run.Output))
            }
        }
        else {
            $entry.Result = 'MANUAL'
            $entry.Actual = $trimmed
        }
    }
    $rows.Add($entry)
}

# ---------------------------------------------------------------- report
Write-Output ''
Write-Output ('gate stage={0} file={1} repo={2} rows={3}{4}' -f $Stage, $stageFile.Name, $B, $plan.Count, $(if ($DryRun) { ' dry-run' } else { '' }))
if ($fallbackNote) { Write-Output ('note: ' + $fallbackNote) }
Write-Output ''
Write-Output ('{0,2} | {1} | {2} | {3}' -f '#', 'เงื่อนไข', 'ผล', 'บรรทัดที่ได้จริง')
Write-Output ('---|------------------------------|------|--------------------------------------------------')

$pass = 0; $fail = 0; $manual = 0; $skip = 0
foreach ($entry in $rows) {
    switch ($entry.Result) {
        'PASS' { $pass++ }
        'FAIL' { $fail++ }
        'MANUAL' { $manual++ }
        'SKIP' { $skip++ }
    }
    Write-Output ('{0,2} | {1,-28} | {2,-6} | {3}' -f $entry.Index, (Limit $entry.Condition 28), $entry.Result, (Limit $entry.Actual 100))
}

if ($DryRun) {
    Write-Output ''
    Write-Output ('gate stage={0} rows={1} dry-run' -f $Stage, $rows.Count)
    Write-Output ('PASS gate stage={0} dry-run rows={1}' -f $Stage, $rows.Count)
    exit 0
}

Write-Output ''
Write-Output ('gate stage={0} pass={1} fail={2} manual={3} skip={4}' -f $Stage, $pass, $fail, $manual, $skip)
if ($manual -gt 0) {
    Write-Output ('MANUAL: {0} row(s) need the learner''s eyes (expected text printed, not counted as fail)' -f $manual)
}
if ($skip -gt 0) {
    Write-Output ('SKIP: {0} row(s) could not run (missing path/placeholder/precondition) - not a pass' -f $skip)
}

if ($fail -gt 0) {
    Write-Output ('FAIL gate stage={0} fail={1}' -f $Stage, $fail)
    exit 1
}
Write-Output ('PASS gate stage={0} pass={1} fail=0' -f $Stage, $pass)
exit 0
