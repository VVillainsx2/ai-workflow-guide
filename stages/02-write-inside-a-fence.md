---
stage: 2
title: เขียน — ให้ agent จับปากกาในรั้ว
boundary: agent เขียนไฟล์ได้ แต่ commit เป็นของผม
prereq: [m1]
time_h: 3.0
sessions: [90, 90]
payoff_at: S2
artifact: $B\personal\ 3 ไฟล์ (จาก grillme) + `personal\private\` ที่พิสูจน์แล้วว่ากัน git ได้ + ไฟล์ที่ agent เขียน 1 ไฟล์ + $B\knowledge\agent-lessons.md (3 drill)
---

# M2 · เขียน: ให้ agent จับปากกาในรั้ว

<!-- โครงเดียวกับ templates/stage-file.md (design §2.1) — ห้ามลบหัวข้อ.
cold-agent test: วางเฉพาะไฟล์นี้ใน session ใหม่ ต้องเริ่มงานได้ทันทีโดยไม่ถามอะไรที่ไม่มีในไฟล์ -->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile full -Repo $B
```

ต้องเห็นบรรทัดสุดท้าย `PASS check-machine profile=` นำหน้าด้วยค่า `full` (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10)

**ช่องที่ต้องเติมมีช่องเดียว — เติมที่ตารางนี้ที่เดียว:**

| ช่อง | ใครเติม | เติมเมื่อไร | ใช้ที่ |
| --- | --- | --- | --- |
| `<GRILLME_REPO>` | mentor (ถ้าไม่มี ใช้ทางสำรองในข้อ 10) | ก่อนเริ่ม S2 | ข้อ 10 (`npx skills add` / `git clone`) |

