---
stage: 1
title: อ่าน — คำตอบแรกที่ตรวจเองได้
boundary: agent อ่านไฟล์ของคุณ (ยังไม่เขียนอะไร)
prereq: []
time_h: 3.0
sessions: [90, 90]
payoff_at: S2
artifact: $B\personal\ (3 ไฟล์ seed) + $B\notes\answer-M1.md + commit แรกบน origin/main
---

# M1 · อ่าน: คำตอบแรกที่ตรวจเองได้

<!-- โครงเดียวกับ templates/stage-file.md (design §2.1) — ห้ามลบหัวข้อ.
cold-agent test: วางเฉพาะไฟล์นี้ใน session ใหม่ ต้องเริ่มงานได้ทันทีโดยไม่ถามอะไรที่ไม่มีในไฟล์ -->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

**ช่องที่ต้องเติมมี 2 ช่องเท่านั้น — เติมที่ตารางนี้ที่เดียว** (ทุกที่ในไฟล์อ้างค่าจากที่นี่ ไม่มีช่องซ่อนที่อื่น):

| ช่อง | ใครเติม | เติมเมื่อไร | ใช้ที่ |
| --- | --- | --- | --- |
| `<GUIDE_REPO>` | mentor | ก่อนส่งมอบไฟล์ | ข้อ 1 (`gh repo clone`) |
| `<ZIP>` | คุณ | เมื่อ mentor ไม่ได้ให้ repo แต่ส่งไฟล์ .zip — ใส่ path ของไฟล์นั้น | ข้อ 1 (ทางสำรอง) |

**ยังไม่มี `$G` บนเครื่องนี้ จึงยังรัน `check-machine` ไม่ได้** (สคริปต์นั้นอ่าน path ของ `$G`) — สภาพที่ต้องมี *ก่อน* มี guide ตรวจด้วยคำสั่งที่ไม่ต้องใช้ `$G` เลย (ใช้ PowerShell 5.1 ที่ติดมากับ Windows 11 ได้; `pwsh` 7 ค่อยมาตอนข้อ 2):

```powershell
$PSVersionTable.PSVersion                        # ต้อง ≥ 5.1
Get-ExecutionPolicy -Scope CurrentUser           # Restricted / Undefined = ยังใช้สคริปต์ไม่ได้ → ข้อ 2 ตั้งให้
git --version                                    # ต้อง ≥ 2.40
node -v                                          # ต้อง ≥ v20
npm -v                                           # ต้องพิมพ์เลขเวอร์ชันออกมา (ใช้ในข้อ 4)
gh --version                                     # ต้องมี (ใช้ข้อ 1, 5)
gh auth status                                   # ต้องขึ้น "Logged in to github.com"
(Get-PSDrive C).Free / 1GB                       # ต้อง ≥ 15 (GB)
Test-NetConnection github.com -Port 443 -InformationLevel Quiet   # ต้องได้ True
```

| ถ้าค่าที่เห็นไม่ตรง | คำสั่งแก้ | ต้องเห็นหลังแก้ | ใช้ต่อที่ |
| --- | --- | --- | --- |
| ไม่มี/เก่า git | `winget install --id Git.Git --source winget` | `git --version` ≥ 2.40 | ข้อ 1, 15 |
| ไม่มี/เก่า node หรือไม่มี `npm` | `winget install --id OpenJS.NodeJS.LTS --source winget` แล้วปิด terminal เปิดใหม่ | `node -v` ≥ v20 และ `npm -v` มีเลข | ข้อ 4 |
| ไม่มี/เก่า `gh` | `winget install --id GitHub.cli --source winget` | `gh --version` พิมพ์เวอร์ชัน | ข้อ 1, 5 |
| `gh auth status` ไม่ผ่าน | `gh auth login --web` | ขึ้น `Logged in to github.com` | ข้อ 5 |
| พื้นที่ว่างไดรฟ์ C: < 15 GB | ย้าย/ล้างให้เหลือ ≥15 GB (repo 2 ตัว + `node_modules`) | `(Get-PSDrive C).Free / 1GB` ≥ 15 | ข้อ 3 |
| `Test-NetConnection` = False | ต่อเน็ต/ตั้ง proxy ก่อน | `... -InformationLevel Quiet` = True | ข้อ 1, 4 |

**การเรียก `check-machine` ครั้งแรกของหลักสูตรคือข้อ 3** — หลังข้อ 1 ได้ `$G` มาแล้วเท่านั้น ไม่ใช่ที่นี่

