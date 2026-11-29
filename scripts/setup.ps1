#Requires -Version 7.0
# setup.ps1 - creates the brain skeleton (design section 3, row setup.ps1).
# also creates personal\private\ (gitignored privacy fence) - see check-brain.ps1 -Rules private.
# Idempotent: existing files are kept unless -Force, so a later AGENTS.md v1 is never destroyed by accident.

[CmdletBinding()]
param(
    [ValidateSet('brain')]
    [string]$Profile = 'brain',
    [string]$Root = 'C:\dev\second-brain',
    [string]$Guide = (Split-Path -Parent $PSScriptRoot),
    [switch]$Force
)

[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$OutputEncoding = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference = 'Stop'

$folders = @(
    'personal', 'business', 'knowledge', 'knowledge\competitors', 'decisions',
    'inbox', 'skills', 'content', 'scratch', 'notes'
)

# .claude holds settings.json (M2 step 2); create it here so a re-run and a fresh clone both have it.
$harnessDirs = @('.claude')

# personal\private is the privacy fence: created, gitignored, never read unless the owner asks.
# Deliberately outside $folders so the "10 folders" contract in check-machine stays stable.
$privateDirs = @('personal\private')

# Design section 3 names the first four entries; the rest of the header is the contract later gates read.
$builtin = @{
    'gitignore'       = @(
        '# machine-local only: never committed (design 0.6)',
        'notes/',
        'scratch/',
        'personal/private/',
        'inbox/weekly-log-*.md',
        'inbox/NEEDS-HUMAN-*.md',
        ''
    ) -join "`n"
    'published'       = @(
        '# published',
        '',
        '<!-- one row per post that actually went out; platform = ig | line | sign -->',
        '',
        '| date | platform | file | published_by |',
        '| --- | --- | --- | --- |',
        ''
    ) -join "`n"
    'agent-lessons'   = @(
        '# agent-lessons',
        '',
        '<!-- one heading per lesson; tags: #tool #verify #prompt #permission -->',
        ''
    ) -join "`n"
    'tooling-log'     = @(
        '# tooling-log',
        '',
        '<!-- one block per tool: tool: / version: / where: / sha256: / ran: / negative: -->',
        ''
    ) -join "`n"
}

$specs = @(
    [pscustomobject]@{ Rel = 'AGENTS.md'; Template = 'AGENTS.md' },
    [pscustomobject]@{ Rel = '.gitignore'; Builtin = 'gitignore' },
    [pscustomobject]@{ Rel = 'content\published.md'; Builtin = 'published' },
    [pscustomobject]@{ Rel = 'knowledge\agent-lessons.md'; Builtin = 'agent-lessons' },
    [pscustomobject]@{ Rel = 'notes\tooling-log.md'; Builtin = 'tooling-log' }
)

$templateDir = Join-Path $Guide 'templates'
$agentsTemplate = Join-Path $templateDir 'AGENTS.md'
if (-not (Test-Path -LiteralPath $agentsTemplate)) {
    Write-Output ('FAIL setup template missing: ' + $agentsTemplate)
    exit 1
}

function Test-WrittenFile {
    param([string]$Path, [string]$Expected)
    $bytes = [IO.File]::ReadAllBytes($Path)
    if ($bytes.Length -ge 3 -and $bytes[0] -eq 0xEF -and $bytes[1] -eq 0xBB -and $bytes[2] -eq 0xBF) {
        return @{ Ok = $false; Detail = 'has BOM' }
    }
    $back = [Text.UTF8Encoding]::new($false, $true).GetString($bytes)
    if ($back -ne $Expected) { return @{ Ok = $false; Detail = 'read-back differs' } }
    @{ Ok = $true; Detail = 'utf8-no-bom' }
}

$errors = [System.Collections.Generic.List[string]]::new()
$counts = @{ new = 0; kept = 0; rewritten = 0 }

Write-Host ('root: ' + $Root)

try {
    if (-not (Test-Path -LiteralPath $Root)) {
        New-Item -ItemType Directory -Force -Path $Root | Out-Null
    }
}
catch {
    Write-Output ('FAIL setup cannot create root: ' + $Root + ' - ' + $_.Exception.Message)
    exit 1
}

foreach ($folder in $folders) {
    try {
        New-Item -ItemType Directory -Force -Path (Join-Path $Root $folder) | Out-Null
        Write-Host ('  [dir ] ' + $folder)
    }
    catch {
        $errors.Add(('folder ' + $folder + ': ' + $_.Exception.Message))
        Write-Host ('  [FAIL] ' + $folder + ' - ' + $_.Exception.Message)
    }
}

foreach ($folder in $harnessDirs) {
    try {
        New-Item -ItemType Directory -Force -Path (Join-Path $Root $folder) | Out-Null
        Write-Host ('  [dir ] ' + $folder)
    }
    catch {
        $errors.Add(('folder ' + $folder + ': ' + $_.Exception.Message))
        Write-Host ('  [FAIL] ' + $folder + ' - ' + $_.Exception.Message)
    }
}

foreach ($folder in $privateDirs) {
    try {
        New-Item -ItemType Directory -Force -Path (Join-Path $Root $folder) | Out-Null
        Write-Host ('  [dir ] ' + $folder + ' (private)')
    }
    catch {
        $errors.Add(('folder ' + $folder + ': ' + $_.Exception.Message))
        Write-Host ('  [FAIL] ' + $folder + ' - ' + $_.Exception.Message)
    }
}

foreach ($spec in $specs) {
    $dest = Join-Path $Root $spec.Rel
    try {
        if ($spec.PSObject.Properties.Name -contains 'Template') {
            $tpl = Join-Path $templateDir $spec.Template
            $text = [IO.File]::ReadAllText($tpl, [Text.UTF8Encoding]::new($false))
            $source = 'template'
        }
        else {
            $text = [string]$builtin[$spec.Builtin]
            $source = 'builtin'
        }
        if (-not $text.EndsWith("`n")) { $text += "`n" }

        if ((Test-Path -LiteralPath $dest) -and -not $Force) {
            $counts.kept++
            Write-Host ('  [keep] ' + $spec.Rel + ' (exists; use -Force to rewrite)')
            continue
        }

        $existed = Test-Path -LiteralPath $dest
        [IO.File]::WriteAllText($dest, $text, [Text.UTF8Encoding]::new($false))
        $check = Test-WrittenFile -Path $dest -Expected $text
        if (-not $check.Ok) {
            $errors.Add(($spec.Rel + ': ' + $check.Detail))
            Write-Host ('  [FAIL] ' + $spec.Rel + ' - ' + $check.Detail)
            continue
        }
        if ($existed) { $counts.rewritten++ } else { $counts.new++ }
        Write-Host ('  [{0}] {1} ({2})' -f $(if ($existed) { 'rewr' } else { 'new ' }), $spec.Rel, $source)
    }
    catch {
        $errors.Add(($spec.Rel + ': ' + $_.Exception.Message))
        Write-Host ('  [FAIL] ' + $spec.Rel + ' - ' + $_.Exception.Message)
    }
}

Write-Host ''
if ($errors.Count -gt 0) {
    Write-Output ('FAIL setup root={0} errors={1} first={2}' -f $Root, $errors.Count, $errors[0])
    exit 1
}
Write-Output ('PASS setup root={0} folders={1} new={2} kept={3} rewritten={4} claude=1' -f $Root, $folders.Count, $counts.new, $counts.kept, $counts.rewritten)
exit 0
