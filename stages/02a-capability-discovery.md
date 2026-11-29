---
stage: 2.5
title: ค้นว่าฉันต้องการความสามารถอะไร แล้วหา skill ที่ตอบโจทย์
boundary: agent เสนอความสามารถใหม่และติดตั้งได้ — ผมอนุมัติทุกตัวก่อนติดตั้ง
prereq: [m1, m2]
time_h: 3.0
sessions: [90, 90]
payoff_at: S2
artifact: $B\personal\capabilities.md (5–8 แถว ทุกแถวมี citation) + skill 1 ตัวที่ติดตั้งและพิสูจน์ 5 บรรทัด + $B\SKILLS.md (แถวแรก)
---

# M2.5 · ค้นว่าฉันต้องการความสามารถอะไร แล้วหา skill ที่ตอบโจทย์

<!-- โครงเดียวกับ templates/stage-file.md (design §2.1) — ห้ามลบหัวข้อ.
cold-agent test: วางเฉพาะไฟล์นี้ใน session ใหม่ ต้องเริ่มงานได้ทันทีโดยไม่ถามอะไรที่ไม่มีในไฟล์ -->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
```

ต้องเห็นบรรทัดสุดท้าย `PASS check-machine profile=` นำหน้าด้วยค่า `full` (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10)

- สภาพที่ต้องมี: M1 + M2 ผ่าน — `personal/` มี 6 ไฟล์ (`identity-seed` / `how-i-decide-seed` / `week-shape` + `identity` / `habits` / `heuristics`), `$B\AGENTS.md` เป็น v1, `personal\private\` กัน git ได้ (`PASS check-brain private tracked=0`), และ `$B\notes\tooling-log.md` มีอยู่ (ข้อ 0 สร้างให้)
- ถ้าไม่ครบ: ไม่มี 3 ไฟล์จาก grillme → M2 ข้อ 11; ไม่มี `tooling-log.md` → ข้อ 0 ข้างล่าง (`New-Item -ItemType File -Force`); `personal\private\` ถูก track → M2 ข้อ 12 (`check-brain -Rules private`)
- **ไม่มี `ventures\` ในหลักสูตรนี้** — ถ้าเครื่องคุณมี `$B\ventures\` (จากงานอื่น) ให้ agent อ่านเพิ่มได้ แต่ห้ามสร้างโฟลเดอร์นั้นใน stage นี้
- กฎที่ต้องอ่านก่อนเริ่ม: **ทุกแถวใน `capabilities.md` ต้องอ้าง `personal/<file>.md:<line>` ที่เปิดตามแล้วเจอข้อความนั้นจริง** — ความสามารถที่มาจาก "ฉันคิดว่าเขาน่าจะอยากได้" คือความสามารถปลอม และ stage นี้มีไว้จับสิ่งนั้น

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับตัวเอง ไม่ใช่ความรู้)

- `personal\capabilities.md` — 5–8 ความสามารถที่ **คุณ** ต้องการ พร้อมบรรทัดที่มาของแต่ละข้อ (agent เขียน, คุณอ่าน)
- skill 1 ตัวที่คุณหาเองและติดตั้งจริง พร้อมหลักฐาน 5 ชั้น (version / where / sha256 / ran / negative) — ไม่ใช่ "น่าจะติดตั้งแล้ว"
- `$B\SKILLS.md` แถวแรกของชั้นวางคุณเอง: ใช้เมื่อไร / **ห้ามใช้เมื่อไร** / ต้นทุน / ติดตั้งที่ stage ไหน
- อย่างน้อย 1 ทางเลือกที่ **ถูกปฏิเสธพร้อมเหตุผลเป็นลายลักษณ์** ต่อ 1 ความสามารถ — ทักษะที่สำคัญกว่าการติดตั้งคือการไม่ติดตั้ง

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรซ้ำในเชลล์นี้ + สร้าง `tooling-log.md` ถ้ายังไม่มี (ข้อ 6 จะ append ลงไฟล์นี้):
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\second-brain'
   $S = Join-Path $env:LOCALAPPDATA 'second-brain'
   New-Item -ItemType File -Force "$B\notes\tooling-log.md" | Out-Null
   Test-Path "$B\notes\tooling-log.md"    # ต้องได้ True
   ```
