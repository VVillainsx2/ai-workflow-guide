---
stage: 6
title: ปล่อยให้ทำงานเองตอนไม่มีคนเฝ้า
boundary: agent รันตามเวลาโดยไม่มีคนดู
prereq: [m1, m2, m3, m4, m5]
time_h: 4.5
sessions: [80, 95, 95]
payoff_at: S3
artifact: inbox/weekly-<stamp>.md + inbox/weekly-log-<stamp>.md + $S/runs.jsonl + $S/schedule.json
---

# M6 · ปล่อยให้ทำงานเองตอนไม่มีคนเฝ้า

<!--
โครงเดียวกับทุก stage (design §2.1) — หัวข้อครบทั้ง 8 ข้อ
ไฟล์นี้อ่านรู้เรื่องคนเดียว: prompt ที่ automation ใช้ถูกฝังไว้ในข้อ 2 แล้ว ไม่ต้องเปิดไฟล์อื่น
-->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
& "$G\scripts\check-skill.ps1" -Repo $B -Path skills\cafe-copywriter\SKILL.md
# สิทธิ์สร้าง scheduled task: ลงทะเบียนแล้วถอนทิ้งทันที (ไม่ตั้งเวลา ไม่ทิ้งร่องรอย)
$probe = New-ScheduledTaskAction -Execute (Get-Command pwsh).Source -Argument '-NoProfile -Command exit 0'
Register-ScheduledTask -TaskName cafe-preflight -Action $probe `
  -Trigger (New-ScheduledTaskTrigger -Once -At (Get-Date).AddMinutes(10)) -Force | Out-Null
Unregister-ScheduledTask -TaskName cafe-preflight -Confirm:$false
# ถ้าเคยลงทะเบียน loop แล้ว (กลับมาทำซ้ำ หรือเข้ามาจาก M8): schedule.json ต้องมี — gate ข้อ 7 และ M8 gate 1 อ่านไฟล์นี้
if (Get-ScheduledTask -TaskName cafe-weekly -ErrorAction SilentlyContinue) { Test-Path "$S\schedule.json" }
& "$G\scripts\check-remote.ps1" -Repo $B
```

ต้องเห็นบรรทัดสุดท้าย `PASS upstream=` (คือ `upstream=origin/main`) — ไม่ใช่แค่ exit 0 (design §2.2 ข้อ 10);
และ preflight ต้องไม่ error (นั่นคือสิทธิ์ `Register-ScheduledTask` ของบัญชีนี้) — บรรทัด `Test-Path` ต้องเป็น `True` เมื่อ task มีอยู่แล้ว

- สภาพที่ต้องมี: M5 ผ่าน (skill + `check-copy` เขียว 3 ไฟล์); `$B\inbox\weekly-*.md` ยังไม่มีหรือมีก็ได้;
  `claude` อยู่บน PATH และ `$S\claude-path.txt` ถ้ามีต้องชี้ path ที่มีจริง; `$B\AGENTS.md` เป็น v1;
  สิทธิ์สร้าง/ลบ scheduled task ในบัญชีนี้ (พิสูจน์ด้วย preflight ข้างบน); ถ้า task `cafe-weekly` มีอยู่แล้ว `$S\schedule.json` ต้องมีจริง
- ถ้าไม่ครบ: กลับไป M5 ข้อ 8 (skill/สคริปต์ตรวจ) หรือ M2 (permission ที่ทดลองแล้ว) — automation จะทวีความผิดพลาดของ M5 ไม่ใช่ซ่อมมัน

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน ไม่ใช่ความรู้)

- draft 5 โพสต์เกิดเองทุกจันทร์ 08:00 โดยไม่มีใครกด
- ระบบที่แยกสี่สถานะออกจากกันได้: **ทำงาน** / **สำเร็จ** / **ไม่มีอะไรใหม่** / **ข้อมูลไม่พอ**
- ถ้ามันล้มเหลว เขารู้ภายในหนึ่งวัน และมีคำสั่งเดียวที่ปิดมันได้ทันที

## 2. ทำอะไร