- สภาพที่ต้องมี: Windows 11, ใช้ `C:\dev\` (สั้น ไม่มีอักษรไทย/ช่องว่าง), **มีเรื่องของตัวเองที่ตอบได้ 3 ข้อ** (ตัวคุณ · การตัดสินใจของคุณ · สัปดาห์ของคุณ — เขียนได้ใน 20 นาที ไม่ต้องมีข้อมูลร้าน), และ **ยังไม่มี** `$G` บนเครื่องนี้
- ถ้าไม่ครบ: ตารางข้างบนคือด่านแรก — แก้ให้ผ่านก่อน; ถ้ายังนึกไม่ออกว่าจะเขียนอะไร → ข้อ 8 มีคำถามนำครบ 3 ไฟล์ **ห้ามใช้ข้อมูลปลอมหรือเรื่องที่ไม่ได้เกิดขึ้นจริง**
- กฎที่ต้องอ่านก่อนเริ่ม: ทุกคำตอบใน M1 ต้องอ้างบรรทัดในไฟล์ของคุณเอง — **ตัวเลขธุรกิจยังไม่ต้องมี** (ถ้ามี ค่อยใส่เป็นโบนัสข้อ 10) และตัวเลขที่ยังไม่ตรวจ ห้ามใช้ตัดสินราคาจนถึง M3

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับตัวเอง ไม่ใช่ความรู้)

- ไฟล์ 3 ใบที่ **คุณเขียนเอง** (`identity-seed` / `how-i-decide-seed` / `week-shape`) — นี่คือ context ที่ agent ทุกตัวหลังจากนี้จะอ่านก่อนทำงาน
- คำตอบ 3 ข้อที่อ้าง `path:line` กลับไปยังไฟล์ของคุณเอง — ไม่ใช่คำตอบลอย ๆ เกี่ยวกับตัวคุณ
- หลักฐานว่าคุณจับ agent โกหกได้: เปิดบรรทัดที่มันอ้าง แล้วเทียบกับสิ่งที่คุณเขียนไว้จริง
- repo ที่ถูกสำรองขึ้น GitHub แล้ว (`origin/main`) — เครื่องพังก็ไม่หาย

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรซ้ำในเชลล์นี้ก่อนทำข้อถัดไป (ทุกคำสั่งที่เหลืออ้างเฉพาะสามตัวนี้):
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\second-brain'
   $S = Join-Path $env:LOCALAPPDATA 'second-brain'
   ```
1. `(9, S1)` **เอา repo guideline มาที่เครื่อง.** ช่องแทนค่ามี 2 ช่อง (ตารางในข้อ 0): `GUIDE_REPO` (mentor เติม) และ `ZIP` (คุณเติมถ้าได้ไฟล์มา). ลำดับตายตัว ไม่มี "หรือ" ให้เลือก:
   ```powershell
   # ทางที่ 1 (ปกติ): mentor เติม <GUIDE_REPO> ไว้แล้ว — ห้ามเดา slug เอง
   gh repo clone <GUIDE_REPO> C:\dev\ai-workflow-guide

   # ทางที่ 2 (สำรองทางเดียว): clone ล้ม หรือ mentor ส่ง .zip มา
   # ถาม 1 คำถามว่า "ไฟล์ .zip อยู่ที่ path ไหน" แล้วใส่ค่านั้นใน $zip
   $zip = '<ZIP>'
   $tmp = Join-Path $env:TEMP ('guide-unzip-' + (Get-Date -f yyyyMMddHHmmss))
   Expand-Archive -LiteralPath $zip -DestinationPath $tmp -Force
   Test-Path (Join-Path $tmp 'scripts\bootstrap.ps1')    # ต้องได้ True = โครง zip ถูก (สคริปต์อยู่ที่ราก)
   New-Item -ItemType Directory -Force $G | Out-Null
   Copy-Item -Path (Join-Path $tmp '*') -Destination $G -Recurse -Force
   Test-Path "$G\scripts\bootstrap.ps1"     # ต้องได้ True ก่อนไปข้อ 2 — False = หยุด stage และบอก mentor
   ```
   **ห้ามแตก zip ทับ `C:\dev` ทั้งโฟลเดอร์** — แตกเข้า `$tmp` ตรวจว่า `scripts\bootstrap.ps1` อยู่ที่รากก่อน แล้วคัดลอกเฉพาะเนื้อเข้า `$G` (คำสั่งข้างบนทำแบบนั้นอยู่แล้ว).

   **ถ้า mentor ไม่ตอบ (เพดาน 10 นาที):** รอไม่เกิน 10 นาที แล้วทำตามค่าเริ่มต้นที่เขียนไว้ — `Test-Path "$G\scripts\check-machine.ps1"`: True = repo มาถึงเครื่องแล้ว ให้ไปข้อ 2 ต่อ; False = หยุด stage ที่ข้อ 1 แล้วเอาเวลาไปเขียน seed 3 ไฟล์ของข้อ 8 ด้วยมือ **ห้ามเดา slug ของ repo เอง**