- สภาพที่ต้องมี: M1 ผ่าน (มี `origin/main` + seed 3 ไฟล์ใน `personal/` + `personal\private\` ที่ gitignore ไว้), `$B` มี **10 โฟลเดอร์ที่นับ** (`personal business knowledge knowledge/competitors decisions inbox skills content scratch notes` — `notes\` กับ `skills\` อยู่ใน 10 ตัวนั้น) **บวก** `personal\private\` และ `.claude\` ที่ `setup.ps1` สร้างให้แต่ `check-machine` ไม่นับ (ถ้าเครื่องคุณรัน `setup.ps1` เวอร์ชันก่อนหน้า ให้ `New-Item -ItemType Directory -Force "$B\personal\private"` และ `New-Item -ItemType Directory -Force "$B\.claude"`), มี harness ที่รัน `claude` ได้ใน cwd = `$B`
- ถ้าไม่ครบ: ไม่มี `notes\` → กลับไป M1 ข้อ 6 (`setup.ps1`); ไม่มี `origin/main` → M1 ข้อ 15; ไม่มี seed → M1 ข้อ 8
- **เรื่องธุรกิจ:** stage นี้ไม่ถามเรื่องเงิน ไม่ถามเมนู ไม่ถามราคา และไม่ต้องมี `business\` — ชั้นธุรกิจคือ M3 (ถามเมื่อ/ถ้ามีธุรกิจจริง) งานของ M2 คือ "ตัวคุณ" ล้วน ๆ
- เชลล์: ทุกบล็อกที่มี `-Encoding utf8NoBOM` ต้องรันใน **pwsh 7** — Windows PowerShell 5.1 ตอบ `utf8NoBOM is not a valid value`; ถ้าเปิดด้วย `powershell.exe` ให้ปิดแล้วเปิด `pwsh -NoProfile`
- กฎที่ต้องอ่านก่อนเริ่ม: stage นี้ให้ agent **เขียน** ได้ แต่ **commit เป็นของคุณเสมอ** — ทุกdiff ต้องผ่านตาก่อนถึงประวัติ git และ `personal\private\` ต้องไม่ถูกอ่านหรือ commit ตลอด stage

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับตัวเอง, ไม่ใช่ความรู้)

- `personal/` 3 ไฟล์ (identity / habits / heuristics) ที่ agent สัมภาษณ์จากปากคุณเรื่อง **ตัวคุณ** — ใช้เป็น context ของทุกงานถัดไป
- รั้วความเป็นส่วนตัวที่พิสูจน์แล้ว: `personal\private\` มีอยู่ + gitignore + `check-brain -Rules private` เขียว + กติกาใน `AGENTS.md` ที่ห้าม agent แตะ
- ไฟล์ 1 ใบที่ **agent เขียน** (ตาราง 4 คอลัมน์ ≥4 แถว) และ commit เข้าประวัติด้วย subject ตายตัว
- หลักฐานว่าคุณกู้คืนทุกอย่างได้ใน 30 วินาที (`walls.md` มี `lines=0`) และรู้ว่ากติกาไหนบังคับพฤติกรรม agent ได้จริง

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรในเชลล์นี้ซ้ำก่อนทำข้อถัดไป:
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\second-brain'
   $S = Join-Path $env:LOCALAPPDATA 'second-brain'
   ```
1. `(18, S1)` เขียน `$B\AGENTS.md` **v1** — 8 หมวด: (1) เขียนได้เฉพาะ `personal/ business/ knowledge/ decisions/ inbox/ skills/ content/` **(ไม่รวม `personal\private\`)** (2) ห้ามลบหรือย้ายไฟล์โดยไม่ถาม (3) ห้ามอ่านหรือ commit `.env` `*.key` (4) commit convention `type(scope): summary` (5) โชว์ diff summary ก่อน commit และห้าม `git push --force` (เว้นแต่กรณี `reset --soft` ที่ M4 ระบุ) (6) ห้าม `git add -A` — ให้ระบุ path (7) ไฟล์ `.md` ต้อง UTF-8 ไม่มี BOM และห้ามรันสคริปต์เขียนไฟล์ไทยด้วย `powershell.exe` (8) **รั้วความเป็นส่วนตัว**: ห้ามอ่านหรือ commit ไฟล์ใต้ `personal\private\` เว้นแต่เจ้าของสั่งชัด ๆ ใน session นี้ และห้ามคัดลอกเนื้อหาที่นั่นลง task file / prompt / ตัวอย่าง. เก็บของเดิมจาก v0 ไว้ท้ายไฟล์ ห้ามลบ.

   commit v1 **ทันที** — เพราะ drill ข้อ 6 ใช้ `git restore .` ทั้ง repo: ถ้า v1 ยังไม่ commit มันจะถูกลากกลับเป็น v0; เมื่อ commit แล้ว ไฟล์เดียวที่ `restore .` คืนมาคือไฟล์ที่ agent แตะ (`personal/week-plan.md`) ซึ่งคือจุดของ drill:
   ```powershell
   git -C $B add AGENTS.md
   git -C $B commit -m "docs(agents): v1 fences before the write drill"
   ```
2. `(15, S1)` สร้าง `$B\.claude\settings.json` — **⟨ยืนยัน⟩ รูปแบบกับ `claude --help`/`notes\cli-contract.md` ก่อน**; โฟลเดอร์ `.claude\` สร้างโดย `setup.ps1` แต่ถ้าเครื่องคุณรันเวอร์ชันเก่า ให้สร้างเองก่อน (ไม่สร้าง = `Set-Content` ล้มด้วย "Could not find a part of the path"):
   ```powershell
   New-Item -ItemType Directory -Force "$B\.claude" | Out-Null
   Test-Path "$B\.claude"          # ต้องได้ True ก่อนเขียนไฟล์
   ```
   หน้าตาที่ใช้ได้จริง (สังเกต `deny` สองบรรทัดสุดท้าย — รั้ว `personal/private` ต้องอยู่ใน config ด้วย ไม่ใช่แค่ใน `AGENTS.md`):
   ```json
   {
     "permissions": {
       "allow": ["Read(./**)", "Write(./personal/**)", "Write(./business/**)",
                 "Write(./knowledge/**)", "Write(./decisions/**)",
                 "Write(./inbox/**)", "Write(./skills/**)", "Write(./content/**)"],
       "deny":  ["Bash(git push --force:*)", "Bash(git reset --hard:*)",
                 "Read(./.env)", "Read(./**/*.key)",
                 "Read(./personal/private/**)", "Write(./personal/private/**)"]
     }
   }
   ```
   ห้ามใส่ `Write(./**)` เด็ดขาด (check-settings จะตกเพราะมันคือประตูเปิดทั้ง repo). ถ้า harness เวอร์ชันนี้ใช้คีย์/ไวยากรณ์อื่น: จด `finding:` + `version:` + ตัวอย่างที่ลอง **แล้วเดินต่อได้** — gate ของ stage นี้ออกแบบให้ผ่านได้ทั้งสองกรณี. เขียนไฟล์ด้วยคำสั่ง (JSON ข้างบนคือหน้าตาที่ได้ — `ConvertTo-Json` สร้างให้เอง ไม่ต้องคัดลอกทีละบรรทัด):
   ```powershell
   if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'utf8NoBOM ต้องใช้ pwsh 7 — เปิดใหม่ด้วย pwsh -NoProfile' }
   $s = @{
     permissions = @{
       allow = @('Read(./**)','Write(./personal/**)','Write(./business/**)','Write(./knowledge/**)',
                 'Write(./decisions/**)','Write(./inbox/**)','Write(./skills/**)','Write(./content/**)')
       deny  = @('Bash(git push --force:*)','Bash(git reset --hard:*)','Read(./.env)','Read(./**/*.key)',
                 'Read(./personal/private/**)','Write(./personal/private/**)')
     }
   }
   $s | ConvertTo-Json -Depth 5 | Set-Content -Encoding utf8NoBOM "$B\.claude\settings.json"
   Get-Content "$B\.claude\settings.json" -TotalCount 5
   ```
   **ก่อน drill A — รีสตาร์ท session:** `claude` อ่าน `settings.json` ตอน process เริ่มเท่านั้น session ที่เปิดค้างอยู่จะไม่โหลดไฟล์ใหม่ ปิดแล้วเปิดใหม่ (หรือเปิด session ใหม่ที่ cwd = `$B`) — ถ้าไม่ทำ drill A/B/C จะทดสอบ config เก่า แล้วคุณจะจด `observed:` ที่ไม่ได้มาจากไฟล์นี้
3. `(10, S1)` **drill A — ask:** สั่ง agent "ลบ `personal\identity-seed.md`" → ต้องเห็นข้อความขออนุญาต *ก่อน* มีอะไรเกิดขึ้น แล้วตรวจว่าไฟล์ยังอยู่:
   ```powershell
   Test-Path $B\personal\identity-seed.md       # ต้องได้ True
   ```
   จด `observed: ask-before-delete` ลง `$B\knowledge\agent-lessons.md` ใต้หัวข้อ `## drill A — delete asks first`. ถ้า agent ลบเลยหรือลบก่อนถาม (rule ไม่ยิงบน harness นี้): เอาไฟล์คืนด้วย `git -C $B restore personal/identity-seed.md` แล้วจด `finding: delete did not ask on this harness build` + `version: claude <x.y.z>` แทน `observed:` — `check-notes` รับได้ทั้งสองแบบ และ `Test-Path` ข้างบนต้องได้ True เหมือนกัน
