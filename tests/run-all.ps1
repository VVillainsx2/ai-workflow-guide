#Requires -Version 7.0
# tests\run-all.ps1 — regression harness for the guide's check scripts.
# Runs each script as a real child process against a committed fixture and compares
# exit code + the verdict line (last non-empty line must start with PASS or FAIL).
#
#   pwsh -NoProfile -File tests\run-all.ps1            # table + summary
#   pwsh -NoProfile -File tests\run-all.ps1 -Verbose   # also stream child output
#
# Every path is derived from $PSScriptRoot. Nothing here touches C:\dev\second-brain.

param([switch]$Verbose)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Continue'

$testsRoot = $PSScriptRoot
$guideRoot = Split-Path -Parent $testsRoot
$scriptsDir = Join-Path $guideRoot 'scripts'
$variantsDir = Join-Path $testsRoot 'variants'
$fixtures = @('fixture-brain', 'fixture-broken', 'fixture-guide', 'fixture-venture')

foreach ($f in $fixtures) {
    if (-not (Test-Path -LiteralPath (Join-Path $testsRoot $f))) { throw "missing fixture: $f" }
}
if (-not (Test-Path -LiteralPath $scriptsDir)) { throw "missing scripts dir: $scriptsDir" }

$pwshExe = (Get-Command pwsh -ErrorAction SilentlyContinue).Source
if (-not $pwshExe) { $pwshExe = Join-Path $PSHOME 'pwsh.exe' }
if (-not (Test-Path -LiteralPath $pwshExe)) { throw 'pwsh 7 not found on PATH' }

$workRoot = Join-Path ([IO.Path]::GetTempPath()) ('guide-tests-' + [guid]::NewGuid().ToString('N').Substring(0, 8))
New-Item -ItemType Directory -Force -Path $workRoot | Out-Null
$script:caseNo = 0

function New-CaseDir {
    $script:caseNo++
    $d = Join-Path $workRoot ('case-{0:d3}' -f $script:caseNo)
    New-Item -ItemType Directory -Force -Path $d | Out-Null
    return $d
}

function Copy-Fixture([string]$name) {
    $src = Join-Path $testsRoot ('fixture-' + $name)
    if (-not (Test-Path -LiteralPath $src)) { throw "fixture not found: $src" }
    $dst = Join-Path (New-CaseDir) 'repo'
    Copy-Item -LiteralPath $src -Destination $dst -Recurse -Force
    return $dst
}

function Write-TextFile([string]$path, [string]$text) {
    $parent = Split-Path -Parent $path
    New-Item -ItemType Directory -Force -Path $parent | Out-Null
    [IO.File]::WriteAllText($path, ($text -replace "`r`n", "`n"), [Text.UTF8Encoding]::new($false))
}

function Initialize-GitRepo([string]$dir) {
    & git -C $dir init -q 2>$null
    if ($LASTEXITCODE -ne 0) { throw "git init failed: $dir" }
    & git -C $dir add -A 2>$null
    if ($LASTEXITCODE -ne 0) { throw "git add failed: $dir" }
    & git -C $dir -c core.hooksPath= -c commit.gpgsign=false -c user.email=tests@example.invalid -c user.name='guide tests' commit -q -m 'fixture init' 2>$null
    if ($LASTEXITCODE -ne 0) { throw "git commit failed: $dir" }
}

function Get-Variant([string]$name) { return (Join-Path $variantsDir $name) }

$cases = [System.Collections.Generic.List[object]]::new()
function Add-Case {
    param($Name, $Script, $Expect, $Verdict, $Fixture, $Arguments, $Prepare)
    $cases.Add([pscustomobject]@{
            Name    = $Name
            Script  = $Script
            Expect  = $Expect
            Verdict = $Verdict
            Fixture = $Fixture
            Args    = $Arguments
            Prepare = $Prepare
        })
}