0. `(2, S1)` ประกาศ 3 ตัวแปรด้านบนซ้ำในเชลล์นี้ก่อนทำข้อถัดไป
1. `(18, S1)` เลือกงานเดียวและเขียนมันเป็นประโยคเดียว: จันทร์ 08:00 → draft 5 โพสต์จาก `business/` + มุมจากรายงานคู่แข่งล่าสุด → `$B\inbox\weekly-<stamp>.md`
2. `(20, S1)` เขียน brief ที่ automation จะใช้ ลง `$G\prompts\05-weekly-content.md` — **คัดลอกก้อนนี้ทั้งก้อน** (เป็นเทมเพลต: `{{REPO}}` และ `{{OUT}}` ถูกแทนค่าตอนรัน path ของร้านจึงไม่ถูกฝังในตัวสินค้า):
   ````markdown
   ## บทบาท
   คุณคือ agent ที่ทำงานให้ร้านคาเฟ่บอร์ดเกมแห่งนี้ หนึ่งรอบต่อสัปดาห์ เขียน draft โพสต์ 3–5 อัน แล้วจบ
   ไม่ publish ไม่ commit ไม่แก้ข้อมูลร้าน

   ## อินพุต
   - `{{REPO}}/business/brand-voice.md` · `{{REPO}}/business/menu.md` · `{{REPO}}/business/promotions.md`
   - draft 2 อันล่าสุด: `{{REPO}}/inbox/weekly-*.md` (อ่านเพื่อไม่ให้ซ้ำมุม)
   - เอาต์พุต: `{{OUT}}` — เขียนไฟล์นี้ไฟล์เดียว

   ถ้าไฟล์อินพุตขาด หรือไม่มีตัวเลขที่ต้องใช้ → เขียนบรรทัดแรกของ `{{OUT}}` เป็น `NEEDS-DATA: <ต้องมีอะไร>` แล้วหยุด
   ห้ามเดาตัวเลข ห้ามใช้ความรู้นอกรีโป

   ## กติกาเหล็ก
   1. ห้าม publish/โพสต์ทุกช่องทาง — คนอ่านก่อนทุกครั้ง
   2. ห้ามแก้ `business/` หรือไฟล์ใดที่ไม่ใช่ `{{OUT}}`
   3. ห้าม git add/commit/push — ตัวห่อ commit เอง
   4. ทุกตัวเลขต้องมาจากแถวของไฟล์ใน `sources:` และเอ่ยชื่อแถวนั้นในข้อความ (เช่น `ลาเต้ร้อน 95 บาท` มาจากแถว `ลาเต้ร้อน`)
   5. เลือกเมนู/มุมที่ต่างจาก 2 draft ล่าสุด (เนื้อซ้ำ = รอบนั้นไม่ถูกนับเป็นสัปดาห์)
   6. เสียงตาม `brand-voice.md` และห้ามใช้คำในรายการคำห้ามใช้

   ## รูปแบบ {{OUT}} (เป๊ะ ๆ) — 3–5 บล็อก ขึ้นต้น `## post 1` … `## post N`
   แต่ละบล็อกมี: บรรทัด `platform: ig|line|sign` · บรรทัด `sources: business/menu.md, business/promotions.md`
   แล้ว 5 section ตามลำดับ `## hook` (1 บรรทัด) → `## body` (2–3 บรรทัด) → `## cta` (1 บรรทัด) → `## hashtags` → `## checklist`
   เพดาน: ig 2200 ตัวอักษร/5 แท็ก · line 900/3 · sign 120/0 (sign ไม่มีแฮชแท็ก)
   `## checklist` = 5 แถวตายตัว เขียนบรรทัดละแถว ปิดหัวท้ายด้วย `|` ค่าเป็น PASS เท่านั้น:
   tone / banned-words / prices / cta / length

   ## เสร็จเมื่อ
   - `{{OUT}}` มีจริง และมี `## post N` ≥3 บล็อก
   - ทุกบล็อก: platform + sources + 5 section ตามลำดับ + checklist 5 แถว PASS
   - ทุกตัวเลขชี้แถวต้นทางได้ และชื่อแถวนั้นปรากฏในข้อความ
   - ไม่แตะ `business/` · ไม่ commit · ไม่ publish
   - ถ้าข้อมูลไม่พอ: บรรทัดแรกคือ `NEEDS-DATA: ...` และไม่มีบล็อกปลอม
   ````
   แถว checklist เขียนแบบนี้เป๊ะ ๆ 5 บรรทัด: `` | tone | PASS | `` · `` | banned-words | PASS | `` · `` | prices | PASS | `` · `` | cta | PASS | `` · `` | length | PASS | ``
