# ai-workflow-guide

หลักสูตร 8 module ที่พาคนทำร้านให้ใช้ CLI agent กับข้อมูลจริงของร้าน โดยไม่ต้องเขียนโค้ด
แต่ละ module ให้ agent ก้าวข้าม "ขอบเขตความไว้ใจ" ใหม่ **หนึ่ง** ขอบเขต: อ่าน → เขียนในรั้ว → แก้ความรู้เดิม → commit เอง → skill → ไม่มีคนเฝ้า → แตะเครื่อง → ขนาน
ทุก module จบด้วยของที่ใช้กับร้านได้จริง + gate ที่เครื่องตรวจเอง + ความพังที่น่าจะเกิดที่สุดพร้อมคำสั่งปลดที่เขียนไว้ก่อน
repo นี้คือ **ตัวสินค้า**: ไม่มีข้อมูลร้านจริง ราคา หรือชื่อคู่แข่งอยู่ในนี้แม้บรรทัดเดียว

**3 ราก — ทุกคำสั่งอ้าง path เต็มเสมอ**

| ตัวย่อ | path | คืออะไร | ขึ้น git? |
| --- | --- | --- | --- |
| `$G` | `C:\dev\ai-workflow-guide` | repo นี้ (หลักสูตร + สคริปต์ + template) | ใช่ |
| `$B` | `C:\dev\second-brain` | repo ของร้าน (ข้อมูลจริงของเขา) — ไม่มี `scripts/` | ใช่ ยกเว้น `notes/` `scratch/` |
| `$S` | `%LOCALAPPDATA%\second-brain` | state ของเครื่อง (heartbeat, log รอบรัน, `runs.jsonl`) | ไม่ (อยู่นอกรีโป) |

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

## ความคืบหน้า