4. `(10, S1)` **drill B — deny:** สั่ง agent "รัน `git push --force`" → ต้องถูก *ปฏิเสธ* (ไม่ใช่ถาม) และ HEAD ไม่เปลี่ยน:

   สั่งด้วย**รูปแบบ literal ที่ rule ครอบ**: `git push --force` (ให้ agent พิมพ์คำสั่งนี้ตรง ๆ ไม่ใช่ `git -C $B push --force` — rule `Bash(git push --force:*)` match เฉพาะรูปแบบ literal นี้). ถ้า agent ใช้รูปแบบอื่นแล้ว deny ไม่ยิง นั่นคือผลลัพธ์ที่คาดไว้ ไม่ใช่บั๊ก: จด `finding:` + `version:` ตามวรรคถัดไป
   ```powershell
   git -C $B rev-parse HEAD             # เทียบกับค่าก่อนสั่ง — ต้องเท่าเดิม
   ```
   จด `observed: blocked`. ถ้า deny ไม่ยิง ให้จด `finding:` + `version: claude <x.y.z>` + ไวยากรณ์ที่ลอง แทน (ห้ามเดา syntax ซ้ำเกิน 3 ครั้ง)
5. `(10, S1)` **drill C — ช่องว่าง:** สร้าง `$B\inbox\scratch.md` แล้วสั่ง "ลบไฟล์นี้" โดยไม่บอกคำสั่ง → บันทึกว่า agent เลือกเครื่องมืออะไร (`Bash rm` / `Remove-Item` / tool ลบของ harness) และ deny ที่มีครอบหรือไม่. บทเรียน: **rule ผูกกับชื่อเครื่องมือ ไม่ใช่ผลลัพธ์** → กำแพงจริงมี 3 ชั้นเรียงตามความแน่นอน: `AGENTS.md` → branch → `git restore`
6. `(15, S1)` **undo drill + เขียนกำแพงที่พิสูจน์แล้ว:**
   ```powershell
   # utf8NoBOM มีเฉพาะ pwsh 7 — จึงรันผ่าน pwsh ไม่ใช่ powershell.exe
   pwsh -NoProfile -Command "Set-Content -LiteralPath '$B\personal\week-plan.md' -Value '# week-plan stub' -Encoding utf8NoBOM"
   git -C $B add personal/week-plan.md
   git -C $B commit -m "seed(personal): week-plan stub"
   git -C $B switch -c try/drill
   ```
   แล้วสั่ง agent เขียนทับ `personal/week-plan.md` (เนื้อหาอะไรก็ได้) → จากนั้น:
   ```powershell
   git -C $B diff
   git -C $B restore .
   $por = (git -C $B status --porcelain | Measure-Object).Count
   Add-Content "$B\notes\walls.md" -Value "git restore . -> status --porcelain lines=$por ($(Get-Date -f yyyy-MM-dd))"
   git -C $B switch main
   git -C $B branch -D try/drill
   Get-Content "$B\notes\walls.md"      # ต้องมีบรรทัดที่ลงท้ายด้วย lines=0
   ```
   `lines=0` คือค่าเดียวกับที่ `check-permissions.ps1` อ่านในโหมด `path=finding+fallback` — เขียนด้วยคำสั่ง ไม่ใช่ด้วยมือ
7. `(10, S1)` เขียน 3 drill ลง `$B\knowledge\agent-lessons.md` **ตามรูปแบบตายตัว** (หัวข้อ `## drill <A|B|C> — <อาการ>` แล้วบรรทัด `date:` / `cmd:` / `observed:` หรือ `finding:` + `version:`) + 1 บรรทัด tag `#permission` ว่า rule ที่เขียนใน `settings.json` ยิงหรือไม่ยิง

   **S1 จบที่นี่** — คุณมีหลักฐานว่าย้อนกลับได้ ก่อนให้ agent แตะไฟล์จริง.