# ---------------------------------------------------------------- check-brain
Add-Case 'brain-pass' 'check-brain.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r) }
Add-Case 'brain-costs-unit' 'check-brain.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r, '-Rules', 'costs') }
Add-Case 'brain-personal-facts' 'check-brain.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r, '-Rules', 'personal') }
Add-Case 'brain-recipes-pass' 'check-brain.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-Rules', 'recipes') }
Add-Case 'brain-recipes-missing-unit' 'check-brain.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r, '-Rules', 'recipes') }

# ---------------------------------------------------------------- check-citations
Add-Case 'citations-pass' 'check-citations.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-Answer', (Get-Variant 'answer-good.md'), '-Min', '2') }
Add-Case 'citations-orphan' 'check-citations.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-Answer', (Get-Variant 'answer-orphan.md'), '-Min', '2') }
Add-Case 'citations-short' 'check-citations.ps1' 2 'FAIL' 'brain' { param($r) @('-Repo', $r, '-Answer', (Get-Variant 'answer-short.md'), '-Min', '3') }

# ---------------------------------------------------------------- check-encoding
Add-Case 'encoding-pass' 'check-encoding.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-Path', $r) }
Add-Case 'encoding-bom' 'check-encoding.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r, '-Path', $r) }

# ---------------------------------------------------------------- check-text (needs a throwaway git repo)
$script:textRepo = $null
Add-Case 'text-pass' 'check-text.ps1' 0 'PASS' $null `
{ param($r) @('-Repo', $script:textRepo, '-Path', (Join-Path $script:textRepo 'notes\memo.md'), '-Against', 'HEAD') } `
{
    param($r)
    $repo = Join-Path (New-CaseDir) 'repo'
    Write-TextFile (Join-Path $repo 'notes\memo.md') "# memo`n`nบรรทัดที่สอง`n"
    Initialize-GitRepo $repo
    $script:textRepo = $repo
}

Add-Case 'text-changed' 'check-text.ps1' 1 'FAIL' $null `
{ param($r) @('-Repo', $script:textRepo, '-Path', (Join-Path $script:textRepo 'notes\memo.md'), '-Against', 'HEAD') } `
{
    param($r)
    $repo = Join-Path (New-CaseDir) 'repo'
    Write-TextFile (Join-Path $repo 'notes\memo.md') "# memo`n`nบรรทัดที่สอง`n"
    Initialize-GitRepo $repo
    Write-TextFile (Join-Path $repo 'notes\memo.md') "# memo`n`nบรรทัดที่สอง`n`nบรรทัดที่แก้`n"
    $script:textRepo = $repo
}

$script:plainRepo = $null
Add-Case 'text-precondition' 'check-text.ps1' 3 'FAIL' $null `
{ param($r) @('-Repo', $script:plainRepo, '-Path', (Join-Path $script:plainRepo 'notes\memo.md'), '-Against', 'HEAD') } `
{
    param($r)
    $repo = Join-Path (New-CaseDir) 'repo'
    Write-TextFile (Join-Path $repo 'notes\memo.md') "# memo`n"
    $script:plainRepo = $repo
}

# ---------------------------------------------------------------- check-report
Add-Case 'report-fields-pass' 'check-report.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-File', 'knowledge/competitors/2026-11-29-shop-a.md', '-Rules', 'fields') }
Add-Case 'report-fields-fail' 'check-report.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r, '-File', 'knowledge/competitors/2026-11-20-shop-b.md', '-Rules', 'fields') }
Add-Case 'report-confidence-pass' 'check-report.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-File', 'knowledge/competitors/2026-11-29-shop-a.md', '-Rules', 'confidence') }
Add-Case 'report-confidence-fail' 'check-report.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-File', (Get-Variant 'report-confidence-few.md'), '-Rules', 'confidence') }

# ---------------------------------------------------------------- check-copy
Add-Case 'copy-pass' 'check-copy.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-File', (Get-Variant 'post-good.md')) }
Add-Case 'copy-bad-number' 'check-copy.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-File', (Get-Variant 'post-bad-price.md')) }
Add-Case 'copy-duplicate-price' 'check-copy.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-File', (Get-Variant 'post-dup-price.md')) }