3. `(40, S1)` เขียน `$G\scripts\weekly-content.ps1` **เวอร์ชัน S1 = รันมือได้อย่างเดียว** (ยังไม่ต้องมี git/`runs.jsonl`):
   parameter `-Repo $B -Guide $G -Trigger manual|scheduled [-DryRun] [-TaskName cafe-weekly]`, `Push-Location $Repo` ก่อนเรียก agent,
   แทน `{{REPO}}`/`{{OUT}}`, เขียน log ที่ `$S\dryrun\` เมื่อ `-DryRun` และที่ `$B\inbox\` เมื่อรันจริง

**S1 จบตรงนี้** — ได้ draft จริง 1 ฉบับที่เกิดจากการรันมือ (ของที่ใช้ได้ ไม่ใช่การเตรียมของ)

4. `(25, S2)` เติมส่วน git + exit code + `runs.jsonl` + heartbeat ตามโค้ดเต็มใน `docs\design.md` §3.10 — หกจุดที่ "ตัวอย่างทั่วไป" พลาด:
   cwd ของ agent, prompt ที่ไม่มี path ร้าน, "ไม่มีอะไรให้ commit" ≠ สำเร็จ (exit 6), "ข้อมูลไม่พอ" ≠ draft (exit 9),
   ชื่อไฟล์ไม่ใช่ตัวชี้วัดเนื้อหา (`content_sha`), และ heartbeat ความสำเร็จแยกจาก heartbeat การรัน (state ทั้งหมดอยู่นอก repo)
5. `(25, S2)` ลงทะเบียนด้วย `Register-ScheduledTask` (**ไม่ใช่ `schtasks`** เพราะตั้ง `StartWhenAvailable` ไม่ได้ — รอบที่เครื่อง sleep จะหายถาวร)
   ต้องส่ง `-WorkingDirectory` ทั้งสอง task, ต้องเขียน `$S\schedule.json` และต้องเปิด `-WakeToRun`:
   ```powershell
   $pwshExe = (Get-Command pwsh).Source      # path จริงของ pwsh 7 — ห้าม hard-code
   $wd      = $B                              # -WorkingDirectory $wd คือ $B; ถ้าไม่ตั้ง scheduler เริ่มที่ C:\Windows\System32
   @{ days = @('Monday'); start = '08:00'; window_hours = 26 } |
     ConvertTo-Json | Set-Content "$S\schedule.json" -Encoding utf8NoBOM
   Get-Content "$S\schedule.json" -Raw        # {"days":["Monday"],"start":"08:00","window_hours":26}

   $action  = New-ScheduledTaskAction -Execute $pwshExe -WorkingDirectory $wd `
                -Argument ('-NoProfile -ExecutionPolicy Bypass -File "{0}\scripts\weekly-content.ps1" -Repo "{1}" -Guide "{0}" -Trigger scheduled' -f $G, $B)
   $trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 8:00am
   $set     = New-ScheduledTaskSettingsSet -StartWhenAvailable -WakeToRun `
                -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -MultipleInstances IgnoreNew
   Register-ScheduledTask -TaskName cafe-weekly -Action $action -Trigger $trigger -Settings $set -Force

   $wdAction  = New-ScheduledTaskAction -Execute $pwshExe -WorkingDirectory $wd `
                  -Argument ('-NoProfile -ExecutionPolicy Bypass -File "{0}\scripts\watchdog.ps1" -Repo "{1}"' -f $G, $B)
   $wdTrigger = New-ScheduledTaskTrigger -Daily -At 9:00am
   Register-ScheduledTask -TaskName cafe-watchdog -Action $wdAction -Trigger $wdTrigger -Settings $set -Force
   (Get-ScheduledTask -TaskName cafe-weekly).Actions | Select-Object Execute, WorkingDirectory
   ```

   `cafe-weekly` / `cafe-watchdog` เป็นแค่ label ของ scheduled task บนเครื่องนี้ (ไม่ผูกกับชื่อ repo) — ถ้าจะเปลี่ยนชื่อ ต้องแก้ `-TaskName` ทุกที่รวมข้อความ kill switch พร้อมกัน

   **ความปลอดภัย 3 ชั้นที่ต้องตั้งก่อนปล่อยให้มันรันเอง** (ชั้นแรกกันไม่ให้มันทำเกิน, ชั้นสองคือกติกาที่มันอ่าน, ชั้นสามคือทางถอยเมื่อสองชั้นแรกพลาด):
   - **allowedTools แคบ**: `weekly-content.ps1` เรียก agent ด้วย `--allowedTools 'Read,Write,Grep,Glob'` — **ไม่มี git และไม่มี bash**
     เพราะตัวห่อเท่านั้นที่แตะ git (`git add -- $rel` + commit message ตายตัว) automation จึงทำได้มากสุดคือเขียน draft ไฟล์เดียว
   - **รั้ว `AGENTS.md`**: agent อ่าน `$B\AGENTS.md` (v1) ทุกครั้ง — เขียนได้เฉพาะ 7 โฟลเดอร์, `business/` แก้ได้เมื่อผู้ใช้สั่งตรง ๆ,
     ห้ามลบ/ย้ายไฟล์, ห้าม `git add -A`; prompt ยังย้ำซ้ำว่า "ห้ามแก้ `business/`" (รั้วสองชั้นเพื่อกันกรณี harness อ่าน AGENTS.md ไม่ครบ)
   - **`git restore`**: ถ้ามันเขียนทับไฟล์ที่ควรอยู่เฉย ๆ ทางถอยคือ `git -C $B restore -- .` (หรือ `git -C $B restore business/`)
     แล้ว `git -C $B status --porcelain` ต้องว่าง — ชั้นนี้ทำงานได้เพราะ M2 พิสูจน์แล้วว่า `restore` คืนไฟล์ได้จริง