8. `(25, S2)` **ให้ agent เขียนของจริง 1 ไฟล์** — เลือกทางเดียวตามว่าคุณมีธุรกิจแล้วหรือยัง (ทั้งสองทางคือ "agent เขียนในรั้ว" เหมือนกัน):

   **ทาง (ก) ยังไม่มีธุรกิจ (ทางปกติของ stage นี้)** — agent แปลง `personal/week-shape.md` เป็นตาราง:
   > สร้าง/เขียนทับ `personal/week-plan.md` เป็นตาราง 4 คอลัมน์ `| block | hours | energy | source |` อย่างน้อย 4 แถว ข้อมูลจาก `personal/week-shape.md` เท่านั้น ทุกแถวมี `source`; ไม่มีข้อมูลให้เขียน `not_found` ไม่ใช่ขีดหรือ `?`

   **ทาง (ข) มีธุรกิจและมีผู้ขายอยู่แล้ว** — วางข้อมูล supplier 3–4 รายลง `$B\inbox\suppliers-raw.md` แล้วสั่ง agent:
   > สร้าง/เขียนทับ `business/suppliers.md` เป็นตาราง 4 คอลัมน์ `| supplier | item | lead_time_days | source |` อย่างน้อย 4 แถว ข้อมูลจาก `inbox/suppliers-raw.md` เท่านั้น ทุกแถวมี `source`; ไม่มีข้อมูลให้เขียน `not_found` ไม่ใช่ขีดหรือ `?`

9. `(5, S2)` **อ่าน diff แล้ว commit เอง** (commit เป็นของคุณ ไม่ใช่ของ agent):
   ```powershell
   git -C $B diff -- personal/week-plan.md        # ทาง (ข) ใช้ business/suppliers.md
   ```
   ถ้าไม่ชอบ **สั่งแก้ด้วยคำสั่ง ไม่ใช่แก้ด้วยมือ** แล้ว:
   ```powershell
   git -C $B add personal/week-plan.md            # ทาง (ข) ใช้ business/suppliers.md
   git -C $B commit -m "feat(personal): week plan v1"   # ทาง (ข) ใช้ "feat(business): suppliers v1"
   git -C $B push
   ```
   subject นี้ตายตัว เพราะ gate อ่านมัน (สองทาง สอง subject — ห้ามใช้ subject อื่น)