# ---------------------------------------------------------------- check-settings
Add-Case 'settings-pass' 'check-settings.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r) }
Add-Case 'settings-catch-all' 'check-settings.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r) }
$script:noSettingsRepo = $null
Add-Case 'settings-precondition' 'check-settings.ps1' 3 'FAIL' $null `
{ param($r) @('-Repo', $script:noSettingsRepo) } `
{
    param($r)
    $repo = Join-Path (New-CaseDir) 'repo'
    New-Item -ItemType Directory -Force -Path $repo | Out-Null
    $script:noSettingsRepo = $repo
}

# ---------------------------------------------------------------- check-notes
Add-Case 'notes-pass' 'check-notes.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-File', 'knowledge/agent-lessons.md', '-Need', 'A,B,C') }
Add-Case 'notes-missing-version' 'check-notes.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-File', (Get-Variant 'agent-lessons-broken.md'), '-Need', 'A,B,C') }

# ---------------------------------------------------------------- check-permissions (both paths)
Add-Case 'permissions-rule-fires' 'check-permissions.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r) }
Add-Case 'permissions-finding-fallback' 'check-permissions.ps1' 0 'PASS' 'brain' `
{ param($r) @('-Repo', $r) } `
{
    param($r)
    Copy-Item -LiteralPath (Get-Variant 'agent-lessons-finding.md') -Destination (Join-Path $r 'knowledge\agent-lessons.md') -Force
    Copy-Item -LiteralPath (Get-Variant 'walls.md') -Destination (Join-Path $r 'notes\walls.md') -Force
}

# ---------------------------------------------------------------- check-skill
Add-Case 'skill-pass' 'check-skill.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-Path', 'skills/cafe-copywriter/SKILL.md') }
Add-Case 'skill-weak-triggers' 'check-skill.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-Path', (Get-Variant 'skill-weak.md')) }

# ---------------------------------------------------------------- check-skill-link (junction / copy / drift)
Add-Case 'skill-link-junction' 'check-skill-link.ps1' 0 'PASS' 'brain' `
{ param($r) @('-Repo', $r, '-Name', 'cafe-copywriter') } `
{
    param($r)
    $skills = Join-Path $r '.claude\skills'
    New-Item -ItemType Directory -Force -Path $skills | Out-Null
    New-Item -ItemType Junction -Path (Join-Path $skills 'cafe-copywriter') -Target (Join-Path $r 'skills\cafe-copywriter') | Out-Null
}

Add-Case 'skill-link-copy' 'check-skill-link.ps1' 0 'PASS' 'brain' `
{ param($r) @('-Repo', $r, '-Name', 'cafe-copywriter') } `
{
    param($r)
    $canon = Join-Path $r 'skills\cafe-copywriter\SKILL.md'
    $destDir = Join-Path $r '.claude\skills\cafe-copywriter'
    New-Item -ItemType Directory -Force -Path $destDir | Out-Null
    Copy-Item -LiteralPath $canon -Destination (Join-Path $destDir 'SKILL.md') -Force
    $sha = (Get-FileHash -LiteralPath $canon -Algorithm SHA256).Hash.Substring(0, 12)
    $log = Join-Path $r 'notes\tooling-log.md'
    [IO.File]::AppendAllText($log, "`nsync: cafe-copywriter sha=$sha 2026-11-29`n", [Text.UTF8Encoding]::new($false))
}

Add-Case 'skill-link-drift' 'check-skill-link.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r, '-Name', 'cafe-copywriter') }

# ---------------------------------------------------------------- check-table
Add-Case 'table-pass' 'check-table.ps1' 0 'PASS' 'brain' { param($r) @('-File', (Join-Path $r 'content\published.md'), '-Cols', '4', '-Min', '2') }
Add-Case 'table-wrong-cols' 'check-table.ps1' 1 'FAIL' 'brain' { param($r) @('-File', (Join-Path $r 'content\published.md'), '-Cols', '5', '-Min', '2') }