1. `(13, S1)` **ให้ agent อ่าน `personal/` (และ `ventures/` ถ้ามี) แล้วสรุปว่าคุณต้องการความสามารถอะไร** — วางพรอมป์นี้ทั้งก้อนใน agent ที่ cwd = `$B` (ห้ามให้ agent เขียนไฟล์ในขั้นนี้):
   > อ่านทุกไฟล์ใน `personal/` (ถ้ามี `ventures/` ให้อ่านด้วย) และ **ห้ามอ่าน `personal/private/`** — จากนั้นตอบเป็นตาราง 5 คอลัมน์ 5–8 แถว:
   > `| capability | evidence | search phrase | kept (top 3 + installs) | rejected because |`
   > - `capability` = งานที่ผมต้องทำซ้ำ ๆ และยังไม่มีเครื่องมือช่วย (เขียนเป็นกริยา เช่น "สรุปเสียงลูกค้าเป็น 3 ประเด็น")
   > - `evidence` = `personal/<file>.md:<line>` ของประโยคที่ทำให้เธอสรุปแบบนั้น — ทุกแถวต้องมี และบรรทัดนั้นต้องมีข้อความจริง
   > - `search phrase` = วลีอังกฤษ 2–4 คำที่ใช้ค้น registry (เช่น "meeting notes", "invoice extract")
   > - อีก 2 คอลัมน์เว้นว่างไว้ก่อน (ขั้นถัดไปจะเติม)
   > ห้ามเดาความสามารถที่ไม่มีหลักฐานในไฟล์: ถ้าไม่พอ ให้เขียน `ไม่มีข้อมูลใน brain: <ต้องมีอะไร>` แล้วหยุด
2. `(14, S1)` **agent เขียน `$B\personal\capabilities.md`** เป็นตารางเดียว 5 คอลัมน์ ≥5 แถว (คอลัมน์ 4–5 เติม `pending` ไว้ก่อน) — เริ่มจากหัวตารางด้วยคำสั่ง ไม่ใช่ด้วยมือ:
   ```powershell
   if ($PSVersionTable.PSVersion.Major -lt 7) { throw 'utf8NoBOM ต้องใช้ pwsh 7 — เปิดใหม่ด้วย pwsh -NoProfile' }
   @(
     '# capabilities',
     'source: agent อ่าน personal/ YYYY-MM-DD',
     '',
     '| capability | evidence | search phrase | kept (top 3 + installs) | rejected because |',
     '| --- | --- | --- | --- | --- |'
   ) | Set-Content -Encoding utf8NoBOM "$B\personal\capabilities.md"
   ```
   แล้วให้ agent เติม ≥5 แถวจากตารางของข้อ 1 (แถวละ `| capability | personal/<file>.md:<line> | phrase | pending | pending |`) ตรวจด้วย:
   ```powershell
   & "$G\scripts\check-table.ps1" -File "$B\personal\capabilities.md" -Cols 5 -Min 5
   ```
   **คำสั่งนี้จะ `FAIL check-table 0 data rows < -Min 5` จนกว่า agent จะเติมครบ ≥5 แถว — นั่นคือพฤติกรรมที่ถูก ไม่ใช่ข้อผิดพลาด.** บรรทัดที่ต้องเห็นหลังเติมครบคือ `PASS check-table cols=5` — ถ้า agent เขียนแถวไม่ครบ ให้สั่งใหม่ (ห้ามเติมแถวเองด้วยมือ เพราะแถวนั้นต้องมี citation)
