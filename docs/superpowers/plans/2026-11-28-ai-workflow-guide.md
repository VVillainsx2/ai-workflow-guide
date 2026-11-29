# ai-workflow-guide Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: superpowers:subagent-driven-development. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Build the `ai-workflow-guide/` repo — a staged, self-serve guideline that takes a dev-competent, AI-news-blind cafe owner from installing Claude Code to a self-running weekly content loop with an agent-readable second brain.

**Architecture:** Ladder of 8 stages (`stages/01..08`) over one spine repo (`second-brain`), each stage carrying the same 5-beat loop (brief → delegate → verify → file → reflect) and 3-part gate (ask-and-check / artifact / diagnostic). Support layers: `templates/` (schemas), `prompts/` (one file per job, with done-criteria inside), `scripts/` (PowerShell 7, exit codes, Thai-safe encoding), `HANDOFF.md` (mentor coaching).

**Tech Stack:** Markdown (Thai prose, English paths/tech terms), PowerShell 7 (`pwsh`), PowerShell 5.1-compatible bootstrap script only, git, Claude Code CLI, `npx skills`.

**Spec:** `docs/design.md` (arena champion, 711 lines — the authoritative design; every task argues from it)

## Global Constraints

- Stage numbers are frozen: `01`…`08`. New material goes to appendices, never renumbering.
- Guide prose in Thai; filenames, paths, commands, flags, and technical terms in English.
- Every stage file is self-contained (a cold agent reading that one file can run the stage).
- Every gate condition must be passable even when the work is perfect; every gate value must have an owner (a command that writes it).
- `scripts/check-machine.ps1` must run on Windows PowerShell 5.1 (bootstrap). All other scripts start with `#Requires -Version 7.0` and set UTF-8 console/`utf8NoBOM` (design §5).
- No secrets, no auto-publish, never `--dangerously-skip-permissions`, never `git add -A`.
- Personal data (real menu, prices, competitors) is fenced with `<!-- PERSONAL -->` … `<!-- /PERSONAL -->`; reusable text uses `{{BUSINESS}}`, `{{CITY}}`, `{{PRODUCT_CATEGORY}}`.
- Windows primary; macOS differences only where design §13 specifies.

## Review Focus

- Thai text written by a PS 5.1 default (`Out-File -Encoding utf8`, no `-Encoding`) → mojibake that still "looks done". Caught by: drill G in stage 7 and the encoding rules copied into `templates/AGENTS.md`.
- A gate that can only pass if the learner fails first (e.g. "find an error agent made") → learner stuck forever. Caught by: gate rule 2 in `README.md` and stage 4's `## verify` block wording.
- Automation that dies silently (no run, exit 0, empty draft) → learner mis-learns "AI can't do this". Caught by: 16-field log + `LastTaskResult` + `missed_weeks` in task 6.
- Skill "installed" by name only, never resolved → nothing on disk but a confident claim. Caught by: locator chain + sha256 evidence in stage 2 gate.
- Relative paths that break when the guide repo and `second-brain` sit in different folders. Caught by: every command uses an absolute `C:\dev\...` path or `..\ai-workflow-guide\...` from repo root.

---

### Task 1: Repo skeleton and README map

**Files:** Create `README.md`, `.gitignore`, `docs/design.md` (copied), keep empty `assets/`, `notes/`, `product/`.

**Interfaces — Produces:** the 8-row progress table (`stage | artifact | gate | status`) that every stage file appends its row to; the 6 iron rules (push every session, no bypass permissions, read diff before commit, never delete without asking, inbox empty every week, Thai files UTF-8 no BOM).

- [ ] **Step 1:** Write `README.md` with exactly 5 blocks: what this repo is (≤5 lines) / 8-row table / how to use with an agent (`claude "อ่าน README แล้วบอกว่าฉันอยู่ stage ไหน ต้องทำอะไรต่อ"`) / 6 iron rules / changelog.
- [ ] **Step 2:** Write `.gitignore` (`.arena/`, `node_modules/`, `*.bak`, `inbox/weekly-log-*`).
- [ ] **Step 3:** Verify: `Select-String -Path README.md -Pattern '^\| [0-9]'` returns 8 lines.
- [ ] **Step 4:** Commit `docs: add README map and design`.