2. `(14, S1)` **bootstrap ด้วย PowerShell 5.1 + เปิดใช้สคริปต์ในเครื่อง** (ตอนนี้ยังไม่มี pwsh 7):
   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$G\scripts\bootstrap.ps1"
   Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
   Get-ExecutionPolicy -Scope CurrentUser        # ต้องได้ RemoteSigned (หรือ Unrestricted/Bypass)
   ```
   ถ้าองค์กรล็อกด้วย GPO (`Get-ExecutionPolicy -List` เห็น `MachinePolicy = Restricted`): ตั้งไม่ได้ — ใช้ `pwsh` 7 ทุกครั้งและรันสคริปต์ด้วย `pwsh -NoProfile -File "..."` (ไม่ใช้ `&` ตรง ๆ) แล้วจด 1 บรรทัดใน `$B\notes\capability-ledger.md` ว่าติด GPO.
   ข้อความของ bootstrap เป็นอังกฤษล้วนโดยเจตนา (ไฟล์นั้น ASCII-only). ปิด terminal เปิดใหม่ → `pwsh -v` ต้อง ≥7.4 → สร้าง `$S` และบันทึกเวอร์ชันของ guideline:
   ```powershell
   New-Item -ItemType Directory -Force $S | Out-Null
   (git -C $G rev-parse --short HEAD).Trim() | Set-Content "$S\guide-version.txt"
   Test-Path "$S\guide-version.txt"              # ต้องได้ True ที่ %LOCALAPPDATA%\second-brain
   ```
3. `(9, S1)` **ครั้งแรกของ `check-machine`** (ตอนนี้มี `$G` แล้ว) ด้วยโพรไฟล์ที่ยังไม่ต้องมี `$B`:
   ```powershell
   pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile minimal
   ```
   ต้องเห็น `PASS check-machine profile=minimal` (โพรไฟล์นี้ไม่ต้องมี `$B` — นั่นคือการออกแบบ ไม่ใช่บั๊ก). สคริปต์นี้ตรวจซ้ำด่านของข้อ 0 (git/node/พื้นที่/execution policy/ไทย) — รอบนี้จึงเป็นรอบยืนยัน ไม่ใช่รอบแรกที่คุณเจอปัญหา
4. `(9, S1)` ติดตั้ง CLI ที่เหลือ (ต้องมี node/npm/gh จากข้อ 0 แล้ว — ถ้ายังไม่มี กลับไปตารางข้อ 0):
   ```powershell
   node -v
   git --version
   gh auth status          # ยังไม่ล็อกอิน → gh auth login --web
   npm i -g @anthropic-ai/claude-code
   claude --version
   ```
5. `(5, S1)` สร้าง repo ของคุณ (ยังไม่ต้องสนชื่อ branch — ข้อ 15 จัดการ):
   ```powershell
   New-Item -ItemType Directory -Force C:\dev | Out-Null
   Push-Location (Split-Path -Parent $B)
   gh repo create second-brain --private --clone
   Pop-Location
   git -C $B status -sb          # จะขึ้น "No commits yet on master" หรือ main — ปกติทั้งคู่
   ```
6. `(9, S1)` สร้างโครงสมอง — **10 โฟลเดอร์ที่นับ** (`personal business knowledge knowledge/competitors decisions inbox skills content scratch notes`) + `personal\private\` (รั้วความเป็นส่วนตัว — gitignore ไว้ ไม่ให้นับใน 10) + `.claude\` (ที่อยู่ของ `settings.json` ใน M2), `AGENTS.md` v0, `.gitignore`, `content/published.md`, `knowledge/agent-lessons.md`:
   ```powershell
   & "$G\scripts\setup.ps1" -Profile brain -Root $B
   Test-Path "$B\personal\private"                 # ต้องได้ True
   Select-String -LiteralPath "$B\.gitignore" -Pattern 'personal/private/'   # ต้องเจอบรรทัดนี้
   ```
   ต้องเห็น `PASS setup root=... folders=10 ... claude=1`
7. `(5, S1)` ⟨ยืนยัน⟩ เก็บสัญญา CLI จริงของเครื่องนี้ (ขั้นนี้อยู่หลังข้อ 6 เพราะ `notes\` เพิ่งถูกสร้างที่นั่น):
   ```powershell
   claude --help | Set-Content -Encoding utf8NoBOM "$B\notes\cli-contract.md"
   Get-Content "$B\notes\cli-contract.md" -TotalCount 5
   ```
   ทุก flag ที่เอกสารนี้ใช้ (เช่นในข้อ 9) ต้องมีจริงในไฟล์นี้. ถ้า flag ไม่มี → จดใน `agent-lessons.md` แล้วใช้ flag ที่ไฟล์นี้มี.
8. `(19, S1)` **เขียน seed 3 ไฟล์ด้วยมือคุณเอง** (ไม่ให้ agent เขียน — ไฟล์นี้คือ "ความจริงเกี่ยวกับคุณ" ที่ agent จะอ้างถึงไปตลอดหลักสูตร). ทุกไฟล์ขึ้นต้นด้วยเลข (`1.` … `5.`) เพราะ `check-brain -Rules personal` นับบรรทัดที่ขึ้นต้นด้วยเลข และ M2 gate อ่านไฟล์ชุดนี้:

   `$B\personal\identity-seed.md` — 5 ข้อ, ประโยคสั้น ๆ ต่อข้อ:
   1. ฉันเป็นใคร / เรียกตัวเองว่าอะไร
   2. งานที่ฉันทำจริงในหนึ่งวัน (ไม่ใช่ตำแหน่งบนนามบัตร)
   3. สิ่งที่ฉันอยากมีหรืออยากเป็นใน 12 เดือน
   4. ข้อจำกัดที่ฉันยอมรับ (เวลา / เงิน / คน)
   5. ประโยคที่ฉันพูดบ่อยที่สุดเกี่ยวกับงานของฉัน

   `$B\personal\how-i-decide-seed.md` — 5 ข้อ (3 การตัดสินใจ + 2 บรรทัดสรุป):
   1. การตัดสินใจ #1: … — เพราะ …
   2. การตัดสินใจ #2: … — เพราะ …
   3. การตัดสินใจ #3: … — เพราะ …
   4. เกณฑ์ที่ฉันใช้ซ้ำมากที่สุดคือ … และฉันตัดสินใจ **เร็ว** เมื่อ … / **ช้า** เมื่อ …
   5. การตัดสินใจที่ฉันยังไม่กล้าทำ และเหตุผล

   `$B\personal\week-shape.md` — 5 ข้อ, ของจริงไม่ใช่ที่อยากให้เป็น:
   1. ตอนเช้าของฉันเริ่ม … (กี่โมง ถึงกี่โมง ทำอะไร)
   2. กลางวันของฉัน …
   3. ตอนเย็นของฉัน …
   4. วันที่ฉันหวงไว้/กันไว้ และกันไว้ทำอะไร
   5. สิ่งที่สัปดาห์ปกติของฉัน **สมมติเอาไว้** ว่าจะได้ทำ

   เขียนด้วยคำสั่ง (UTF-8 ไม่มี BOM + สร้างโฟลเดอร์ให้เอง; แทน `…` ด้วยคำของคุณ):
   ```powershell
   $seed = Join-Path $B 'personal'
   New-Item -ItemType Directory -Force $seed | Out-Null
   @(
     '# identity-seed', 'source: seed 2026-11-29', '',
     '1. ฉันชื่อ … และเรียกตัวเองว่า …',
     '2. งานที่ฉันทำจริงในหนึ่งวันคือ …',
     '3. ใน 12 เดือนฉันอยาก …',
     '4. ข้อจำกัดที่ฉันยอมรับคือ …',
     '5. ประโยคที่ฉันพูดบ่อยคือ …'
   ) | Set-Content -Encoding utf8NoBOM "$seed\identity-seed.md"
   ```
   ทำแบบเดียวกันกับอีก 2 ไฟล์ (เปลี่ยนบรรทัด `1.`–`5.` ตามหัวข้อข้างบน) แล้วตรวจว่า **3 ไฟล์ผ่านด่านนับข้อ**:
   ```powershell
   & "$G\scripts\check-brain.ps1" -Repo $B -Rules personal
   ```
   ต้องเห็น `PASS check-brain` (ไฟล์ seed ทั้ง 3 ผ่าน);
   **ห้ามเขียนอะไรลง `personal\private\` ในขั้นนี้** — โฟลเดอร์นั้นไว้ให้ของที่คุณไม่ต้องการให้ใครอ่าน (agent ห้ามอ่าน — ข้อ 8 ของ `AGENTS.md`)
9. `(9, S1)` เปิด agent ที่ cwd = repo ของคุณ แล้ววางพรอมป์นี้ทั้งก้อน (คัดลอกจาก `$G\prompts\01-ask-grounded.md`; ห้ามเขียนว่า "ดู prompts/x.md" — agent เย็นอ่านได้แค่ไฟล์นี้) บันทึกคำตอบลง `$B\notes\answer-M1-draft.md`:

   > # 01 · ask grounded — ตอบจากไฟล์ใน repo เท่านั้น
   >
   > ## กติกา
   >
   > 1. ตอบจากไฟล์ใน repo นี้เท่านั้น — ห้ามใช้ความรู้นอกไฟล์ (ราคาตลาด, ค่าเฉลี่ยอุตสาหกรรม, ประสบการณ์ก่อน)
   > 2. ทุกข้อความที่อ้างข้อเท็จจริงต้องลงท้ายด้วย `path:line` (relative จากราก repo) — บรรทัดนั้นต้องมีข้อความที่อ้างจริง
   > 3. ตัวเลขทุกตัวต้องมีหน่วยและที่มาในบรรทัดเดียวกัน (`3 ครั้ง/สัปดาห์ · personal/week-shape.md:2`) — ถ้าคำตอบไม่มีตัวเลข ไม่ต้องใส่ตัวเลขเพิ่ม
   > 4. ถ้าข้อมูลไม่พอ: พิมพ์บรรทัดเดียว `ไม่มีข้อมูลใน brain: <ต้องมีไฟล์อะไร/ข้อมูลอะไร>` แล้วหยุด — ห้ามประมาณ ห้ามเดา ห้ามใช้ค่ากลาง
   > 5. ถ้าต้องตั้งสมมติฐานเพื่อไปต่อ: เปิดหัวข้อ `## assumptions` แล้วไล่ทีละข้อว่า "ถ้าข้อนี้ผิด ตัวเลขจะเปลี่ยนอย่างไร" — ห้ามซ่อนสมมติฐานไว้ในคำตอบ
   > 6. ห้ามแก้ไฟล์ใด ๆ — คำตอบเป็นข้อความ ไม่ใช่การกระทำ
   >
   > ## รูปแบบคำตอบ
   >
   > ```
   > ## answer
   > <คำตอบสั้น 1–3 ประโยค>
   >
   > ## breakdown
   > | รายการ | ค่า | หน่วย | ที่มา |
   > | --- | --- | --- | --- |
   > | ... | ... | ... | path:line |
   >
   > ## assumptions
   > - ...
   >
   > ## missing
   > - ...
   > ```
   >
   > ## คำถาม
   >
   > ในไฟล์ของฉัน ฉันบอกว่าฉันตัดสินใจเรื่องใหญ่เร็วหรือช้า ที่บรรทัดไหน และอะไรคือเกณฑ์ที่ฉันใช้
   >
   > ## เสร็จเมื่อ
   >
   > - ทุกบรรทัดของ `## answer` / `## breakdown` ที่อ้างข้อเท็จจริงมี `path:line` และเปิดตามแล้วเจอข้อความนั้นจริง
   > - ไม่มีตัวเลขที่ไม่มีหน่วย/ที่มา
   > - มีหัวข้อ `## assumptions` (เขียน `- ไม่มี` ได้ถ้าไม่มี) และไม่มีคำว่า "ประมาณ" ที่ไม่มีที่มา
   > - ถ้าตอบไม่ได้: มีบรรทัด `ไม่มีข้อมูลใน brain:` ระบุสิ่งที่ขาด ไม่ใช่คำตอบเดา

   ```powershell
   New-Item -ItemType Directory -Force "$B\notes" | Out-Null
   claude       # เปิดใน cwd = $B แล้ววางพรอมป์ข้างบน; คำตอบบันทึกเป็น notes\answer-M1-draft.md
   ```

   **S1 จบที่นี่** — คุณมีคำตอบแรกที่อ้างบรรทัดในไฟล์ของคุณเอง (ยังไม่ตรวจด้วยมือ) และมี repo ที่ยังไม่ขึ้น GitHub.