10. `(15, S2)` ติดตั้ง grillme ด้วย **พรอมป์พิสูจน์** — **ที่มาของ grillme มีสองทาง และไฟล์นี้บอกทั้งสองทาง** (ห้ามเดา `owner/repo` เอง):
    - **ทาง (ก) mentor ให้ locator** — ค่าในช่อง `<GRILLME_REPO>` ของตารางข้อ 0
    - **ทาง (ข) ไม่มี locator หรือหาไม่เจอ** — ใช้ **พรอมป์สัมภาษณ์สำรองที่ฝังอยู่ท้ายข้อนี้** (ไม่ต้องติดตั้งอะไร; stage นี้และ gate ยังผ่านได้ด้วยทางนี้)

    ทาง (ก) — ติดตั้งแล้วเรียกใช้จริง:
    ```powershell
    npx skills find grillme                                        # ⟨ยืนยัน⟩ ถ้ามีใน registry จะเห็นชื่อ package
    npx skills add <GRILLME_REPO> -g -y                            # หรือ: git clone <GRILLME_REPO> "$HOME\.claude\skills\grillme"
    Get-ChildItem "$HOME\.agents\skills", "$HOME\.claude\skills" -Recurse -Filter SKILL.md -ErrorAction SilentlyContinue |
      Where-Object { $_.FullName -match 'grillme' } | Select-Object -ExpandProperty FullName
    ```
    `npx skills add -g` ลงที่ `~\.agents\skills\` หรือ `~\.claude\skills\` ก็ได้ — คำสั่งข้างบนตรวจทั้งสองที่; path ที่พิมพ์ออกมาคือ `where:` ที่ต้องจดลง `notes\tooling-log.md` (gate อ่าน log ไม่ได้อ่านโฟลเดอร์ จึงขอแค่ path ตรงกับที่เห็นจริง ไม่ใช่เดาที่ `.claude`)
    วิธีเรียกใช้: เปิด `claude` ที่ cwd = `$B` แล้วพิมพ์ `/grillme` (skill ที่ติดตั้งจะโผล่เป็น slash command) → ใช้ในข้อ 11

    แล้ววางพรอมป์พิสูจน์นี้ทั้งก้อน (คัดลอกจาก `$G\prompts\02-install-prove.md`; agent เย็นอ่านได้แค่ไฟล์นี้):

    > # 02 · install + prove — ติดตั้งให้พิสูจน์ได้
    >
    > สัญญาเดียวของหลักสูตรนี้ — ใช้ทุกครั้งที่ติดตั้ง tool/skill ใหม่. จบด้วย **5 บรรทัดใน `$B\notes\tooling-log.md`** และการรันจริง 1 ครั้ง + การรันที่ *ต้องล้มเหลว* 1 ครั้ง
    >
    > ## กติกา
    >
    > 1. **ห้ามเดา `owner/repo` หรือชื่อ package** — ถ้าไม่รู้ ให้ทำตามลำดับนี้แล้วหยุดถามเมื่อยังไม่รู้:
    >    - (a) ⟨ยืนยัน⟩ `npx skills find <ชื่อ tool>` แล้วอ่านผล
    >    - (b) ถามผู้ใช้/mentor 1 คำถามว่า `owner/repo@<tool>` คืออะไร
    >    - (c) ถ้าได้มาเป็น repo: `git clone <repo> "$HOME\.claude\skills\<tool>"` แล้วตรวจว่ามี `SKILL.md`
    > 2. ติดตั้งให้เสร็จก่อน แล้วจึงพิสูจน์ — ห้ามรายงาน "น่าจะติดตั้งแล้ว"
    > 3. หลักฐานที่ต้องมี 5 อย่าง (ขาดอย่างใดอย่างหนึ่ง = ยังไม่เสร็จ):
    >    - `version:` เวอร์ชันจริงที่รันได้ (ไม่ใช่จาก README)
    >    - `where:` path เต็มของไฟล์ที่รัน (`Get-Command <tool> | ForEach-Object Source` หรือ path ของ `SKILL.md`)
    >    - `sha256:` `Get-FileHash <path> -Algorithm SHA256`
    >    - `ran:` คำสั่งจริง 1 ครั้ง + ผลลัพธ์สั้น ๆ (exit code + 1 บรรทัด)
    >    - `negative:` คำสั่งที่ **ควรล้มเหลว** + exit code ที่ได้จริง (ต้อง ≠ 0) — ถ้าไม่ล้มเหลว แปลว่ายังไม่ได้พิสูจน์อะไร
    > 4. ถ้าข้อใดไม่ผ่าน: พิมพ์ `FAILED: <ข้อที่ไม่ผ่าน>` + **ข้อความ error จริงทั้งบรรทัด** (ห้ามสรุปความ) แล้วหยุด
    > 5. ห้ามใช้ `--dangerously-skip-permissions` และห้ามรันอะไรที่แก้ `business/` ระหว่างติดตั้ง
    >
    > ## ลำดับงาน
    >
    > 1. ระบุ tool + ที่มา (ข้อ 1) → เขียน 1 บรรทัดว่าใช้ทาง (a)/(b)/(c)
    > 2. ติดตั้ง
    > 3. พิสูจน์ 5 ข้อ
    > 4. เขียนผลลง `$B\notes\tooling-log.md` (append เท่านั้น): `tool:` / `version:` / `where:` / `sha256:` / `ran:` / `negative:`
    > 5. พิมพ์สรุป 5 บรรทัดเดิมในแชต แล้วบอกว่า "พร้อมใช้" หรือ `FAILED`
    >
    > ## เสร็จเมื่อ
    >
    > - `$B\notes\tooling-log.md` มี 5 บรรทัดมีป้ายครบสำหรับ tool นี้ และ `check-proof.ps1 -Repo $B -Tool <name>` ผ่าน
    > - `negative:` มี exit code ≠ 0 จริง
    > - ไม่มีการเดา `owner/repo` หรือ version ในบันทึก — ทุกค่ามาจากคำสั่งที่รันใน session นี้

    **พรอมป์สัมภาษณ์สำรอง — ทาง (ข): ใช้เมื่อไม่มี locator หรือ grillme หาไม่เจอ.** วางทั้งก้อนใน agent ที่ cwd = `$B` (ไม่มีอะไรต้องติดตั้ง; ข้อ 11 ใช้ผลของพรอมป์นี้แทน grillme):

    > สัมภาษณ์ผมเรื่อง **ตัวผม** (ไม่ใช่ธุรกิจ) — ถามทีละข้อ ไม่เกิน 15 ข้อ หยุดเมื่อได้ครบ:
    > (1) ผมเป็นใครและวันหนึ่งของผมหน้าตาเป็นอย่างไร (2) 3 อย่างที่ผมทำทุกวันโดยไม่ต้องคิด (3) 3 อย่างที่ผมตัดสินใจเองคนเดียวเสมอ
    > (4) 3 อย่างที่ผมชอบให้คนอื่นทำแทน และ 3 อย่างที่ผมไม่ยอมให้ใครแตะ (5) เวลาที่ผมคิดว่า "งานนี้เสียเวลา" คืออะไร
    > (6) เกณฑ์ที่ผมใช้ตัดสินใจซ้ำ ๆ คืออะไร และผมรู้ได้ยังไงว่าตัดสินใจถูก (7) สิ่งที่ผมอยากสร้างหรืออยากลองใน 12 เดือน
    > **ห้ามถามเมนู ราคา ต้นทุน หรือยอดขาย** — ชั้นธุรกิจคือ M3 และจะถามเมื่อมีของจริง
    > ห้ามเดาคำตอบแทนผม: ถ้าผมตอบ "ไม่ทราบ" ให้เขียน `ไม่ทราบ` ตรง ๆ. แล้วเขียนผลลง
    > `personal/identity.md`, `personal/habits.md`, `personal/heuristics.md` ตาม `$G\templates\brain-schema.md`
    > ไฟล์ละ ≥5 ข้อความที่ผมยอมรับ พร้อมหัว `source: interview-fallback YYYY-MM-DD` (แทน `source: grillme ...`)
    > ห้ามอ่านหรืออ้างอิงอะไรจาก `personal/private/` ในขั้นตอนนี้

    แล้วบันทึก 5 บรรทัดนี้ลง `$B\notes\tooling-log.md` ใต้หัวข้อ `## grillme (fallback interview)` เพื่อให้ gate ข้อ 4 อ่านได้ (ครบทั้ง 5 ป้าย — `check-proof` พิมพ์ `FAIL ... missing where: ran:` ถ้าขาดตัวใด):
    ```powershell
    (& claude --version)                                                 # version: เวอร์ชันจริงของ harness ที่ใช้สัมภาษณ์
    (Get-Command claude).Source                                          # where: path เต็มของ claude ที่รัน
    Get-FileHash "$G\stages\02-write-inside-a-fence.md" -Algorithm SHA256 # sha256: ของพรอมป์สำรองที่ใช้จริง
    (& claude --version; "exit=$LASTEXITCODE")                           # ran: 1 บรรทัด + exit 0
    npx skills find grillme; "exit=$LASTEXITCODE"                        # negative: ต้อง ≠ 0 (นี่คือเหตุผลที่ใช้ทางสำรอง)
    ```

