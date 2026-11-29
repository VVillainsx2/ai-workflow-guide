# tests — regression harness for the check scripts

Nothing here is documentation of the guide. This folder is the proof that the
scripts in `..\scripts\` still behave the way `docs\design.md` §3 says they do.

```
pwsh -NoProfile -File tests\run-all.ps1            # table + PASS/FAIL summary
pwsh -NoProfile -File tests\run-all.ps1 -Verbose   # also stream each child's output
```

`run-all` runs every case as a real child process (`pwsh -NoProfile -File
..\scripts\<script>.ps1 ...`), compares the exit code, and asserts that the
**last non-empty output line starts with `PASS` or `FAIL`** as the case expects.
Exit codes are part of the contract: `0` pass, `1` fail, `2` citations below
`-Min`, `3` precondition (missing repo/file/ref/settings), so a case declares
both the code and the verdict line.

The harness never edits a committed fixture. Each case gets a throwaway copy
under `%TEMP%\guide-tests-*`, which is removed in a `finally` block.

## The rule that keeps this worth having

> **Any change to `..\scripts\*.ps1` must leave `run-all` green
> (`PASS tests 42`).**

If a script's contract changes on purpose, change the affected case's expected
exit code / verdict in the same commit and say why. A red `run-all` is a
release blocker; a deleted or weakened case is worse than a red one.

Fixtures are UTF-8 **without BOM** and contain no machine-specific state, so they
belong in git. The only BOM in the tree is the deliberate defect in
`fixture-broken\business\brand-voice.md`.

## Fixtures

| folder | what it is | used for |
| --- | --- | --- |
| `fixture-brain\` | a small, *valid* `second-brain`: costs table with 3 complete rows, 3 personal files with ≥5 numbered facts, drills A/B/C, a complete competitor report (10 fields + `accessed:` + 3 confidence rows), a decision with a far-future `review_on`, 2 published rows, a 26-line skill, one fresh inbox file, a `tooling-log.md` proving `grillme`, and `.claude\settings.json` with 4 named deny rules | the PASS side of every brain check |
| `fixture-broken\` | the same tree with one defect per check so the cause is unambiguous: a `costs` row with an empty `unit`, `habits.md` with 3 facts, a competitor report with no `hours`, a BOM-encoded `brand-voice.md`, a past `review_on`, an 8-day-old inbox file, a drifted `.claude\skills\cafe-copywriter` copy, and `Write(./**)` in `settings.allow` | the FAIL side of brain checks |
| `fixture-guide\good\` | one valid stage (`time_h: 2`, `sessions: [60, 60]`, 4 step labels summing correctly, `$G/$B/$S` declared in the first fence) plus a `scripts\check-stub.ps1` that prints `PASS`/`FAIL` | `check-paths` and `check-times` pass |
| `fixture-guide\bad-times\` | same stage, step labels add up to 20 of 120 minutes | `check-times` fail |
| `fixture-guide\no-vars\` | first code fence never declares `$G/$B/$S` | `check-paths` fail |
| `variants\` | single-purpose inputs that do not belong in a whole tree: three `check-copy` posts (valid / invented number / price-shared-by-another-item), three `check-citations` answers, drills without `version:`, a fallback `walls.md`, a weak skill, a 2-row confidence section | one narrow case each |

mtime-based cases (`check-inbox`) and git-based cases (`check-text`) set up
their own state at run time, because git does not store `LastWriteTime` and a
fixture must not be a git repository.

`fixture-broken` is intentionally *not* internally consistent: each case reads
only the file that carries its defect, so one broken file never masks another
check.

## Adding a case

1. Prefer reusing a fixture. If the input is a single file, add it to
   `variants\`; if it is a whole repo state, add a file to the matching fixture
   (never add a second defect to a file another case already relies on).
2. Write the file as UTF-8 **without BOM** (see the note below).
3. Register the case in `run-all.ps1` next to the other cases for that script:

```powershell
Add-Case 'copy-msg' 'check-copy.ps1' 1 'FAIL' 'brain' `
{ param($r) @('-Repo', $r, '-File', (Get-Variant 'post-bad-price.md')) }
```

Signature: `Add-Case <name> <script> <expected exit> <PASS|FAIL> <fixture|$null> <arguments> [<prepare>]`.

- `<arguments>` is a scriptblock that receives the copied repo path and returns
  the argument array.
- `<prepare>` is an optional scriptblock that receives the repo path and mutates
  the throwaway copy only (set mtimes, create a junction, copy a variant over a
  fixture file). It runs before the arguments block.
- Use `$null` as the fixture when the case builds its own directory (see
  `text-pass` / `settings-precondition`).
- Names are lowercase, `<script>-<what>`, and unique. The expected pair must be
  the pair the script promises in `docs\design.md` §3, not what it happens to do.

4. Run `pwsh -NoProfile -File tests\run-all.ps1` and confirm the new row is `ok`
   and the total in the summary went up by one.

## Non-negotiable rules

- **UTF-8, no BOM** for every fixture and variant, except the one BOM defect.
  To create a file byte-exactly:

  ```powershell
  [IO.File]::WriteAllText($p, $text, [Text.UTF8Encoding]::new($false))
  ```

  Then verify with `check-encoding` or by reading the first three bytes.
- **Never point a case at `C:\dev\second-brain`** or any path outside
  `$PSScriptRoot`. All fixtures and variant paths are resolved from
  `$PSScriptRoot`; temporary work lives under `%TEMP%`.
- **No network, no git operations in the guide repo.** `check-text` needs git, so
  its cases create a throwaway repo under `%TEMP%` and commit there.
- **Assert both the exit code and the verdict line.** Exit 0 with `FAIL ...` (or
  the reverse) is a harness bug, not a pass.
- **One defect per broken file.** If a FAIL case stops failing, the fixture
  drifted — fix the fixture, not the expectation.
- `check-decisions` needs a future date: use `2099-12-31`, never "today + 30",
  so the fixture cannot expire.
- `check-paths` / `check-times` are read-only over `-Guide`; their fixtures are
  self-contained guide roots (`fixture-guide\good|bad-times|no-vars`), so the
  real `..\stages\` is never involved.