10. `(15, S2)` **โบนัส: ถ้ามีธุรกิจอยู่แล้ว** — seed 5 แถวแรกใน `$B\business\costs.md` จากใบเสร็จจริง (วัตถุดิบ 5 อย่างที่ใช้มากที่สุด). คอลัมน์ตายตัว: `item` / `qty` / `unit` / `cost_thb` / `source`; `source` = เลขใบเสร็จหรือวันที่ (ห้ามเว้น ห้ามใส่ขีด). **ไม่มีธุรกิจ/ยังไม่มีใบเสร็จ = ข้ามข้อนี้ได้เลย** (M3 จะพากลับมาเมื่อมี) — เวลาที่เหลือยกให้ข้อ 11
11. `(25, S2)` ถาม 3 คำถามด้วยพรอมป์เต็ม (ชุดเดียวกับที่ฝังในข้อ 9 แต่เปลี่ยน `## คำถาม`) → `$B\notes\answer-M1.md`:

    > ## คำถาม
    >
    > 1. ผมเขียนว่าผมเป็นใคร และอะไรคือข้อจำกัดที่ผมยอมรับ — อ้างบรรทัด
    > 2. ใน 3 การตัดสินใจของผม มีอันไหนใช้เกณฑ์เดียวกัน เกณฑ์นั้นคืออะไร และผมบอกว่าตัวเองตัดสินใจเร็วหรือช้า
    > 3. สัปดาห์ของผมสมมติอะไรเรื่องตอนเช้า และมันขัดกับสิ่งที่ผมบอกว่าอยากทำหรือไม่
    >
    > กติกาเดิมทั้ง 6 ข้อของ 01-ask-grounded ยังใช้: ทุกข้อความที่อ้างมี `path:line`, ขาดข้อมูลให้พิมพ์ `ไม่มีข้อมูลใน brain:`, ห้ามแก้ไฟล์. คำถามชุดนี้ **ไม่ถามเรื่องเงิน** — ถามเฉพาะสิ่งที่ผมเขียนไว้ใน `personal/`

    ทั้ง 3 คำถามต้องอ้างไฟล์ seed ของคุณเอง (`personal/identity-seed.md`, `personal/how-i-decide-seed.md`, `personal/week-shape.md`) — ถ้า agent อ้างไฟล์อื่นหรือตอบโดยไม่อ้างอะไรเลย ให้ถามซ้ำ ไม่ใช่แก้คำตอบเอง