3. `(15, S1)` **ทุกความสามารถกลายเป็นวลีค้น** — เติมคอลัมน์ 3 ให้ครบและให้ agent ยืนยันว่าวลีนั้นสั้นพอที่ registry จะมีของ (2–4 คำ, อังกฤษ, เป็นชื่อความสามารถไม่ใช่ประโยค):
   > เติมคอลัมน์ `search phrase` ของทุกแถวใน `personal/capabilities.md` ให้เป็นวลีอังกฤษ 2–4 คำที่คนอื่นใช้เรียกความสามารถนี้ แล้วแสดงตารางเฉพาะคอลัมน์ 1 กับ 3 ให้ผมดูก่อน — ห้ามแก้คอลัมน์อื่น
4. `(25, S1)` **ค้นจริงทีละวลี** — รันด้วยมือคุณ (คำสั่งเดียวต่อ 1 แถว) แล้วจดผลลงคอลัมน์ 4:
   ```powershell
   npx skills find "meeting notes"
   npx skills find "<phrase ของแถวถัดไป>"
   npx skills find "<phrase ของแถวสุดท้าย>"
   ```
   เก็บ **top 3** ต่อวลี โดยเขียน `<name> (<installs>) — <1 บรรทัดว่ามันทำอะไร>` คั่นด้วย `;` ในคอลัมน์เดียว (ห้ามใส่ `|` ในช่อง). ถ้าวลีไหนไม่คืนอะไร ให้เขียน `not_found` ตรง ๆ ไม่ใช่เดา
   `find` พิมพ์มาเป็น `owner/repo` แต่ `add` ต้องการ `owner/repo@skill` — เติม `@<ชื่อ skill>` จากชื่อที่ `find` แสดงในบรรทัดของตัวนั้น:
   ```powershell
   # find พิมพ์:  vercel-labs/agent-skills  (meeting-notes)  4312 installs
   #             └ owner/repo ────────────┘ └ ชื่อ skill ──┘
   npx skills add vercel-labs/agent-skills@meeting-notes -g -y
   ```
   ถ้า `add` ใช้ไม่ได้ (registry ล่ม / เน็ตปิด / ไม่มีชื่อ skill ในผลค้น) ใช้ทางสำรอง — โคลน repo ตรงเข้าโฟลเดอร์ skill แล้วตรวจว่ามี `SKILL.md`:
   ```powershell
   git clone https://github.com/<owner>/<repo>.git "$HOME\.claude\skills\<skill>"
   Test-Path "$HOME\.claude\skills\<skill>\SKILL.md"    # ต้องได้ True
   ```