# ---------------------------------------------------------------- check-decisions
Add-Case 'decisions-pass' 'check-decisions.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r) }
Add-Case 'decisions-past-review' 'check-decisions.ps1' 1 'FAIL' 'broken' { param($r) @('-Repo', $r) }

# ---------------------------------------------------------------- check-venture
Add-Case 'venture-pass' 'check-venture.ps1' 0 'PASS' 'venture' { param($r) @('-Repo', $r) }
Add-Case 'venture-missing-stop-by' 'check-venture.ps1' 1 'FAIL' 'venture' `
{ param($r) @('-Repo', $r) } `
{
    param($r)
    $p = Join-Path $r 'ventures\oat-cookies\brief.md'
    $text = [IO.File]::ReadAllText($p)
    $text = $text -replace '(?m)^stop_by:.*$', ''
    [IO.File]::WriteAllText($p, $text, [Text.UTF8Encoding]::new($false))
}

Add-Case 'venture-stop-by-past' 'check-venture.ps1' 1 'FAIL' 'venture' `
{ param($r) @('-Repo', $r) } `
{
    param($r)
    $p = Join-Path $r 'ventures\oat-cookies\brief.md'
    $text = [IO.File]::ReadAllText($p)
    $text = $text -replace '(?m)^stop_by:.*$', 'stop_by: 2020-01-01'
    [IO.File]::WriteAllText($p, $text, [Text.UTF8Encoding]::new($false))
}

Add-Case 'venture-interview-thin' 'check-venture.ps1' 1 'FAIL' 'venture' `
{ param($r) @('-Repo', $r) } `
{
    param($r)
    $p = Join-Path $r 'ventures\oat-cookies\interview.md'
    $lines = [IO.File]::ReadAllLines($p) | Where-Object { $_ -notmatch '^\|\s*[1-5]\s*\|' }
    [IO.File]::WriteAllLines($p, [string[]]$lines, [Text.UTF8Encoding]::new($false))
}

# ---------------------------------------------------------------- check-inbox
Add-Case 'inbox-pass' 'check-inbox.ps1' 0 'PASS' 'brain' `
{ param($r) @('-Repo', $r) } `
{
    param($r)
    Get-ChildItem -LiteralPath (Join-Path $r 'inbox') -File | ForEach-Object { $_.LastWriteTime = (Get-Date).AddDays(-1) }
}

Add-Case 'inbox-stale' 'check-inbox.ps1' 1 'FAIL' 'broken' `
{ param($r) @('-Repo', $r) } `
{
    param($r)
    Get-ChildItem -LiteralPath (Join-Path $r 'inbox') -File | ForEach-Object { $_.LastWriteTime = (Get-Date).AddDays(-8) }
}

# ---------------------------------------------------------------- check-proof
Add-Case 'proof-pass' 'check-proof.ps1' 0 'PASS' 'brain' { param($r) @('-Repo', $r, '-Tool', 'grillme') }
Add-Case 'proof-missing-tool' 'check-proof.ps1' 1 'FAIL' 'brain' { param($r) @('-Repo', $r, '-Tool', 'nope') }

# ---------------------------------------------------------------- check-paths (pass / fail)
Add-Case 'paths-pass' 'check-paths.ps1' 0 'PASS' $null { param($r) @('-Guide', (Join-Path $testsRoot 'fixture-guide\good')) }
Add-Case 'paths-missing-vars' 'check-paths.ps1' 1 'FAIL' $null { param($r) @('-Guide', (Join-Path $testsRoot 'fixture-guide\no-vars')) }

# ---------------------------------------------------------------- check-times (pass / fail)
Add-Case 'times-pass' 'check-times.ps1' 0 'PASS' $null { param($r) @('-Guide', (Join-Path $testsRoot 'fixture-guide\good')) }
Add-Case 'times-short-session' 'check-times.ps1' 1 'FAIL' $null { param($r) @('-Guide', (Join-Path $testsRoot 'fixture-guide\bad-times')) }

