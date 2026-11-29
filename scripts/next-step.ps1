#Requires -Version 7.0
<#
next-step.ps1 - prints exactly ONE step of the course (the contract in RUN.md).
Reads <Repo>\progress.md, finds the stage file whose front matter `stage:` matches,
parses section 2 of that file, and reports the single step the learner is on now.

Never invents a step: if section 2 cannot be parsed (numbering gap, missing section)
the script exits 1 with the file and line number.

Exit: 0 = printed a step, 1 = parse failure, 3 = precondition missing (no state file, unknown stage).
Final line: PASS next-step stage=<n> step=<k>/<t> | FAIL next-step <reason>
#>
[CmdletBinding()]
param(
    [string]$Repo = 'C:\dev\second-brain',
    [string]$Guide = (Split-Path -Parent $PSScriptRoot),
    [ValidateSet('done', 'blocked', 'reset')]
    [string]$Status,
    # optional jump; kept as a string so decimal stages (2.5, 2.6) work
    [string]$Stage,
    [string]$BlockedOn
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$inv = [Globalization.CultureInfo]::InvariantCulture
$utf8 = [Text.UTF8Encoding]::new($false)

function Stop-With {
    param([string]$Reason, [int]$Code)
    Write-Output ('FAIL next-step ' + $Reason)
    exit $Code
}

function ConvertTo-DecimalOrNull {
    param([string]$Text)
    if ([string]::IsNullOrWhiteSpace($Text)) { return $null }
    $value = [decimal]0
    $ok = [decimal]::TryParse($Text.Trim(), [Globalization.NumberStyles]::Number, $inv, [ref]$value)
    if ($ok) { return $value }
    return $null
}

# --- section slice: returns [start, stop) of the body after a "## <n>." heading -----
function Get-SectionBounds {
    param([string[]]$Lines, [string]$Number)
    $start = -1
    $stop = $Lines.Length
    for ($i = 0; $i -lt $Lines.Length; $i++) {
        if ($start -lt 0) {
            if ($Lines[$i] -match ('^##\s+' + [regex]::Escape($Number) + '\.')) { $start = $i + 1 }
            continue
        }
        if ($Lines[$i] -match '^##\s') { $stop = $i; break }
    }
    return @($start, $stop)
}

# --- section 2 -> ordered steps (numbers must start at 0 and never gap) ------------
function Get-StageSteps {
    param([string]$Text, [string]$File)
    $all = [regex]::Split($Text, "\r?\n")
    $bounds = Get-SectionBounds -Lines $all -Number '2'
    $start = $bounds[0]
    $stop = $bounds[1]
    if ($start -lt 0) { throw ('parse ' + $File + ': no "## 2." section') }

    $steps = [System.Collections.Generic.List[object]]::new()
    $prev = $null
    for ($i = $start; $i -lt $stop; $i++) {
        $line = $all[$i]
        # two step shapes in the course: "3. " (list) and "3.1 " (sub-step, no trailing dot)
        $m = [regex]::Match($line, '^(?<n>\d+(?:\.\d+)?)(?<dot>\.?)\s+(?<body>\S.*)$')
        if ($m.Success -and ($m.Groups['n'].Value.Contains('.') -or $m.Groups['dot'].Value -eq '.')) {
            $num = [double]::Parse($m.Groups['n'].Value, $inv)
            if ($null -eq $prev) {
                if ($num -ne 0) { throw ('parse ' + $File + ':' + ($i + 1) + ' first step is ' + $m.Groups['n'].Value + ' (expected 0)') }
            }
            else {
                $delta = $num - $prev
                if ($delta -le 0 -or $delta -gt 1.05) { throw ('parse ' + $File + ':' + ($i + 1) + ' step numbering ' + $prev + ' -> ' + $num) }
            }
            $steps.Add([pscustomobject]@{
                    Num  = $num
                    Line = $i + 1
                    Head = $m.Groups['body'].Value
                    Body = [System.Collections.Generic.List[string]]::new()
                })
            $prev = $num
            continue
        }
        if ($steps.Count -gt 0) { $steps[$steps.Count - 1].Body.Add($line) }
    }
    if ($steps.Count -eq 0) { throw ('parse ' + $File + ': no numbered steps under "## 2."') }
    return $steps
}

# --- section 4 gate table; M0's section 4 is a module list, so the header decides --
function Get-GateRows {
    param([string]$Text)
    $all = [regex]::Split($Text, "\r?\n")
    $bounds = Get-SectionBounds -Lines $all -Number '4'
    $start = $bounds[0]
    $stop = $bounds[1]
    $rows = [System.Collections.Generic.List[object]]::new()
    if ($start -lt 0) { return $rows }

    $headerSeen = $false
    $cmdIdx = -1
    $expectIdx = -1
    for ($i = $start; $i -lt $stop; $i++) {
        $line = $all[$i].Trim()
        if (-not $line.StartsWith('|')) { continue }
        $cells = @($line.Trim('|') -split '\|' | ForEach-Object { $_.Trim() })
        if ($cells.Count -lt 2) { continue }
        if (-not $headerSeen) {
            if (($cells -join ' ') -notmatch 'บรรทัดที่ต้องเห็น') { continue }
            $headerSeen = $true
            for ($c = 0; $c -lt $cells.Count; $c++) {
                if ($cells[$c] -match 'บรรทัดที่ต้องเห็น') { $expectIdx = $c }
                if ($cells[$c] -match 'คำสั่งที่ตรวจ') { $cmdIdx = $c }
            }
            continue
        }
        if (($line -replace '[|\-: ]', '').Length -eq 0) { continue }
        if ($expectIdx -lt 0 -or $expectIdx -ge $cells.Count) { continue }
        $rows.Add([pscustomobject]@{
                Cmd    = $(if ($cmdIdx -ge 0 -and $cmdIdx -lt $cells.Count) { $cells[$cmdIdx] } else { '' })
                Expect = $cells[$expectIdx]
            })
    }
    return $rows
}

# longest prefix of a gate literal that really occurs in this step's text
function Get-LiteralInText {
    param([string]$Text, [string]$Literal)
    if ([string]::IsNullOrWhiteSpace($Literal)) { return $null }
    if ($Text.Contains($Literal)) { return $Literal }
    for ($len = $Literal.Length - 1; $len -ge 12; $len--) {
        $sub = $Literal.Substring(0, $len)
        if (-not $Text.Contains($sub)) { continue }
        $space = $sub.LastIndexOf(' ')
        if ($space -ge 11) { return $sub.Substring(0, $space).Trim() }
        return $sub.Trim()
    }
    return $null
}

function Get-FirstSentence {
    param([string]$Text)
    $s = ($Text.Trim() -replace '\*\*', '').Trim()
    if ($s.Length -eq 0) { return '(ไม่มีข้อความในขั้นนี้ — เปิดไฟล์ stage)' }

    # cut only at a token boundary outside parentheses and backticks
    $depth = 0
    $inTick = $false
    $cut = -1
    for ($i = 0; $i -lt $s.Length; $i++) {
        $ch = $s[$i]
        if ($ch -eq '`') { $inTick = -not $inTick; continue }
        if ($inTick) { continue }
        if ($ch -eq '(') { $depth++; continue }
        if ($ch -eq ')') { if ($depth -gt 0) { $depth-- }; continue }
        if ($depth -ne 0) { continue }
        if (($ch -eq '.' -or $ch -eq '。') -and ($i + 1 -ge $s.Length -or [char]::IsWhiteSpace($s[$i + 1]))) { $cut = $i + 1; break }
        if ($ch -eq '—' -and $s.Length -gt 90 -and $i -gt 20 -and [char]::IsWhiteSpace($s[$i - 1])) { $cut = $i; break }
    }
    if ($cut -gt 0) { return ($s.Substring(0, $cut).Trim().TrimEnd('—').Trim()) }
    if ($s.Length -gt 160) { return $s.Substring(0, 160).Trim() + '…' }
    return $s
}

# section 0 holds the three-variable block; step 0 of every stage re-declares it
function Get-SetupCommands {
    param([string]$Text)
    $all = [regex]::Split($Text, "\r?\n")
    $bounds = Get-SectionBounds -Lines $all -Number '0'
    if ($bounds[0] -lt 0) { return @() }
    $inFence = $false
    $cmds = [System.Collections.Generic.List[string]]::new()
    for ($i = $bounds[0]; $i -lt $bounds[1]; $i++) {
        if ($all[$i] -match '^\s*```') {
            $inFence = -not $inFence
            if (-not $inFence -and $cmds.Count -gt 0) { break }
            continue
        }
        if (-not $inFence) { continue }
        $t = $all[$i].Trim()
        if ($t.Length -eq 0 -or $t.StartsWith('#')) { continue }
        $cmds.Add($t)
    }
    return $cmds
}

# ----------------------------------------------------------------- preconditions --
try { $Guide = (Resolve-Path -LiteralPath $Guide).Path } catch { }
$stageDir = Join-Path $Guide 'stages'
if (-not (Test-Path -LiteralPath $stageDir)) { Stop-With ('guide-missing ' + $stageDir) 3 }

$catalog = [System.Collections.Generic.List[object]]::new()
foreach ($file in @(Get-ChildItem -LiteralPath $stageDir -Filter '*.md' -File | Sort-Object Name)) {
    $text = [IO.File]::ReadAllText($file.FullName, $utf8)
    $front = [regex]::Match($text, '(?s)\A---\r?\n(?<fm>.*?)\r?\n---')
    if (-not $front.Success) { continue }
    $fmText = $front.Groups['fm'].Value
    $mStage = [regex]::Match($fmText, '(?m)^stage:\s*(?<v>\d+(?:\.\d+)?)\s*$')
    if (-not $mStage.Success) { continue }
    $num = ConvertTo-DecimalOrNull $mStage.Groups['v'].Value
    if ($null -eq $num) { continue }
    $mTitle = [regex]::Match($fmText, '(?m)^title:\s*(?<v>.+)$')
    $mPre = [regex]::Match($fmText, '(?m)^prereq:\s*(?<v>.+)$')
    $catalog.Add([pscustomobject]@{
            Num       = $num
            StageText = $mStage.Groups['v'].Value
            Title     = $(if ($mTitle.Success) { $mTitle.Groups['v'].Value.Trim() } else { 'stage ' + $mStage.Groups['v'].Value })
            Prereq    = $(if ($mPre.Success) { $mPre.Groups['v'].Value } else { '' })
            File      = $file.FullName
        })
}
if ($catalog.Count -eq 0) { Stop-With ('guide-missing no stage front matter in ' + $stageDir) 3 }
$ordered = @($catalog | Sort-Object Num)

$statePath = Join-Path $Repo 'progress.md'
if (-not (Test-Path -LiteralPath $statePath)) {
    Write-Output ('STATE: ไม่มี ' + $statePath)
    Write-Output ('NEXT 1: pwsh -NoProfile -File "' + (Join-Path $Guide 'scripts\setup.ps1') + '" -Profile brain -Root "' + $Repo + '"')
    $template = Join-Path $Guide 'progress.md'
    if ($template -eq $statePath) { Write-Output ('NEXT 2: คัดลอกแม่แบบ progress.md จาก repo หลักสูตรมาวางที่ ' + $statePath) }
    else { Write-Output ('NEXT 2: Copy-Item "' + $template + '" "' + $statePath + '"') }
    Stop-With ('state-missing ' + $statePath) 3
}

# ---------------------------------------------------------------------- state io --
$rawState = [IO.File]::ReadAllText($statePath, $utf8)
$eol = $(if ($rawState.Contains("`r`n")) { "`r`n" } else { "`n" })
$script:stateLines = [System.Collections.Generic.List[string]]::new([string[]]($rawState -split '\r?\n'))
while ($script:stateLines.Count -gt 0 -and $script:stateLines[$script:stateLines.Count - 1].Trim().Length -eq 0) {
    $script:stateLines.RemoveAt($script:stateLines.Count - 1)
}

function Get-Field {
    param([string]$Key)
    $pattern = '^' + [regex]::Escape($Key) + ':(?<rest>.*)$'
    foreach ($line in $script:stateLines) {
        $m = [regex]::Match($line, $pattern)
        if ($m.Success) {
            $value = $m.Groups['rest'].Value
            $comment = [regex]::Match($value, '\s+#.*$')
            if ($comment.Success) { $value = $value.Substring(0, $comment.Index) }
            return $value.Trim()
        }
    }
    return $null
}

function Set-Field {
    param([string]$Key, [string]$Value)
    $pattern = '^' + [regex]::Escape($Key) + ':(?<rest>.*)$'
    for ($i = 0; $i -lt $script:stateLines.Count; $i++) {
        $m = [regex]::Match($script:stateLines[$i], $pattern)
        if (-not $m.Success) { continue }
        $comment = [regex]::Match($m.Groups['rest'].Value, '\s+#.*$')
        $keep = $(if ($comment.Success) { $comment.Value } else { '' })
        $sep = $(if ([string]::IsNullOrEmpty($Value)) { '' } else { ' ' })
        $script:stateLines[$i] = $Key + ':' + $sep + $Value + $keep
        return
    }
    $sep = $(if ([string]::IsNullOrEmpty($Value)) { '' } else { ' ' })
    $script:stateLines.Add($Key + ':' + $sep + $Value)
}

function Save-Progress {
    [IO.File]::WriteAllText($statePath, (($script:stateLines -join $eol) + $eol), $utf8)
}

$stateStageText = Get-Field 'stage'
if ([string]::IsNullOrWhiteSpace($stateStageText)) { Stop-With ('state-bad stage missing in ' + $statePath) 3 }
$stateStage = ConvertTo-DecimalOrNull $stateStageText
if ($null -eq $stateStage) { Stop-With ('unknown-stage ' + $stateStageText) 3 }

$stateStepText = Get-Field 'step'
$stateStep = -1
if (-not [int]::TryParse($stateStepText, [ref]$stateStep) -or $stateStep -lt 0) {
    Stop-With ('state-bad step "' + $stateStepText + '" in ' + $statePath) 3
}
$stateStatus = Get-Field 'status'
if ([string]::IsNullOrWhiteSpace($stateStatus)) { $stateStatus = 'not-started' }
$stateBlocked = Get-Field 'blocked_on'
if ($null -eq $stateBlocked) { $stateBlocked = '' }

# ------------------------------------------------------------------ pick a stage --
$target = $null
foreach ($entry in $ordered) { if ($entry.Num -eq $stateStage) { $target = $entry; break } }
if (-not $target) { Stop-With ('unknown-stage ' + $stateStageText) 3 }

$newStageNum = $stateStage
$newStageText = $target.StageText
$newStep = $stateStep
$newStatus = $stateStatus
$newBlocked = $stateBlocked

if ($PSBoundParameters.ContainsKey('Stage') -and -not [string]::IsNullOrWhiteSpace($Stage)) {
    $jump = ConvertTo-DecimalOrNull $Stage
    if ($null -eq $jump) { Stop-With ('unknown-stage ' + $Stage) 3 }
    $target = $null
    foreach ($entry in $ordered) { if ($entry.Num -eq $jump) { $target = $entry; break } }
    if (-not $target) { Stop-With ('unknown-stage ' + $Stage) 3 }
    $unmet = [System.Collections.Generic.List[string]]::new()
    foreach ($m in [regex]::Matches($target.Prereq, 'm(?<n>\d+(?:\.\d+)?)')) {
        $need = ConvertTo-DecimalOrNull $m.Groups['n'].Value
        if ($null -eq $need) { continue }
        if ($stateStage -le $need) { $unmet.Add('m' + $m.Groups['n'].Value) }
    }
    if ($unmet.Count -gt 0) {
        Stop-With ('prereq-not-done stage ' + $target.StageText + ' needs ' + ($unmet -join ',') + ' (passed through stage ' + $stateStageText + ' only)') 3
    }
    $newStageNum = $jump
    $newStageText = $target.StageText
    $newStep = 0
    $newStatus = 'in-progress'
    $newBlocked = ''
}

$stageText = [IO.File]::ReadAllText($target.File, $utf8)
try { $steps = Get-StageSteps -Text $stageText -File $target.File }
catch { Stop-With ($_.Exception.Message -replace '^parse\s+', 'parse ') 1 }
$total = $steps.Count
if ($newStep -gt $total) { $newStep = $total }

# --------------------------------------------------------------------- mutations --
$statusNote = ''
switch ($Status) {
    'reset' {
        $newStep = 0
        $newStatus = 'in-progress'
        $newBlocked = ''
    }
    'blocked' {
        if ([string]::IsNullOrWhiteSpace($BlockedOn) -and [Console]::IsInputRedirected) {
            $BlockedOn = [Console]::In.ReadLine()
        }
        if ([string]::IsNullOrWhiteSpace($BlockedOn)) { $BlockedOn = 'ไม่ระบุอาการ (ผู้เรียนไม่ได้บอก)' }
        $newStatus = 'blocked'
        $newBlocked = ($BlockedOn -replace '\s+', ' ').Trim()
    }
    'done' {
        $finishedAlready = ($newStatus -eq 'done' -and $newStep -ge $total)
        if (-not $finishedAlready) {
            $justFinished = $steps[$newStep].Num
            $newStep = $newStep + 1
            if ($newStep -ge $total) {
                $idx = 0
                for ($i = 0; $i -lt $ordered.Count; $i++) { if ($ordered[$i].Num -eq $target.Num) { $idx = $i; break } }
                if ($idx -lt $ordered.Count - 1) {
                    $target = $ordered[$idx + 1]
                    $stageText = [IO.File]::ReadAllText($target.File, $utf8)
                    try { $steps = Get-StageSteps -Text $stageText -File $target.File }
                    catch { Stop-With ($_.Exception.Message -replace '^parse\s+', 'parse ') 1 }
                    $total = $steps.Count
                    $newStageNum = $target.Num
                    $newStageText = $target.StageText
                    $newStep = 0
                    $newStatus = 'not-started'
                }
                else {
                    $newStep = $total
                    $newStatus = 'done'
                }
            }
            else {
                $newStatus = 'in-progress'
            }
            $statusNote = 'stage ' + $stateStageText + ' step ' + $justFinished
        }
    }
}

$mutated = $false
if ($newStageNum -ne $stateStage) { Set-Field 'stage' $newStageText; $mutated = $true }
if ($newStep -ne $stateStep) { Set-Field 'step' ([string]$newStep); $mutated = $true }
if ($newStatus -ne $stateStatus) { Set-Field 'status' $newStatus; $mutated = $true }
if ($newBlocked -ne $stateBlocked) { Set-Field 'blocked_on' $newBlocked; $mutated = $true }
if ($statusNote) { Set-Field 'last_check' $statusNote; $mutated = $true }
if ($mutated) {
    Set-Field 'last_updated' ((Get-Date).ToString('yyyy-MM-dd HH:mm:ss', $inv))
    Save-Progress
}

# ------------------------------------------------------------------------ report --
$k = [Math]::Min($newStep + 1, $total)
$finished = ($newStatus -eq 'done' -and $newStep -ge $total)

Write-Output ('STAGE ' + $target.StageText + ' — ' + $target.Title)
Write-Output ('STEP ' + $k + '/' + $total)

if ($finished) {
    Write-Output 'ACTION: จบหลักสูตรนี้แล้ว — ไม่มีขั้นเหลือ (สถานะ done ใน progress.md)'
    Write-Output 'RUN: -'
    Write-Output 'EXPECT: -'
    Write-Output ('SOURCE: ' + $target.File)
}
else {
    $step = $steps[$k - 1]
    $head = $step.Head
    $head = $head -replace '^`\(\s*\d+[^`]*\)`\s*', ''
    $head = $head -replace '^\(\s*\d+\s*,\s*S\d+[^)]*\)\s*', ''

    $run = $null
    $inFence = $false
    foreach ($line in $step.Body) {
        if ($line -match '^\s*```') { $inFence = -not $inFence; continue }
        if (-not $inFence -or $run) { continue }
        $t = $line.Trim()
        if ($t.Length -eq 0 -or $t.StartsWith('#')) { continue }
        $run = $t
    }
    if (-not $run) { $run = '-' }

    if ($run -eq '-' -and $head -match '3 ตัวแปร') {
        $setupVars = Get-SetupCommands -Text $stageText
        if ($setupVars.Count -gt 0) { $run = ($setupVars -join '; ') }
    }

    $block = ($step.Head + "`n" + ($step.Body -join "`n"))
    $blockPlain = $block -replace '`', ''
    $gateRows = Get-GateRows -Text $stageText

    # 1) a gate row whose check command is named in this step
    $expect = $null
    foreach ($row in $gateRows) {
        $cmd = ($row.Cmd -replace '`', '').Trim()
        if ($cmd.Length -ge 8 -and $blockPlain.Contains($cmd)) { $expect = ($row.Expect -replace '`', '').Trim(); break }
    }
    # 2) the literal the stage file writes for THIS step, behind an expectation cue
    if (-not $expect) {
        $m = [regex]::Match($block, '(?:ต้องเห็น|ต้องได้|ต้องขึ้น)[^`\r\n]{0,60}?`(?<lit>(?:PASS|FAIL) [^`\r\n]+)`')
        if ($m.Success) { $expect = $m.Groups['lit'].Value.Trim() }
    }
    # 3) longest prefix of a section-4 literal that occurs here (whole tokens only)
    if (-not $expect) {
        foreach ($row in $gateRows) {
            $literal = ($row.Expect -replace '`', '').Trim()
            if ($literal -notmatch '^(PASS|FAIL) ') { continue }
            $hit = Get-LiteralInText -Text $blockPlain -Literal $literal
            if ($hit -and $hit -notmatch '[=:/]$') { $expect = $hit; break }
        }
    }
    if (-not $expect) { $expect = '-' }

    Write-Output ('ACTION: ' + (Get-FirstSentence $head))
    Write-Output ('RUN: ' + $run)
    Write-Output ('EXPECT: ' + $expect)
    Write-Output ('SOURCE: ' + $target.File + ' §2 ข้อ ' + $step.Num)
}
Write-Output ('STATE: status=' + $newStatus + $(if ($newStatus -eq 'blocked' -and $newBlocked) { ' blocked_on=' + $newBlocked } else { '' }))
Write-Output ('PASS next-step stage=' + $target.StageText + ' step=' + $k + '/' + $total)
exit 0