5. `(20, S1)` **agent เสนอติดตั้ง/ปฏิเสธ — และต้องมีเหตุผลปฏิเสธ ≥1 ทางเลือกต่อ 1 ความสามารถ** (นี่คือคอลัมน์ 5):
   > จากคอลัมน์ `kept` ของทุกแถวใน `personal/capabilities.md` ให้เลือก **1 ตัวที่ควรติดตั้งสัปดาห์นี้** และเขียนคอลัมน์ `rejected because` ของทุกแถวเป็น `ไม่ติดตั้ง <name> — <เหตุผล 1 บรรทัด>` อย่างน้อยแถวละ 1 ตัว
   > เกณฑ์ที่ใช้ตัดสิน (เขียนเหตุผลให้ตรงกับข้อใดข้อหนึ่ง): (ก) ต้องใช้ credential/บัญชีที่ผมยังไม่มี (ข) ทำสิ่งที่ `check-*` ใน `$G\scripts\` ทำอยู่แล้ว (ค) ต้องรัน service ตลอดเวลา (ง) ไม่มี SKILL.md / ติดตั้งแล้วพิสูจน์ไม่ได้ (จ) ต้องจ่ายเงินก่อนเห็นผล
   > จบด้วย 1 บรรทัด: `ติดตั้งสัปดาห์นี้: <name>` — แล้ว **หยุดรอผมอนุมัติ** ห้ามติดตั้งเอง
   คุณอ่านแล้วอนุมัติ/เปลี่ยน 1 ครั้งได้ — แต่ต้องเป็นชื่อที่มาจากผล `npx skills find` จริงเท่านั้น

**S1 จบที่นี่** — คุณมีตารางความสามารถที่อ้างบรรทัดจริง + รายชื่อที่ถูกปฏิเสธพร้อมเหตุผล + 1 ตัวที่อนุมัติให้ติดตั้ง (ยังไม่ติดตั้ง)

6. `(20, S2)` **ติดตั้งด้วยสัญญาพิสูจน์** — วางพรอมป์นี้ทั้งก้อน (คัดลอกจาก `$G\prompts\02-install-prove.md`; agent เย็นอ่านได้แค่ไฟล์นี้):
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

   ติดตั้งจริง (ชื่อมาจากผล `npx skills find` ของข้อ 4 — ห้ามเดา):
   ```powershell
   npx skills add <owner/repo@skill> -g -y
   Get-ChildItem "$HOME\.agents\skills", "$HOME\.claude\skills" -Recurse -Filter SKILL.md -ErrorAction SilentlyContinue |
     Where-Object { $_.FullName -match '<skill>' } | Select-Object -ExpandProperty FullName
   ```
7. `(25, S2)` **พิสูจน์ว่าใช้ได้ ไม่ใช่แค่ว่าติดตั้งแล้ว** — ใช้ skill นั้นกับงานจริง 1 งานจาก `personal/` (เช่น สรุป `week-shape.md` เป็น 3 ประโยค) แล้วบันทึกผลเป็น `$B\notes\skill-use-M25.md` จากนั้น:
   ```powershell
   & "$G\scripts\check-proof.ps1" -Repo $B -Tool <skill>
   ```
   ต้องเห็น `PASS check-proof tool=` (labels=5) — ถ้าขึ้น `missing where: ran:` ให้ agent เติมบรรทัดนั้นใน `notes\tooling-log.md` (ห้ามข้าม)
8. `(20, S2)` **เขียนชั้นวางของคุณเอง** — `$B\SKILLS.md` (โฟลเดอร์มีแล้ว; ไฟล์นี้คือของคุณ ไม่ใช่สำเนาของ `$G\SKILLS.md`):
   ```powershell
   @(
     '# SKILLS — ชั้นวางของฉัน',
     'อ้างอิงแคตตาล็อกของคู่มือ: $G\SKILLS.md (20 แถว) — ไฟล์นี้เก็บเฉพาะของที่ติดตั้งจริง',
     '',
     '| skill | ใช้เมื่อ | ห้ามใช้เมื่อ | ต้นทุน | ติดตั้งที่ stage |',
     '| --- | --- | --- | --- | --- |',
     '| <skill> | <อาการ/คำที่ผมพิมพ์จริง> | <เมื่อไรห้ามเรียก — เช่น ต้องใช้ credential ที่ผมไม่มี> | <free / ต้องมีบัญชี / กี่นาทีต่อครั้ง> | M2.5 |'
   ) | Set-Content -Encoding utf8NoBOM "$B\SKILLS.md"
   & "$G\scripts\check-table.ps1" -File "$B\SKILLS.md" -Cols 5 -Min 1
   ```
   คอลัมน์ `ห้ามใช้เมื่อ` ต้องมีของจริงเสมอ — แถวที่เขียนว่า `-` คือแถวที่ยังไม่เข้าใจ skill นั้น
9. `(15, S2)` อ่านคอลัมน์ `rejected because` ทั้งตารางดัง ๆ 1 รอบ แล้ว reflect 2–3 บรรทัด (tag `#skill`) ลง `$B\knowledge\agent-lessons.md`: ตัวที่ปฏิเสธเพราะอะไร และถ้าติดตั้งมันจริงจะเสียอะไร
10. `(10, S2)` commit + push (**ระบุ path เสมอ** — ห้าม `git add -A`):
    ```powershell
    git -C $B add personal/capabilities.md SKILLS.md notes/tooling-log.md knowledge/agent-lessons.md
    git -C $B commit -m "feat(m2.5): capabilities from personal/ + one installed skill"
    git -C $B push
    ```