6. `(40, S2)` **พิสูจน์ใน session นี้ อย่ารอ 3 สัปดาห์** — ซ้อมด้วย `-DryRun` ก่อน (ไม่แตะ git ไม่แตะ `runs.jsonl` จึงไม่ทำให้รอบจริงวันเดียวกันเป็นโมฆะ) แล้วจึงรันรอบจริง:
   ```powershell
   pwsh -NoProfile -File "$G\scripts\weekly-content.ps1" -Repo $B -Guide $G -Trigger manual -DryRun; $LASTEXITCODE   # ต้อง 0
   Get-Content (Get-ChildItem "$S\dryrun\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName -TotalCount 8
   Test-Path (Get-ChildItem "$B\scratch\weekly-*.md" | Select-Object -Last 1).FullName      # ต้อง True

   Start-ScheduledTask -TaskName cafe-weekly; Start-Sleep 60
   Get-ScheduledTaskInfo -TaskName cafe-weekly        # LastRunTime / LastTaskResult / NumberOfMissedRuns

   $l = (Get-ChildItem "$B\inbox\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
   Get-Content $l -TotalCount 12                      # started: ต้องตรงกับ LastRunTime (±2 นาที)
   ```
   สองอย่างที่ต้องเข้าใจตรงนี้: (ก) `Start-ScheduledTask` รัน action ที่ลงทะเบียนไว้ จึงเขียน `trigger: scheduled` เหมือนรอบจริง —
   มันเป็นหลักฐานว่า "ผ่าน scheduler" ไม่ใช่หลักฐานว่า "ผ่านเวลา"; (ข) รอบที่รันใน session นี้ส่วนใหญ่เกิดวันธรรมดา เวลาทำงาน จึง
   **อยู่นอกหน้าต่าง `schedule.json` และไม่ถูกนับเป็นการบ้านครึ่งทางของ M8** — ต้องรอวันจันทร์จริง 3 ครั้ง.
   **กับดักวันจันทร์:** ถ้ารันรอบนี้ในวันจันทร์และอยู่ *ใน* หน้าต่าง (08:00–อังคาร 10:00) มันจะเป็น 1 แถวที่มีสิทธิ์นับ และ
   `check-runs -Consecutive 1` จะตอบ `FAIL span 0 day(s)` (รอบเดียวยาว 12 วันไม่ได้) — ไม่ใช่บั๊ก; gate ของ stage นี้ใช้ `-Consecutive 3` เท่านั้น
   ผลข้างเคียงที่ต้องบอกล่วงหน้า: **`-DryRun` ไม่เขียนอะไรลง `$S` เลยนอกจาก `$S\dryrun\`** (ไม่แตะ `runs.jsonl`, `last-run.txt`,
   `last-success.txt`, `last-content-sha.txt`) — ซ้อมจึงเผาสัปดาห์ไม่ได้. ตัวที่กลายเป็น "เนื้อหาก่อนหน้า" ใน `last-content-sha.txt`
   คือ **รอบจริง (b)** เพราะฉะนั้นรอบ (b2) ต้องมีเนื้อหาต่างจาก (b) (ถ้าซ้ำ ตัวห่อติด `duplicate: True`) — prompt บังคับอยู่แล้ว
   (เลือกมุม/เมนูต่างจาก 2 draft ล่าสุด)
7. `(45, S3)` **พิสูจน์ watchdog 4 เคส เรียงตามลำดับนี้เท่านั้น** (watchdog ตัดสินจาก run scheduled *ล่าสุด* การสลับลำดับทำให้เคสถัดไปขัดกันเอง):
   - **(a) ไม่มีใครรันเลย:** ข้อ 6 เพิ่งสร้าง `last-success.txt` สด ๆ — ยิง watchdog ตรง ๆ มันจึงตอบ `PASS no flag, last success ok`
     ไม่ใช่เพราะระบบดี แต่เพราะ heartbeat ยังใหม่. ต้อง **ย้าย heartbeat ออกก่อนแล้วคืนทันที** ในบล็อกเดียว:
     ```powershell
     Rename-Item "$S\last-success.txt" "$S\last-success.bak" -Force        # ย้าย ไม่ใช่ลบ — คืนในบรรทัดที่ 5 ของบล็อกนี้
     Disable-ScheduledTask -TaskName cafe-weekly | Out-Null                # กันรอบจริงแทรกกลาง drill
     & "$G\scripts\watchdog.ps1" -Repo $B; $LASTEXITCODE                   # ต้อง 2
     Get-Content (Join-Path $B ('inbox\NEEDS-HUMAN-' + (Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) + '.md'))
     Rename-Item "$S\last-success.bak" "$S\last-success.txt" -Force        # คืน heartbeat (LastWriteTime เดิม)
     Enable-ScheduledTask -TaskName cafe-weekly | Out-Null
     & "$G\scripts\watchdog.ps1" -Repo $B; $LASTEXITCODE                   # ต้อง 0 → watchdog ลบ flag เอง
     ```
     "ห้ามลบ" ใน §6 พูดถึง **content state** (`$S\last-content-sha.txt` ซึ่งเป็นตัวตัดสิน `duplicate`) ไม่ใช่ heartbeat ตัวนี้ —
     การย้าย `last-success.txt` ชั่วคราวเพื่อซ้อมเป็นสิ่งที่ตั้งใจ และคืนในบล็อกเดียวกัน; สิ่งที่ผิดคือปล่อยให้มันหายถาวร
     หรือเขียนมันตอน exit ≠ 0 (แบบ (b)) — ทั้งสองข้อ §6 ยังห้ามเต็มที่.
     จดเป็น `## drill W1` — ค่า `observed:` ต้องเป็นบรรทัด `reason:` ที่เห็นจริงในไฟล์ flag ไม่ใช่คำอธิบายของคุณ:
     ```markdown
     ## drill W1 — watchdog เห็นว่าไม่มีรอบสำเร็จเลย (2026-12-01)

     date: 2026-12-01
     cmd: Rename-Item "$S\last-success.txt" "$S\last-success.bak" -Force; & "$G\scripts\watchdog.ps1" -Repo $B
     observed: exit=2 · NEEDS-HUMAN-<date>.md บรรทัด reason:  no successful scheduled run ever recorded (last-success.txt missing) · คืนไฟล์แล้วรันซ้ำได้ exit=0 และ flag ถูกลบ
     #verify
     ```
   - **(b) รันแล้วแต่ล้ม:** `(git -C $B config --get user.email) | Set-Content $B\notes\email-backup.txt` → `git -C $B config user.email ""`
     → `Start-ScheduledTask -TaskName cafe-weekly; Start-Sleep 60` → log ใหม่ต้องมี `exit_code: 5` และ `commit_new: False`
     และ `$S\last-success.txt` **ไม่ถูกแตะ** (`(Get-Item "$S\last-success.txt").LastWriteTime` เท่าเดิม) → รัน watchdog → flag ต้องเกิด
     **แม้ `last-run.txt` จะเพิ่งถูกเขียน**
   - **(b2) ซ่อมแล้วพิสูจน์ว่าฟื้น:** `git -C $B config user.email (Get-Content $B\notes\email-backup.txt)` →
     ```powershell
     $prev = (Get-ChildItem "$B\inbox\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
     Start-ScheduledTask -TaskName cafe-weekly
     $deadline = (Get-Date).AddMinutes(5)
     do { Start-Sleep 5; $now = (Get-ChildItem "$B\inbox\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName } while ($now -eq $prev -and (Get-Date) -lt $deadline)
     Get-Content $now -TotalCount 12        # ต้องเห็น exit_code: 0 และ commit_new: True
     Start-ScheduledTask -TaskName cafe-watchdog; Start-Sleep 20
     Test-Path (Join-Path $B ('inbox\NEEDS-HUMAN-' + (Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) + '.md'))   # ต้อง False
     ```
   - **(c) สภาพปกติยืนยันซ้ำ:** `& "$G\scripts\watchdog.ps1" -Repo $B; $LASTEXITCODE` = 0 และ
     `& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3; $LASTEXITCODE` = **3 (`SKIP`)** — ถูกต้องแล้ว เพราะ stage นี้ยังไม่มี 3 รอบที่มีสิทธิ์นับ
     (ข้อควรรู้: ถ้ารันในวันจันทร์และอยู่ในหน้าต่าง `-Consecutive 1` จะได้ `FAIL span 0 day(s)` ไม่ใช่ SKIP — รอบเดียวยาว 12 วันไม่ได้;
     ห้ามใช้ `-Consecutive 1` เป็น gate) รอบแรกที่จะถูกนับคือวันจันทร์ 08:00 จริง
   - เขียนทั้ง 4 เคสลง `$B\knowledge\agent-lessons.md` ตามรูปแบบ §3.1 (`date:` / `cmd:` / `observed:`) ด้วยหัวข้อ `## drill W1` … `## drill W4`