# ---------------------------------------------------------------- bootstrap (Windows PowerShell 5.1 clean room)
Add-Case 'bootstrap-cleanroom' '..\tests\bootstrap-cleanroom.ps1' 0 'PASS' $null { param($r) @() }

# ---------------------------------------------------------------- run

$results = [System.Collections.Generic.List[object]]::new()

try {
    foreach ($c in $cases) {
        $repo = $null
        $output = @()
        $code = -1
        $verdict = '-'
        $problem = ''

        try {
            if ($c.Fixture) { $repo = Copy-Fixture $c.Fixture }
            if ($c.Prepare) { & $c.Prepare $repo }
            $argList = @(& $c.Args $repo)
            $scriptPath = Join-Path $scriptsDir $c.Script

            $raw = & $pwshExe -NoProfile -File $scriptPath @argList 2>&1
            $code = $LASTEXITCODE
            $output = @($raw | ForEach-Object { [string]$_ })
            $nonEmpty = @($output | Where-Object { $_.Trim().Length -gt 0 })
            if ($nonEmpty.Count -gt 0) {
                $last = $nonEmpty[-1].Trim()
                if ($last -match '^(PASS|FAIL)\b') { $verdict = $Matches[1] }
            }
        }
        catch {
            $problem = $_.Exception.Message
        }

        $ok = ($code -eq $c.Expect) -and ($verdict -eq $c.Verdict) -and (-not $problem)
        $results.Add([pscustomobject]@{
                Name    = $c.Name
                Expect  = "$($c.Expect)/$($c.Verdict)"
                Actual  = if ($problem) { 'ERROR' } else { "$code/$verdict" }
                Ok      = $ok
                Output  = $output
                Problem = $problem
            })

        if ($Verbose) {
            Write-Host ("--- {0} (expect {1}) ---" -f $c.Name, "$($c.Expect)/$($c.Verdict)")
            if ($problem) { Write-Host ("  ERROR: " + $problem) }
            foreach ($line in $output) { Write-Host ('  ' + $line) }
        }
    }
}
finally {
    Get-ChildItem -LiteralPath $workRoot -Recurse -Force -Directory -ErrorAction SilentlyContinue |
        Where-Object { $_.LinkType -eq 'Junction' } |
        ForEach-Object { [IO.Directory]::Delete($_.FullName) }
    Remove-Item -LiteralPath $workRoot -Recurse -Force -ErrorAction SilentlyContinue
}

$nameW = ($results | ForEach-Object { $_.Name.Length } | Measure-Object -Maximum).Maximum
if ($nameW -lt 24) { $nameW = 24 }
Write-Host ''
Write-Host (('{0,-' + $nameW + '} | {1,-10} | {2,-10} | {3}') -f 'case', 'expected', 'actual', 'result')
Write-Host (('-' * $nameW) + '-+------------+------------+--------')
foreach ($r in $results) {
    $mark = if ($r.Ok) { 'ok' } else { 'fail' }
    Write-Host (('{0,-' + $nameW + '} | {1,-10} | {2,-10} | {3}') -f $r.Name, $r.Expect, $r.Actual, $mark)
}
Write-Host ''

$failed = @($results | Where-Object { -not $_.Ok })
if ($failed.Count -gt 0) {
    foreach ($r in $failed) {
        if ($r.Problem) {
            Write-Host ("  {0}: ERROR {1}" -f $r.Name, $r.Problem)
            continue
        }
        $tail = @($r.Output | Where-Object { $_.Trim().Length -gt 0 })
        $last = if ($tail.Count -gt 0) { $tail[-1].Trim() } else { '<no output>' }
        Write-Host ("  {0}: expected {1}, got {2} -- {3}" -f $r.Name, $r.Expect, $r.Actual, $last)
    }
    Write-Host ''
    Write-Host ("FAIL tests {0}/{1}" -f ($results.Count - $failed.Count), $results.Count)
    exit 1
}

Write-Host ("PASS tests {0}" -f $results.Count)
exit 0