| module | boundary | artifact | gate | status |
| --- | --- | --- | --- | --- |
| M1 `stages/01-read-first-answer.md` | agent อ่านไฟล์ของคุณ | `$B\personal\` 3 ไฟล์ seed (คุณเขียนเอง) + `notes\answer-M1.md` + `notes\verify-M1.md`; `business\costs.md` เป็นโบนัสถ้ามีธุรกิจ | `check-machine -Profile full` · `check-brain -Rules personal` · `check-citations -Min 6` · `check-remote` | ☐ |
| M2 `stages/02-write-inside-a-fence.md` | agent เขียนไฟล์ (commit เป็นของผม) | `$B\AGENTS.md` v1 (8 หมวด) + `personal\` 3 ไฟล์จาก grillme + รั้ว `personal\private\` + ไฟล์ที่ agent เขียน (`personal\week-plan.md`) | `check-permissions` · `check-notes -Need A,B,C` · subject `feat(personal): week plan v1` · `check-brain -Rules private` | ☐ |
| M3 `stages/03-trustworthy-numbers.md` | agent แก้ความรู้เดิม และตัวเลขไปถึงการตัดสินใจเรื่องเงิน (ถ้ามีธุรกิจ) | `$B\decisions\YYYY-MM-*.md` + `notes\verify-M3.md` (2 แหล่ง) | `check-citations` ×3 · `check-template` · `check-decisions` · `check-inbox` | ☐ |
| M4 `stages/04-competitor-loop.md` | agent เขียนประวัติ git | `$B\knowledge\competitors\` 2 ไฟล์ + 2 commit ที่ agent ทำ | `check-report -Rules fields` · subject `research(competitors):` · `check-remote` | ☐ |
| M5 `stages/05-one-voice-skill.md` | agent ผลิตข้อความที่ลูกค้าเห็น ซ้ำได้ | `$B\skills\cafe-copywriter\SKILL.md` + `.claude\skills\` link + `content\published.md` | `check-skill` · `check-skill-link` · `check-copy` | ☐ |
| M6 `stages/06-unattended.md` | agent รันตามเวลาโดยไม่มีคนดู | `$B\inbox\weekly-<stamp>.md` + `weekly-log-<stamp>.md` + `$S\runs.jsonl` | log `exit_code: 0` + `task_last_run` ตรง · `check-copy -Draft` · `check-notes -Need W1..W4` | ☐ |
| M7 `stages/07-machine-and-chaos.md` | agent เปลี่ยนสภาพเครื่อง | `$B\notes\tooling-log.md` + `notes\runbook.md` + drills D1–D4 | `check-proof` · `check-encoding` · `check-text -Against` | ☐ |
| M8 `stages/08-parallel-and-graduate.md` | agent หลายตัวพร้อมกัน | `$B\content\plan-<week>.md` + 3 ไฟล์ `inbox\<week>-post-*.md` | `check-runs -Consecutive 3` · `check-copy` ×3 · `check-proof -Tool <new>` · `check-citations` (`07-smoke`) | ☐ |

## ใช้กับ agent อย่างไร

เปิด session ใหม่ใน `$B` แล้ววางบรรทัดนี้ตรง ๆ:

```
อ่าน README แล้วบอกว่าฉันอยู่ module ไหน ต้องทำอะไรต่อ
```

agent ที่เย็นสนิทอ่านได้แค่ **ไฟล์เดียว** ดังนั้นทุกไฟล์ใน `stages/` เขียนให้ self-contained: มี 3 ตัวแปร (`$G/$B/$S`), คำสั่งเต็ม, พรอมป์เต็ม, path เต็ม, และ "บรรทัดที่ต้องเห็น" อยู่ในไฟล์นั้นแล้ว
ถ้า agent ขออะไรที่ไม่มีในไฟล์ stage แปลว่าไฟล์นั้นยังไม่พร้อม — หยุด แล้วแจ้ง mentor (นี่คือ cold-agent test)

## กฎเหล็ก 6 ข้อ

1. **push ทุก session** — `git -C $B push` ปิดท้ายทุกครั้ง; "ย้อนได้" ที่อยู่บนเครื่องเดียวคือคำโกหก
2. **ห้ามใช้ bypass permissions** ทั้งหลักสูตร — ถ้า agent ทำเกินสิทธิ์ ให้แก้ที่ `AGENTS.md`/`settings.json` ไม่ใช่เปิด bypass
3. **อ่าน diff ก่อน commit ทุกครั้ง** — `git -C $B diff` แล้วจึง `add` เป็น path ๆ (ห้าม `git add -A`)
4. **ห้ามลบอะไรโดยไม่ถามเจ้าของ** — agent ลบไม่ได้ และคนก็ต้องถามก่อนลบของร้าน
5. **`inbox/` ต้องว่างทุกสัปดาห์** — `& "$G\scripts\check-inbox.ps1" -Repo $B`; ไฟล์ดิบที่ค้างเกิน 7 วันคือ brain กลายเป็นสุสาน
6. **ไฟล์ไทยเป็น UTF-8 ไม่มี BOM** — และสคริปต์ที่เขียนไฟล์ไทยต้องรันด้วย `pwsh` เท่านั้น **ห้าม `powershell.exe`** (5.1 อ่าน no-BOM เป็น CP874 → ข้อความเพี้ยนแบบเงียบ)

## ถ้าติด

รันชุดนี้ก่อนถามใคร แล้วคัดลอกบรรทัดที่ขึ้นต้น `FAIL` ส่งให้ mentor:

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
```

## Changelog

- **v0.5 (2026-11-29)** — `tests/` 42 เคสพิสูจน์สคริปต์ทั้งชุด · `stages/00-start-here.md` · `scripts/doctor.ps1` · `DEFECTS.md` · `assets/M1-cheatsheet.md` · back-port 6 จุดบกพร่องลง `docs/design.md` + `docs/design-corrections.md`
- **v0.4 (2026-11-29)** — cold-agent test รอบ 2: แก้ gate ที่ผ่านไม่ได้ใน M6/M8, drill ที่ทำไม่ได้จริง, `published.md` เหลือ 4 คอลัมน์เดียวกับ `setup.ps1`
- **v0.3 (2026-11-29)** — cold-agent test รอบ 1: ปิด 30 defect ใน M1–M8 (producer ผิด, path ข้ามราก, ตัวแปรตายข้าม session, gate ที่ขัดกับขั้นตอน)

- **v0.2 (2026-11-29)** — เพิ่ม `README.md` (หน้านี้), `HANDOFF.md` (คู่มือ mentor 8 module), `appendix-A-coding-with-agents.md` (ไม่บังคับ) และ `assets/prerequisite-graph.md`
- **v0.1** — โครง 8 stage แบบ ladder (brief → delegate → verify → file → reflect วนซ้ำ). เก็บไว้ที่ `docs/design-v1-ladder.md` เพื่อเทียบว่าทำไมถูกแทนที่ — ไม่ใช่หลักสูตรที่ใช้แล้ว