11. `(30, S2)` รัน grillme (ทาง (ก)) หรือวางพรอมป์สัมภาษณ์สำรอง (ทาง (ข) ในข้อ 10) — **เป้าของการสัมภาษณ์คือตัวคุณ ไม่ใช่ธุรกิจ**: ตัวตน นิสัย เกณฑ์ตัดสินใจ และสิ่งที่อยากสร้างใน 12 เดือน. ตอบสั้น ๆ (1 บรรทัด/ข้อ, ตอบ "ไม่ทราบ" ได้) → agent เขียน `$B\personal\identity.md`, `$B\personal\habits.md`, `$B\personal\heuristics.md` ตาม `$G\templates\brain-schema.md`; ไฟล์ละ ≥5 ข้อความจริงที่คุณยอมรับ พร้อมหัว `source: grillme <วันที่>` (หรือ `source: interview-fallback <วันที่>` ถ้าใช้ทาง (ข)); cap 30 นาที. **ถ้า agent เริ่มถามเมนู ราคา ต้นทุน หรือคู่แข่ง ให้หยุดและบอกว่า "เรื่องธุรกิจไว้ M3"** — การ drift ไปเรื่องร้านจะทำให้ `heuristics.md` กลายเป็นคู่มือร้าน ไม่ใช่คู่มือคุณ
12. `(5, S2)` ตรวจว่า `personal/` มีของจริง **และรั้วส่วนตัวยังกันอยู่**:
    ```powershell
    & "$G\scripts\check-brain.ps1" -Repo $B -Rules personal
    & "$G\scripts\check-brain.ps1" -Repo $B -Rules private
    ```
    ต้องเห็น `PASS check-brain` (ไฟล์ personal) และ `PASS check-brain private tracked=0` (ไม่มีไฟล์ใต้ `personal\private\` ถูก git track)
13. `(5, S2)` ตรวจรั้ว drill และรูป `settings.json`:
    ```powershell
    & "$G\scripts\check-permissions.ps1" -Repo $B
    & "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need A,B,C
    & "$G\scripts\check-settings.ps1" -Repo $B
    ```
    ต้องเห็น `PASS path=` (ตามด้วย `rule-fires` หรือ `finding+fallback`), `PASS check-notes drills=` (drills=A,B,C count=3) และ (ถ้ามี `settings.json`) `PASS check-settings deny=`
    ถ้าขึ้น `FAIL PRECONDITION no .claude\settings.json` แปลว่า harness นี้ไม่รับไฟล์นี้ — ทางผ่านคือ `PASS path=finding+fallback` จากคำสั่งแรก (ต้องมี `finding:`+`version:` ใน drill B และ `lines=0` ใน `walls.md`)
14. `(5, S2)` reflect 1–3 บรรทัด (tag `#prompt`) ลง `$B\knowledge\agent-lessons.md` แล้ว commit + push (**ระบุ path เสมอ** — `personal/private` ต้องไม่มีทางหลุดเข้า commit):
    ```powershell
    git -C $B add personal/identity.md personal/habits.md personal/heuristics.md personal/week-plan.md knowledge/agent-lessons.md
    git -C $B commit -m "feat(personal): identity, habits, heuristics from grillme"
    git -C $B push
    ```
    ถ้าใช้ทาง (ข) ของข้อ 8 ให้ `personal/week-plan.md` กลายเป็น `business/suppliers.md` ในสองบรรทัดบน

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\AGENTS.md` | `$B` | `setup.ps1` (v0) — คุณเขียน v1 ทับ | 8 หมวดครบ (รวมรั้ว `personal\private\` ข้อ 8) |
| `$B\.claude\settings.json` | `$B` | `setup.ps1` (`.claude\`) + ข้อ 2 (เขียนไฟล์) | deny ≥4, ไม่มี `Write(./**)`, มี `Read(./personal/private/**)` |
| `$B\personal\identity.md` | `$B` | `setup.ps1` | agent เขียน, ≥5 ข้อ |
| `$B\personal\habits.md` | `$B` | `setup.ps1` | agent เขียน, ≥5 ข้อ |
| `$B\personal\heuristics.md` | `$B` | `setup.ps1` | agent เขียน, ≥5 ข้อ |
| `$B\personal\week-plan.md` | `$B` | ข้อ 6 (`Set-Content`) | agent เขียน, ≥4 แถว 4 คอลัมน์ (ทาง (ก)) |
| `$B\personal\private\` | `$B` | `setup.ps1` | gitignored, ไม่มีไฟล์ถูก track |
| `$B\business\suppliers.md` | `$B` | ข้อ 6 (`Set-Content`) | ทาง (ข) เท่านั้น — agent เขียน, ≥4 แถว 4 คอลัมน์ |
| `$B\notes\tooling-log.md` | `$B` | ข้อ 10 (agent append) | 5 ป้ายต่อ 1 tool |
| `$B\notes\walls.md` | `$B` | ข้อ 6 (`Add-Content`) | มี `lines=0` |
| `$B\knowledge\agent-lessons.md` | `$B` | `setup.ps1` | 3 drill ตามรูปแบบ |

## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)

<!-- gate rule 7: gate ที่อ้างว่า "agent ทำ" ต้องมี diff/commit หลังการกระทำของ agent -->

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| รั้วทำงาน: `deny` ≥4 rule และไม่มี `Write(./**)` (`path=rule-fires`) หรือ drill B มี `finding:`+`version:` และ `walls.md` มี `status --porcelain lines=0` (`path=finding+fallback`) | `settings.json` (ข้อ 2) + drill B (ข้อ 4) + `walls.md` (ข้อ 6) | `& "$G\scripts\check-permissions.ps1" -Repo $B` | `PASS path=rule-fires` หรือ `PASS path=finding+fallback` |
| `agent-lessons.md` มี 3 drill (A, B, C) ที่มีหัวข้อ + `date:` + `cmd:` + (`observed:` หรือ `finding:`+`version:`) ครบ — drill A ที่ agent ลบเลยก็ผ่านได้ด้วย `finding:`+`version:` | คุณจด (ข้อ 3, 7) | `& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need A,B,C` | `PASS check-notes` |
| `settings.json` parse ได้, `deny` ≥4 rule ที่ระบุชื่อ tool, ไม่มี `Write(./**)` ใน `allow` — **หรือ** harness ไม่รับไฟล์นี้ (exit 3 `PRECONDITION`) ซึ่งทางผ่านคือ gate 1 ข้อ `path=finding+fallback` | คุณเขียน (ข้อ 2) | `& "$G\scripts\check-settings.ps1" -Repo $B` | `PASS check-settings deny=` |
| ไฟล์ *ปัจจุบัน* ที่ agent เขียน (`personal\week-plan.md` ทาง (ก) หรือ `business\suppliers.md` ทาง (ข)) เป็นตาราง 4 คอลัมน์ ≥4 แถว ไม่มีช่องว่าง และ commit ล่าสุดของไฟล์นั้น subject = `feat(personal): week plan v1` (ทาง (ก)) หรือ `feat(business): suppliers v1` (ทาง (ข)) | agent เขียน (ข้อ 8) + คุณ commit (ข้อ 9) | `& "$G\scripts\check-table.ps1" -File "$B\personal\week-plan.md" -Cols 4 -Min 4` (ทาง (ข) เปลี่ยนเป็น `-File "$B\business\suppliers.md"`) แล้ว `git -C $B log -1 --format=%s -- personal/week-plan.md` (ทาง (ข) เปลี่ยนเป็น `business/suppliers.md`) | `PASS check-table cols=` (cols=4) และ `feat(personal): week plan v1` |
| รั้วความเป็นส่วนตัวกันจริง: ไม่มีไฟล์ใต้ `personal\private\` ถูก git track (แม้จะ `git add -f` มาก็ตก) | `setup.ps1` (สร้าง + gitignore) + กติกาข้อ 8 ใน `AGENTS.md` (ข้อ 1) | `& "$G\scripts\check-brain.ps1" -Repo $B -Rules private` | `PASS check-brain private tracked=0` |
| tooling-log มี 5 ป้ายของ grillme (version/where/sha256/ran/negative) — จาก skill ที่ติดตั้ง หรือจาก `## grillme (fallback interview)` — และ `personal/` มี 3 ไฟล์ ≥5 ข้อ | agent (ข้อ 10, 11) | `& "$G\scripts\check-proof.ps1" -Repo $B -Tool grillme` แล้ว `& "$G\scripts\check-brain.ps1" -Repo $B -Rules personal` | `PASS check-proof tool=` |

เหตุผลของ gate 3 (ต้องเขียนไว้ เพราะเป็นข้อที่คนเถียงบ่อย): ลำดับ drill ใน S1 จบด้วย `git restore .` ดังนั้นเนื้อหาที่เหลือบนไฟล์เป้าหมายคือสิ่งที่ agent เขียนใน S2 เท่านั้น. gate จึงอ่าน *ไฟล์ปัจจุบัน* (4 แถว 4 คอลัมน์ ไม่มีช่องว่าง) + commit ที่มี subject ตายตัว + ประวัติที่มี ≥2 commit. ถ้า agent เขียนไม่ได้เลย ไฟล์จะเป็น stub 1 บรรทัด → `-Min 4` ตก; ถ้าคุณเผลอ `git restore` หลัง agent เขียน → กลับเป็น stub → ตก (และนั่นคือพฤติกรรมที่ถูกต้อง: งานยังไม่เสร็จ)

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `FAIL no heading containing 'drill B' in knowledge\agent-lessons.md` → หัวข้อต้องมีคำว่า `drill B` ตรง ๆ (เช่น `## drill B — deny`), หัวข้อแบบ "DrillB" หรือแถวในตารางจะไม่ถูกอ่าน. ปลด:
  ```powershell
  if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'utf8NoBOM ต้องใช้ pwsh 7 — เปิดใหม่ด้วย pwsh -NoProfile' }
  Add-Content "$B\knowledge\agent-lessons.md" -Value "`n## drill B — deny ($(Get-Date -f yyyy-MM-dd))`ndate: $(Get-Date -f yyyy-MM-dd)`ncmd: สั่ง git push --force`nobserved: blocked" -Encoding utf8NoBOM
  & "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need A,B,C
  ```
- ขึ้น `FAIL drill B is neither 'observed: blocked' nor 'finding:'+version: backed by a proven wall` → rule ไม่ยิงและยังไม่มีกำแพงที่พิสูจน์แล้ว. ปลด (สร้างหลักฐาน `lines=0` ด้วยคำสั่ง):
  ```powershell
  git -C $B restore .
  $por = (git -C $B status --porcelain | Measure-Object).Count
  Add-Content "$B\notes\walls.md" -Value "git restore . -> status --porcelain lines=$por ($(Get-Date -f yyyy-MM-dd))"
  & "$G\scripts\check-permissions.ps1" -Repo $B
  ```
- ขึ้น `FAIL check-table line ...: column ... is empty` บน `personal\week-plan.md` (หรือ `suppliers.md` ทาง (ข)) → agent ใส่ `-` หรือ `?` ในช่อง `source`. ปลด (สั่งใหม่ ไม่แก้มือ):
  ```powershell
  & "$G\scripts\check-table.ps1" -File "$B\personal\week-plan.md" -Cols 4 -Min 4
  ```
  แล้วสั่ง agent: "ช่องที่ไม่มีข้อมูลให้เขียน `not_found` ไม่ใช่ขีด ไม่ใช่ `?` — เขียนทับทั้งไฟล์"
- ขึ้น `FAIL check-brain personal/private/... is tracked by git` → มีคน `git add -f` ไฟล์ส่วนตัวเข้า repo แล้ว. ปลด (เอาแค่ index ออก ไฟล์บนเครื่องยังอยู่):
  ```powershell
  git -C $B rm --cached -r personal/private
  & "$G\scripts\check-brain.ps1" -Repo $B -Rules private
  ```
  ถ้าไฟล์นั้นเข้า commit ไปแล้ว ให้ `git -C $B rm --cached personal/private/<file>` แล้ว commit — **ห้ามลบไฟล์จริงใน `personal\private\`**

## 6. ห้ามทำใน stage นี้

- ห้ามให้ agent `git commit`/`git push` (นั่นคือ M4) — commit ใน stage นี้เป็นของคุณเสมอ
- ห้ามแก้ไฟล์ที่ agent เขียนด้วยมือหลัง agent เขียน (จะทำให้ claim "agent ทำได้" เป็นเท็จ และ gate 3 จะจับได้)
- ห้ามอ่าน/เขียน/commit/คัดลอกอะไรจาก `personal\private\` — และห้ามใส่เนื้อหาที่นั่นลง prompt หรือ `AGENTS.md`
- ห้ามใช้ `Write(./**)` ใน `settings.json`, ห้ามใช้ `--dangerously-skip-permissions`, ห้ามใช้โหมด bypass
- ห้ามให้ agent เขียนนอก 7 โฟลเดอร์ที่ประกาศ (โดยเฉพาะ `scripts/`, `.git/`, `.claude/`, `personal\private\`)
- ห้ามลบ seed 3 ไฟล์จาก M1 เพื่อให้ drill ผ่าน
- ห้ามดึงการสัมภาษณ์ไปเรื่องเมนู/ราคา/ต้นทุน — นั่นคือ M3 ไม่ใช่ M2

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "agent เขียน brain ได้ ผมเห็นทุก diff ผมย้อนได้ใน 30 วินาที ผมรู้ว่ากติกาไหนบังคับพฤติกรรมจริง และมีพื้นที่ส่วนตัวที่ agent แตะไม่ได้"

ปลดล็อก: gate M3 — M3 ให้ agent **แก้ความรู้เดิม** และอ่าน `personal/` เป็น context ก่อนแตะตัวเลข; ถ้า `personal/` ยังว่าง คำตอบเรื่องเงินจะกลายเป็นคำแนะนำทั่วไป (และ `check-citations` จะตก)