### Task 2: Templates (schemas every stage reuses)

**Files:** Create `templates/AGENTS.md`, `templates/brain-schema.md`, `templates/competitor-report.md`, `templates/decision-record.md`, `templates/skill-skeleton/SKILL.md`, `templates/stage-file.md`, `templates/agent-lessons.md`.

**Interfaces — Produces:** `AGENTS.md` v0 (read-only + 7 rule sections incl. Thai encoding rule) as the copy source in stage 1; `stage-file.md` front-matter keys `stage,title,prereq,time,artifact` used by all stage files; `competitor-report.md` with the 10 fixed fields + `## verify` block; `decision-record.md` with a future review date field.

- [ ] **Step 1:** Write the 7 templates; each ≤60 lines except `AGENTS.md` (≤80).
- [ ] **Step 2:** Verify: `Get-ChildItem templates -Recurse -File | Measure-Object` = 7; every `.md` starts with `---` front matter except `AGENTS.md`/`agent-lessons.md`.
- [ ] **Step 3:** Commit `feat(templates): schemas for brain, stages, skills`.

### Task 3: Prompt library (8 files, one job each)

**Files:** Create `prompts/00-install-prove.md`, `01-ask-files.md`, `02-file-into-brain.md`, `03-competitor.md`, `04-write-post.md`, `05-weekly-content.md`, `06-review-diff.md`, `07-smoke-test.md`.

**Interfaces — Produces:** `00-install-prove.md` is the single install contract reused in stages 2 and 8 (locator → install → prove: version, path, sha256, real run → `FAILED` + error on any miss). `05-weekly-content.md` is the automation brief consumed by `scripts/weekly-content.ps1` (must state: no publish, no `business/` edits without asking, no commit).

- [ ] **Step 1:** Write the 8 prompts; each ends with a "เสร็จเมื่อ" (done-when) block that is checkable.
- [ ] **Step 2:** Verify: `Select-String -Path prompts/*.md -Pattern 'เสร็จเมื่อ' | Measure-Object` = 8.
- [ ] **Step 3:** Commit `feat(prompts): one prompt per job with done criteria`.

### Task 4: Scripts (bootstrap + 3 pwsh 7 tools)

**Files:** Create `scripts/check-machine.ps1` (5.1-safe, `-Stage 1a|1b -Repo <path>`, PENDING vs FAIL), `scripts/check-tools.ps1` (installed vs `npm view`, help-diff), `scripts/smoke.ps1` (3 fixed questions), `scripts/weekly-content.ps1` (extracted verbatim from design §7 stage 6).

**Interfaces — Produces:** `check-machine.ps1 -Stage 1a` must print PENDING for claude/pwsh7/gh-auth/repo-path and never FAIL them; `-Stage 1b` must FAIL≠0 when any is missing. `weekly-content.ps1 -Trigger scheduled|manual` writes `inbox/weekly-log-<date>.md` with the 16 fields and exits 0/1/2/3/4/5 per design.

- [ ] **Step 1:** Write the 4 scripts.
- [ ] **Step 2:** Verify 5.1 bootstrap: `powershell.exe -NoProfile -Command "& { .\scripts\check-machine.ps1 -Stage 1a }"` parses and runs without syntax error.
- [ ] **Step 3:** Verify 7 scripts: `pwsh -NoProfile -Command "[void][System.Management.Automation.Language.Parser]::ParseFile((Resolve-Path .\scripts\weekly-content.ps1),[ref]$null,[ref]$e); $e.Count"`
- [ ] **Step 4:** Run `pwsh -NoProfile -File scripts\check-machine.ps1 -Stage 1a` on this machine; record output in `notes/tooling-log.md`.
- [ ] **Step 5:** Scratch test `weekly-content.ps1` in `%TEMP%\second-brain-scratch` with a stub `claude` (no real API call, no touching user files); confirm exit codes 3 and 0 paths.
- [ ] **Step 6:** Commit `feat(scripts): machine check, tools check, smoke, weekly automation`.