8. `(15, S3)` **kill switch** — ต้องผ่านก่อนจบ stage:
   ```powershell
   Unregister-ScheduledTask -TaskName cafe-weekly -Confirm:$false
   Get-ScheduledTask -TaskName cafe-weekly        # ต้อง error (task หายจริง)
   ```
   แล้วลงทะเบียนใหม่ด้วยคำสั่งในข้อ 5 ซ้ำ และ `Get-ScheduledTask -TaskName cafe-weekly | Select-Object TaskName, State` ต้องคืน task กลับมา
   **ผลข้างเคียงที่ต้องรู้:** การลบ task ล้างประวัติการรัน (`LastRunTime` กลายเป็น 1999-11-30, `LastTaskResult` = 267011)
   นี่คือเหตุผลที่ gate ข้อ 2 อ่าน `task_last_run:` ที่ `weekly-content.ps1` บันทึกไว้ใน log ณ เวลารัน ไม่ใช่ `Get-ScheduledTaskInfo` สด ๆ —
   ถ้า gate อ่านค่าสด มันจะตกทันทีหลังข้อนี้ทั้งที่งานถูกทุกข้อ
9. `(20, S3)` ตั้งเวลา 10 นาที/สัปดาห์ของตัวเอง เขียนลง `$B\notes\runbook.md` หัวข้อ "weekly routine" **5 บรรทัดตายตัว**:
   อ่าน draft → โพสต์/ตัด → **เติม 1 แถวต่อ 1 โพสต์ที่ออกจริงใน `$B\content\published.md`** → `git -C $B push` → 1 บรรทัดใน `agent-lessons.md`
   แถวต้องมี **4 คอลัมน์** ตามหัวตารางที่ `setup.ps1` สร้าง (`| date | platform | file | published_by |`) ห้ามเว้นช่อง (ช่องไหนไม่มีค่าให้เขียน `-`):
   ```powershell
   Add-Content "$B\content\published.md" -Encoding utf8NoBOM `
     -Value "| $((Get-Date).ToString('yyyy-MM-dd')) | ig | inbox/weekly-<stamp>.md | <ชื่อเจ้าของ> |"
   & "$G\scripts\check-table.ps1" -File "$B\content\published.md" -Cols 4 -Min 1   # ทุกครั้งหลังเติม: PASS check-table cols=
   ```
   โพสต์ 2 อัน/สัปดาห์ × 3 สัปดาห์ของ loop = **6 แถว** (แถวแรกจาก M5 ยังอยู่ → 7) — นี่คือของที่นับได้ด้วย
   `check-table -Cols 4 -Min 6` ใน M8 gate 6; ถ้าวันไหนไม่ได้โพสต์ ห้ามเติมแถว (แถว = โพสต์ที่ออกจริงเท่านั้น)
   และ **push รอบ (b2) ตอนนี้เลย** (`git -C $B push`) เพราะรอบ scheduled ไม่ push ให้ (การขึ้น GitHub เป็นการกระทำของเขา ไม่ใช่ของ agent)
10. `(15, S3)` ถ้ามีอะไรล้มในข้อ 4–9 ให้แก้ให้ผ่านทั้งหมดใน 15 นาทีนี้ (กันชนของ session) — ถ้าไม่มีอะไรล้ม ใช้เวลานี้จดว่าทำไมไม่ล้ม

<!-- เวลา: S1 = 2+18+20+40 = 80/80 · S2 = 25+25+40 = 90/95 · S3 = 45+15+20+15 = 95/95 · รวม 265 vs 270 (ใน ±10%) -->

## 3. Artifact

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\inbox\weekly-<stamp>.md` | `$B` | `setup.ps1` (มีแล้ว) | commit `chore(weekly): draft <stamp>` + push แล้ว |
| `$B\inbox\weekly-log-<stamp>.md` | `$B` | `setup.ps1` (มีแล้ว) | header ครบ รวม `task_last_run:` และ `content_sha:` |
| `$B\notes\runbook.md` | `$B` | มีแล้ว | gitignored, "weekly routine" 5 บรรทัด (รวมการเติมแถว `published.md`) |
| `$B\content\published.md` | `$B` | `setup.ps1` (มีแล้ว) | 1 แถว/โพสต์ที่ออกจริง (4 คอลัมน์, `check-table -Cols 4`) — 3 สัปดาห์ = 6 แถว |
| `$S\schedule.json` | `$S` | ข้อ 5 (`Set-Content "$S\schedule.json"` — ไม่ใช่ `bootstrap.ps1`) | หน้าต่าง trigger ที่ `check-runs` ใช้ตัดสิน |
| `$S\runs.jsonl` + `$S\last-success.txt` + `$S\last-content-sha.txt` | `$S` | `weekly-content.ps1` | นอกรีโป, ไม่เคยเข้า git |
| `$B\knowledge\agent-lessons.md` | `$B` | M1 ข้อ 14 | 4 drill W1–W4, committed |