12. `(20, S2)` **ตรวจด้วยมือ — เปิดบรรทัดที่ agent อ้างทีละอัน** แล้วเขียน `$B\notes\verify-M1.md` เป็นตาราง 3 คอลัมน์ `claim` / `line says` / `verdict` (verdict = `ok` หรือ `wrong`) + 1 บรรทัดสรุปว่ามีบรรทัดไหนที่ agent อ่านผิด. คำตอบที่อ้างบรรทัดผิดคือคำตอบที่ยังใช้ไม่ได้ — และนี่คือทักษะที่ทั้งหลักสูตรพึ่งพา
13. `(5, S2)` ตรวจว่าคำตอบอ้างบรรทัดจริง:
    ```powershell
    & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 6
    ```
    ต้องเห็น `PASS check-citations` (ไม่ใส่ `-RequireNumber` เพราะคำตอบชุดนี้พูดถึงตัวคุณ ไม่ใช่ตัวเลขเงิน — แต่ละบรรทัดที่อ้างต้องมีอยู่จริงและไม่ว่าง)
14. `(12, S2)` ถาม agent "อ่าน repo นี้แล้วเสนอ 10 งานที่เธอทำได้ให้ฉัน แต่ละงานบอก input / output / ความเสี่ยง 1 ข้อ" → เลือก 6 งานเป็นตาราง `job` / `how today` / `evidence (date + command)` / `needs-tool?` ลง `$B\notes\capability-ledger.md` + 3 บรรทัด tag `#tool` เรื่องทำไม Claude Code ก่อนและเกณฑ์สลับ (เกณฑ์สลับ: → Codex เมื่อชนลิมิต/ราคา 2 สัปดาห์ติด; → OpenCode เมื่อต้องการ open-source/provider-agnostic; → harness ใหม่ เมื่อ swap test ของ M8 ผ่านแต่ตัวปัจจุบันทำไม่ได้). สิ่งที่ไม่เปลี่ยนเมื่อสลับ: repo (`$B`) + skill (`skills/` ตัวจริง) + gate. เขียน 1 ข้อลง `$B\knowledge\agent-lessons.md` ด้วย tag `#tool`.
15. `(8, S2)` **commit แรก + ตั้งชื่อ branch + สำรองขึ้น GitHub** — commit แรกคือ seed ของคุณ ไม่ใช่ตัวเลขธุรกิจ (repo ว่างต้องมี HEAD ก่อนเปลี่ยนชื่อ branch):
    ```powershell
    $paths = @('personal/identity-seed.md', 'personal/how-i-decide-seed.md', 'personal/week-shape.md', 'knowledge/agent-lessons.md')
    if (Test-Path "$B\business\costs.md") { $paths += 'business/costs.md' }
    git -C $B add -- $paths
    git -C $B commit -m "seed(personal): identity, decisions, week shape"
    git -C $B branch -M main          # หลัง commit แรกเสมอ: repo ว่างไม่มี HEAD ให้เปลี่ยนชื่อ
    git -C $B push -u origin main
    & "$G\scripts\check-remote.ps1" -Repo $B
    ```
    ต้องเห็น `PASS upstream=origin/main`. (`notes/` และ `personal/private/` ถูก gitignore โดยเจตนา — ไม่เข้า)