### Task 5: Stages 01–02 (fully detailed)

**Files:** Create `stages/01-first-session.md`, `stages/02-rules-and-personal.md`.

**Interfaces — Consumes:** `templates/stage-file.md` front matter, `templates/AGENTS.md` v0→v1, `prompts/00-install-prove.md`, `prompts/01-ask-files.md`, `scripts/check-machine.ps1` stages 1a/1b.

- [ ] **Step 1:** Write `01` with the 11 do-steps from design §7 stage 1 (incl. `notes/claude-help.txt`, Orca install as bonus, 20-min "why CLI ≠ chat" box).
- [ ] **Step 2:** Write `02` with the 9 do-steps (locator chain, 4 proofs, grillme 30–40 min, `AGENTS.md` v1 7 sections, settings.json allow-first, drills A/B/C, branch rule).
- [ ] **Step 3:** Verify: each file has all 8 headings of `templates/stage-file.md`; each gate has ≥3 bullets and each bullet names its evidence owner.
- [ ] **Step 4:** Commit `feat(stages): 01 first session, 02 rules and personal`.

### Task 6: Stages 03–08 (outline depth: goal, do, artifact, gate, time, stuck points)

**Files:** Create `stages/03-ask-the-brain.md`, `04-competitor-loop.md`, `05-cafe-copywriter-skill.md`, `06-automate-one-job.md`, `07-recovery-and-upgrades.md`, `08-orchestration-weekly-loop.md`.

**Interfaces — Consumes:** everything from tasks 2–5; `stages/06` must reference the exact `weekly-content.ps1` flags and `Register-ScheduledTask` block from design §7.

- [ ] **Step 1:** Write 03–08 from design §7, keeping every numeric value (3h/6h, 10 fields, 60 lines, 16 fields, 3 weeks).
- [ ] **Step 2:** Verify: `Select-String -Path stages/*.md -Pattern '^## Gate' | Measure-Object` = 8.
- [ ] **Step 3:** Commit `feat(stages): 03-08`.

### Task 7: HANDOFF, appendix-B, assets, product notes

**Files:** Create `HANDOFF.md` (6 blocks per stage), `appendix-B-superpowers.md` (1 page: which superpowers skills map to which stage beat, optional), `assets/prerequisite-graph.md` (the S1a→S8 graph + 8 ordering traps), `product/PRODUCT-NOTES.md` (empty template).

- [ ] **Step 1:** Write the 4 files.
- [ ] **Step 2:** Verify: `HANDOFF.md` has 8 stage sections; each names 3 diagnostic questions and 3 stuck points copied (not rewritten) from stage files.
- [ ] **Step 3:** Commit `docs: mentor handoff, appendix, assets`.

### Task 8: Cross-file verification and v0.1 tag

- [ ] **Step 1:** Number audit: `Select-String -Path stages/*.md -Pattern 'stage:\s*(\d+)'` → 8 unique, 01–08.
- [ ] **Step 2:** Reference audit: every `prompts/NN-*` and `scripts/*` mentioned in any stage exists (`Test-Path` loop, output must be empty).
- [ ] **Step 3:** Gate-owner audit: every gate bullet in stages 01–02 names a command or file (manual grep; list any bullet that only says "understand").
- [ ] **Step 4:** Encoding audit: every committed `.md` is UTF-8 no BOM (`[IO.File]::ReadAllBytes` first 3 bytes ≠ `EF BB BF`).
- [ ] **Step 5:** Commit and tag `v0.1`; report the 6 success criteria from design §"เกณฑ์หลักสูตรนี้สำเร็จ" as a checklist.