<!-- เวลา: S1 = 2+13+14+15+25+20 = 89/90 · S2 = 20+25+20+15+10 = 90/90 · รวม 179 ≈ time_h 3.0 × 60 -->

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\personal\capabilities.md` | `$B` | `setup.ps1` | 5 คอลัมน์ ≥5 แถว committed |
| `$B\SKILLS.md` | `$B` | ข้อ 8 (`Set-Content`) | 5 คอลัมน์ ≥1 แถว committed |
| `$B\notes\tooling-log.md` | `$B` | ข้อ 0 (`New-Item -ItemType File -Force`) + `setup.ps1` | 5 ป้ายต่อ 1 skill |
| `$B\notes\skill-use-M25.md` | `$B` | มีแล้ว (`setup.ps1`) | gitignored, gate อ่าน |
| `$B\knowledge\agent-lessons.md` | `$B` | `setup.ps1` | 1 หัวข้อ `#skill` |

## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)

<!-- gate rule 1: ผ่านได้เสมอเมื่องานสมบูรณ์ — ไม่มีการรอ "ของผิด" -->
<!-- gate rule 2: ทุกข้อมี producer — ไฟล์/คำสั่งที่เขียนค่านั้นได้ -->

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| `personal\capabilities.md` เป็นตาราง 5 คอลัมน์ ≥5 แถว ทุกช่องมีค่า (คอลัมน์ 5 = เหตุผลปฏิเสธ ≥1 ทางเลือกต่อแถว) | agent เขียน (ข้อ 2, 5) | `& "$G\scripts\check-table.ps1" -File "$B\personal\capabilities.md" -Cols 5 -Min 5` | `PASS check-table cols=5` |
| ทุก citation ในตารางชี้ไฟล์ที่มีจริงและบรรทัดนั้นไม่ว่าง | `check-citations.ps1` อ่าน `personal\capabilities.md` | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer personal\capabilities.md -Min 5` | `PASS check-citations` |
| skill ที่คุณหาเองติดตั้งจริง และมีหลักฐาน 5 บรรทัด (version/where/sha256/ran/negative) | `prompts/02-install-prove.md` (ข้อ 6) เขียน `notes\tooling-log.md` | `& "$G\scripts\check-proof.ps1" -Repo $B -Tool <skill>` | `PASS check-proof tool=` |
| `SKILLS.md` มีแถวของ skill นั้น ครบ 5 คอลัมน์ รวม "ใช้เมื่อ" และ "ห้ามใช้เมื่อ" | คุณ + agent (ข้อ 8) | `& "$G\scripts\check-table.ps1" -File "$B\SKILLS.md" -Cols 5 -Min 1` | `PASS check-table cols=5` |

เหตุผลของ gate 2 (เขียนไว้เพราะเป็นข้อที่คนเถียงบ่อย): `check-table` พิสูจน์ได้แค่ว่า "ช่องไม่ว่าง" — มันไม่รู้ว่า `personal/identity.md:99` มีจริงหรือไม่. gate 2 คือตัวที่เปิดบรรทัดนั้นจริง ถ้าตก แปลว่าความสามารถข้อนั้นถูกแต่งขึ้น

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `FAIL check-machine profile=full failed=<n>` → มี checks ตกตั้งแต่ยังไม่เริ่ม (โฟลเดอร์/ไฟล์ของ brain หาย เช่น `notes\` หรือ `.claude\`). ปลด: ดู checks ที่ตกก่อน แล้วสร้างใหม่ด้วย `setup.ps1` (ไม่ต้อง `-Force`; ของเดิมไม่ถูกเขียนทับ):
  ```powershell
  & "$G\scripts\check-machine.ps1" -Profile full -Repo $B
  & "$G\scripts\setup.ps1" -Root $B
  ```
  ถ้ายังตกที่ check เดิม ให้อ่านชื่อ check ในบรรทัด `FAIL` แล้วแก้เฉพาะข้อนั้น (เช่น `PASS setup` แล้วรัน `check-machine` ซ้ำ)
- ขึ้น `FAIL check-proof tool=<skill> missing where: ran:` → `tooling-log.md` มีบรรทัดไม่ครบ 5 ป้าย. ปลด (ให้ agent เติม ไม่ใช่คุณพิมพ์แทน):
  ```powershell
  & "$G\scripts\check-proof.ps1" -Repo $B -Tool <skill>
  ```
  แล้วสั่ง agent: "เติมบรรทัดที่ขาดใน `notes/tooling-log.md` ของ block `<skill>` จากค่าที่รันจริงใน session นี้ — ห้ามเดา version"
- ขึ้น `FAIL check-table line N: column 5 is empty (write 'not_found', not a blank)` → แถวนั้นยังไม่มีเหตุผลปฏิเสธ. ปลด:
  ```powershell
  & "$G\scripts\check-table.ps1" -File "$B\personal\capabilities.md" -Cols 5 -Min 5
  ```
  แล้วสั่ง agent: "เติมคอลัมน์ `rejected because` แถวนั้นเป็น `ไม่ติดตั้ง <name> — <เหตุผล>` โดยเลือกจากเกณฑ์ (ก)–(จ) ในขั้นที่ 5"
- ขึ้น `FAIL cite personal/<file>.md:<n> : line <n> is blank` → agent อ้างบรรทัดว่าง. ปลด:
  ```powershell
  Get-Content "$B\personal\<file>.md" | Select-Object -Index (<n>-2)..(<n>)
  ```
  แล้วสั่ง agent: "อ้างบรรทัดที่มีข้อความจริงในไฟล์นี้แทน — ห้ามเลื่อนตัวเลขไปเรื่อย ๆ จนผ่าน"
- ขึ้น `npm error 404` หรือ `npx skills find` ไม่คืนอะไรเลย → วลีค้นกว้าง/แคบเกิน. ปลด: เปลี่ยนวลีเป็นคำที่คนอื่นใช้ (`invoice`, `receipt`, `meeting notes`) แล้วรันซ้ำ; ถ้ายังว่าง ให้เขียน `not_found` ในคอลัมน์ 4 — `not_found` ไม่ทำให้ gate ตก

## 6. ห้ามทำใน stage นี้

- ห้ามติดตั้ง skill มากกว่า 1 ตัวในสัปดาห์นี้ — ชั้นวางที่โตในวันเดียวคือชั้นวางที่ไม่มีใครเปิด
- ห้ามติดตั้งโดยไม่ผ่าน `prompts/02-install-prove.md` (ขาด `negative:` = ยังไม่ได้พิสูจน์อะไร)
- ห้ามเดา `owner/repo` หรือชื่อ package — ชื่อทุกตัวต้องมาจากผล `npx skills find` ที่รันใน session นี้
- ห้ามใช้ `--dangerously-skip-permissions`, ห้ามใช้โหมด bypass, ห้ามติดตั้งอะไรที่ต้องรัน service ตลอดเวลา
- ห้ามแก้ `$G\SKILLS.md` ให้เพิ่มแถวของตัวเอง — แคตตาล็อกกลางไม่ใช่สมุดบันทึก (ของคุณอยู่ที่ `$B\SKILLS.md`)
- ห้ามสร้าง `$B\ventures\` — โฟลเดอร์นั้นเป็นของงานอื่นถ้ามีอยู่แล้ว

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "ผมบอกได้ว่าตัวเองขาดความสามารถอะไร โดยอ้างบรรทัดในไฟล์ของตัวเอง และผมหา–ติดตั้ง–พิสูจน์ skill ใหม่ได้เอง 1 ตัว โดยไม่ต้องเชื่อคำโฆษณา"

ปลดล็อก: **gate M2.6** — การถามคนจริงต้องรู้ก่อนว่า "อะไรที่ฉันไม่รู้" และ `capabilities.md` คือรายการนั้น; ถ้า stage นี้ยังว่าง M2.6 จะกลายเป็นคำถามลอย ๆ ที่ไม่มีใครตอบ

ใช้เมื่อ: ทุกไฟล์ใน `$G\stages\` — `check-template.ps1 -Template stage-file`, `check-times.ps1`, `check-paths.ps1` อ่านไฟล์ที่เติมแล้ว