## 4. Gate

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| log **ล่าสุด** (`trigger: scheduled` จากรอบ b2) มี `exit_code: 0`, `agent_exit: 0`, `draft_exists: True`, `commit_new: True`, `git_commit_exit: 0`, `post_count` ≥3, `needs_data: False`, `file_bytes` ≥200, `watchdog_last_run:` ไม่ใช่ `MISSING` และทุกบล็อก `## post` ผ่าน schema | `weekly-content.ps1` เขียนทุกฟิลด์เอง + `check-copy` ตรวจรูป draft | `& "$G\scripts\check-copy.ps1" -Repo $B -Latest -Draft` | `PASS check-copy` |
| `task_last_run:` ใน log ล่าสุดเป็นเวลาเดียวกับ `started:` ของรอบนั้น (±2 นาที เทียบด้วยตา) และตรงกับ `Get-ScheduledTaskInfo` — รอบที่กดรันเองจะได้ `task_last_run` ของรอบ scheduled ก่อนหน้า จึงไม่ตรง. ไม่มีสคริปต์ไหนพิมพ์ `task_last_run:` เป็นตัวเลขเปล่า ๆ มันพิมพ์ **ISO timestamp** | `weekly-content.ps1` เขียน `started:` จาก `Get-Date` และ `task_last_run:` จาก `Get-ScheduledTaskInfo` ณ วินาทีนั้น | `$log = (Get-ChildItem "$B\inbox\weekly-log-*.md" &#124; Sort-Object LastWriteTime &#124; Select-Object -Last 1).FullName; Select-String -Path $log -Pattern '^started: ','^task_last_run: '; Get-ScheduledTaskInfo -TaskName cafe-weekly &#124; Select-Object LastRunTime` | `task_last_run: <ISO>` (เช่น `2026-12-01T08:00:04` — เป็น **รูปแบบ** ไม่ใช่ข้อความตายตัว) ห่างจาก `started:` ≤2 นาที และเท่ากับ `LastRunTime` (ถ้าไม่ตรง ให้ดู `LastTaskResult` แล้วไล่ตาม §5) |
| commit ที่แตะ draft มี subject `chore(weekly): draft <stamp>` | `weekly-content.ps1` (commit message ตายตัว บรรทัด `git commit -m "chore(weekly): draft $stamp"`) + git | `git -C $B log -1 --format=%s -- "inbox/weekly-<stamp>.md"` | `chore(weekly): draft ` |
| draft ขึ้น GitHub แล้ว (`ahead=0`) | `check-remote.ps1` | `& "$G\scripts\check-remote.ps1" -Repo $B` | `PASS upstream=` |
| 4 เคส watchdog ถูกพิสูจน์และจดครบตามรูปแบบ §3.1 (`date:` + `cmd:` + `observed:`) รวมเคส (b) ที่แสดง `exit_code: 5` และ `last-success` ไม่ขยับ | `watchdog.ps1` เขียน flag + ผู้เรียนจด drill | `& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need W1,W2,W3,W4` | `PASS check-notes drills=` |
| หลัง kill switch + ลงทะเบียนใหม่ สภาพกลับเป็นปกติ: ไม่มี flag ค้าง และ heartbeat สำเร็จล่าสุดสด | `watchdog.ps1` (ลบ flag เมื่อปกติ) + `Get-ScheduledTask` จากการกระทำของเขา | `& "$G\scripts\watchdog.ps1" -Repo $B` | `PASS no flag, last success ok` |
| ตัววัดระยะเวลาทำงานจริง: stage นี้ยังไม่มี 3 รอบที่มีสิทธิ์นับ จึงต้องได้ `SKIP` (exit 3) — ยืนยันว่าระบบไม่โกหกตัวเอง. **ห้ามใช้ `-Consecutive 1`**: ถ้ารอบวันนี้อยู่ในหน้าต่างวันจันทร์ มันจะได้ `FAIL span 0 day(s)` (รอบเดียวยาว 12 วันไม่ได้) | `check-runs.ps1` อ่าน `$S\runs.jsonl` + `$S\schedule.json` | `& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3` | `PASS skip exit=3` |