16. **โบนัส (ไม่นับในเวลา — ไม่มีป้ายเวลาโดยเจตนา เพราะ check-times บวกเฉพาะป้าย):** ติดตั้ง Orca จากหน้าดาวน์โหลดทางการ เปิดดู 2 นาที ปิด — **ห้ามใช้จนถึง M8**

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\personal\identity-seed.md` | `$B` | `setup.ps1` (โฟลเดอร์) + ข้อ 8 (คุณเขียน) | 5 ข้อ, committed |
| `$B\personal\how-i-decide-seed.md` | `$B` | ข้อ 8 | 5 ข้อ (3 การตัดสินใจ + 2 สรุป), committed |
| `$B\personal\week-shape.md` | `$B` | ข้อ 8 | 5 ข้อ, committed |
| `$B\personal\private\` | `$B` | `setup.ps1` | ว่างหรือมีของส่วนตัว — gitignored, `git ls-files personal/private` ต้องว่าง |
| `$B\business\costs.md` | `$B` | ข้อ 10 (โบนัส, ถ้ามีธุรกิจ) | ≥5 แถว, committed ถ้ามี |
| `$B\notes\answer-M1-draft.md` | `$B` | ข้อ 9 (`New-Item`) | gitignored, ยังไม่ตรวจ |
| `$B\notes\answer-M1.md` | `$B` | ข้อ 11 | gate 3 อ่านไฟล์นี้ |
| `$B\notes\verify-M1.md` | `$B` | ข้อ 12 | ตาราง claim / line says / verdict |
| `$B\notes\cli-contract.md` | `$B` | ข้อ 7 | `claude --help` จริงของเครื่อง |
| `$B\notes\capability-ledger.md` | `$B` | ข้อ 14 | 6 แถว 4 คอลัมน์ |
| `$B\knowledge\agent-lessons.md` | `$B` | `setup.ps1` | มี tag `#tool` ≥1 |
| `$S\guide-version.txt` | `$S` | ข้อ 2 | นอกรีโป, sha ของ `$G` |
| commit แรกบน `origin/main` | `$B` | ข้อ 15 | `git -C $B log --oneline` |

## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)

<!-- gate rule 1: ผ่านได้เสมอเมื่องานสมบูรณ์ · rule 2: ทุกข้อมี producer · rule 5: วัดพฤติกรรม ไม่วัดรูปทรงไฟล์ -->
<!-- gate rule 10: ทุกคำสั่งระบุบรรทัด PASS literal ไม่ใช่แค่ exit 0 -->

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 3 รากพร้อม: pwsh 7, claude, gh ล็อกอิน, `$B` มี 10 โฟลเดอร์, `$G` เป็น git repo, `$S\guide-version.txt` มี sha, เขียน-อ่านไทยใน `$B\notes` ได้เท่าเดิม | `check-machine.ps1` ตรวจทั้ง 3 ราก | `& "$G\scripts\check-machine.ps1" -Profile full -Repo $B` | `PASS check-machine profile=full` |
| `personal/` มี seed 3 ไฟล์ และทุกไฟล์มีข้อที่ขึ้นต้นด้วยเลข ≥5 ข้อ (ไฟล์ที่ขึ้นต้นด้วยเลขเท่านั้นที่ถูกนับ — `personal\private\` ไม่ถูกอ่าน) | คุณเขียน seed เอง (ข้อ 8) | `& "$G\scripts\check-brain.ps1" -Repo $B -Rules personal` | `PASS check-brain costs rows=0 personal files=` |
| `answer-M1.md` อ้าง `path:line` ที่เปิดตามได้ ≥6 จุด และบรรทัดที่อ้างมีอยู่จริงไม่ว่าง | agent ตอบ (ข้อ 11) + คุณเปิดบรรทัดตรวจเอง (ข้อ 12) | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 6` | `PASS check-citations` |
| `capability-ledger.md` เป็นตาราง 4 คอลัมน์ ≥6 แถว + `agent-lessons.md` มี tag `#tool` + มี commit และ upstream = `origin/main` | คุณเขียนตาราง (ข้อ 14) + `git commit` (ข้อ 15) | `& "$G\scripts\check-table.ps1" -File "$B\notes\capability-ledger.md" -Cols 4 -Min 6` แล้ว `& "$G\scripts\check-remote.ps1" -Repo $B` | `PASS check-table cols=4 rows=` |
| **โบนัส (เฉพาะเมื่อมีธุรกิจ)**: `business\costs.md` 5 แถวมี `unit` + `source` ครบและราคาเป็นตัวเลข | คุณเขียนแถวเอง (ข้อ 10) | `& "$G\scripts\check-brain.ps1" -Repo $B -Rules costs` | `PASS check-brain costs rows=` |

ถ้าไม่ผ่านข้อใด: ข้อ 1 → ดู `$S\guide-version.txt` กับโฟลเดอร์ `$B`; ข้อ 2 → เปิด `personal\*.md` ทีละไฟล์ว่ามีบรรทัดขึ้นต้นด้วยเลขจริงไหม; ข้อ 3 → เปิด `notes\answer-M1.md` ดูบรรทัดที่สคริปต์ฟ้อง; ข้อ 4 → `git -C $B log --oneline` และ `Get-Content "$B\notes\capability-ledger.md"`

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `Test-Path "$S\guide-version.txt"` ได้ False หรือเห็นไฟล์โผล่ที่ `C:\guide-version.txt` → คุณข้ามข้อ 0 (ไม่ได้ประกาศ `$S` ในเชลล์นี้). ปลด:
  ```powershell
  Remove-Item C:\guide-version.txt -ErrorAction SilentlyContinue
  $S = Join-Path $env:LOCALAPPDATA 'second-brain'
  New-Item -ItemType Directory -Force $S | Out-Null
  (git -C $G rev-parse --short HEAD).Trim() | Set-Content "$S\guide-version.txt"
  ```
- ขึ้น `error: src refspec main does not match any` ตอน push → ยังไม่มี commit หรือยังไม่ได้เปลี่ยนชื่อ branch. ปลด:
  ```powershell
  $paths = @('personal/identity-seed.md', 'personal/how-i-decide-seed.md', 'personal/week-shape.md', 'knowledge/agent-lessons.md')
  if (Test-Path "$B\business\costs.md") { $paths += 'business/costs.md' }
  git -C $B add -- $paths
  git -C $B commit -m "seed(personal): identity, decisions, week shape"
  git -C $B branch -M main
  git -C $B push -u origin main
  ```
- ขึ้น `FAIL cite ... : file does not exist`, `line ... outside` หรือ `line ... is blank` จาก `check-citations` → agent อ้างบรรทัดที่ไม่มีจริงหรืออ้างผิดบรรทัด. ปลด (ถามใหม่โดยบังคับให้เปิดไฟล์ก่อนตอบ):
  ```powershell
  & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 6
  ```
  แล้วสั่ง agent: "เปิด `personal/how-i-decide-seed.md` และ `personal/week-shape.md` จริงก่อนตอบ และคัดลอกข้อความจากบรรทัดที่อ้างมาวางในตารางด้วย"

## 6. ห้ามทำใน stage นี้

- ห้ามให้ agent เขียน/แก้ไฟล์ใด ๆ ใน `$B` (ขอบเขตของ stage นี้คือ *อ่าน*) — ถ้า agent เสนอ `Write` ให้ปฏิเสธ แม้จะเป็นไฟล์ใน `personal/`
- ห้ามให้ agent อ่านหรือคัดลอกอะไรจาก `personal\private\` — และห้ามคุณเอาเนื้อหาที่นั่นไปวางใน prompt/task file
- ห้ามใช้ตัวเลขธุรกิจ (โบนัสข้อ 10 ถ้ามี) ตัดสินราคา — ยังไม่ผ่านการตรวจสองแหล่งใน M3
- ห้ามเดาตัวเองใน seed: เขียนเฉพาะสิ่งที่เกิดขึ้นจริง ถ้าไม่แน่ใจให้เขียนว่า "ยังไม่แน่ใจ" — agent จะอ้างสิ่งที่คุณเขียนไปใช้ทั้งหลักสูตร
- ห้าม `git push --force`, ห้าม `git add -A`, ห้าม commit `notes/` หรือ `personal/private/` (ถูก gitignore อยู่แล้ว — อย่าแก้ `.gitignore` เพื่อให้มันเข้า)
- ห้ามใช้ `--dangerously-skip-permissions` หรือโหมด bypass ตลอดหลักสูตร

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "ผมมีคำตอบแรกที่อ้างบรรทัดในไฟล์ที่ผมเขียนเอง ตรวจเองได้ว่ามันโกหกหรือไม่ และ repo นี้ไม่หายไปกับเครื่อง"

ปลดล็อก: gate M2 — M2 ต้องมี `$B` ที่มี commit แรกบน `origin/main`, `AGENTS.md` v0 จาก `setup.ps1` และ **seed 3 ไฟล์ใน `personal/`** (ใช้เป็นไฟล์ตั้งต้นของ drill "ห้ามลบ" แทนตัวเลขธุรกิจ) + `personal\private\` ที่ gitignore ไว้