**โบนัส (ไม่นับ):** `Get-ScheduledTaskInfo -TaskName cafe-watchdog` แสดง `LastTaskResult` = 0 — watchdog ของ watchdog มีชีวิต

## 5. ติดตรงไหน → คำสั่งปลด

- log มี mojibake หรือไฟล์ว่าง → ถูกเรียกด้วย `powershell.exe` 5.1: ตรวจ `(Get-ScheduledTask -TaskName cafe-weekly).Actions.Execute`
  ต้องเป็น path ของ `pwsh.exe`; ถ้าใช่ตัวเก่าให้ลงทะเบียนใหม่ด้วยคำสั่งในข้อ 5 (`-Execute (Get-Command pwsh).Source`)
- ขึ้น `FAIL exit=3` และไม่มี draft → agent ไม่ได้เขียนที่ `{{OUT}}`: ดู `draft_file:` ใน log ต้องเป็น path เต็ม;
  ถ้าถูกแล้วให้ตรวจว่า `Write` อยู่ใน `--allowedTools` (`Read,Write,Grep,Glob`) และ prompt มี `{{OUT}}`
- ขึ้น `FAIL exit=5` → อ่านบล็อก `--- git ---` ใน log (`user.email` ว่าง / `index.lock` / merge ค้าง) แล้วแก้ที่ git ไม่ใช่ที่ prompt:
  `git -C $B config user.email "owner@cafe.local"` (หรือคืนค่าจาก `$B\notes\email-backup.txt`)
- ขึ้น `FAIL exit=7` (`post_count` <3 หรือไฟล์ <200 bytes) → agent เขียนไม่จบ: ลด scope เหลือ 3 โพสต์ และตรวจว่า prompt มี schema 5 section ครบ
- ขึ้น `FAIL exit=9` (`needs_data: True`) → agent เขียน `NEEDS-DATA:` แทน draft: อ่านบรรทัดนั้น เติมข้อมูลลง `$B\business\` แล้วรันมือ
  `pwsh -NoProfile -File "$G\scripts\weekly-content.ps1" -Repo $B -Guide $G -Trigger manual` 1 ครั้ง (รอบนี้ไม่ถูกนับ — ถูกต้อง)
- ขึ้น `duplicate: True` ใน log → เนื้อรอบนี้เหมือนรอบก่อน: เปลี่ยน brief/มุมแล้วรอรอบหน้า — **ห้ามลบ `$S\last-content-sha.txt` เพื่อให้ผ่าน**
- ขึ้น `SKIP 0 eligible run(s)` จาก `check-runs` → อ่านคอลัมน์ `verdict` ที่มันพิมพ์ (`exit!=0` / `outside window` / `duplicate content`) แล้วแก้ที่สาเหตุนั้น
- `task_last_run:` ใน log ไม่ตรงกับ `started:` → รอบนั้นมาจาก `Start-ScheduledTask` ที่กดเอง (ยังผ่าน scheduler แต่ `LastRunTime` เป็นของรอบก่อน)
  หรือ task ถูกลบ-ลงทะเบียนใหม่ตอนทำข้อ 8 (ซึ่งล้างประวัติการรันเป็น 1999-11-30/267011): ปล่อยให้รอบจันทร์จริงรันหนึ่งครั้งแล้วอ่าน log ใหม่
  — ค่าที่ต้องได้คือ `task_last_run: <ISO>` ที่ห่างจาก `started:` ไม่เกิน 2 นาที

## 6. ห้ามทำใน stage นี้

- ห้ามใช้ `schtasks` หรือ `Register-ScheduledTask` ที่ไม่มี `-WorkingDirectory`/`-WakeToRun` (รอบที่เครื่อง sleep จะหายถาวรและเงียบ)
- ห้ามใส่ `git` หรือ `bash` ใน `--allowedTools` ของ automation และห้ามใช้ `--dangerously-skip-permissions`
- ห้ามให้ automation publish หรือ push — มัน commit ได้เท่านั้น (การขึ้น GitHub เป็นการกระทำของเขา)
- ห้ามเขียน `$S\last-success.txt` เมื่อ exit ≠ 0 และห้ามใช้ `git commit --allow-empty` เพื่อให้ "มี commit ใหม่"
- ห้ามลบ `$S\last-content-sha.txt`, แก้ `$S\runs.jsonl` หรือแก้ `$G\scripts\check-runs.ps1` ให้ผ่าน easier
- ห้ามนับรอบที่กดรันวันนี้เป็นการบ้านของ M8 (มันอยู่นอกหน้าต่าง และเป็นแบบนั้นโดยออกแบบ)

## 7. จบแล้วอะไรเปลี่ยน

**Capability:** "งานประจำสัปดาห์เกิดเอง และผมแยกออกได้ 4 อย่าง: 'ทำงาน' / 'สำเร็จ' / 'ไม่มีอะไรใหม่' / 'ข้อมูลไม่พอ' — ถ้าล้มเหลว ผมรู้ภายใน 1 ชั่วโมง"

ปลดล็อก: **gate 1 ของ M8** (`check-runs -Consecutive 3`) — ต้องมี 3 รอบที่ผ่าน scheduler จริงโดยมี `runs.jsonl` ที่ stage นี้เริ่มเขียน;
และ **M7 drill D2/D3** ที่ต้องมีของจริงให้พัง (commit จาก automation) ก่อนจะซ้อม `git restore`
