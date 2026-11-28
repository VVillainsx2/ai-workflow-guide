---
stage: 1
title: อ่าน — คำตอบแรกที่ตรวจเองได้
boundary: agent อ่านไฟล์ของร้าน (ยังไม่เขียนอะไร)
prereq: []
time_h: 3.0
sessions: [90, 90]
payoff_at: S2
artifact: $B\business\costs.md + $B\notes\answer-M1.md + commit แรกบน origin/main
---

# M1 · อ่าน: คำตอบแรกที่ตรวจเองได้

<!-- โครงเดียวกับ templates/stage-file.md (design §2.1) — ห้ามลบหัวข้อ.
cold-agent test: วางเฉพาะไฟล์นี้ใน session ใหม่ ต้องเริ่มงานได้ทันทีโดยไม่ถามอะไรที่ไม่มีในไฟล์ -->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\cafe-brain'
$S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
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

- สภาพที่ต้องมี: Windows 11, ใช้ `C:\dev\` (สั้น ไม่มีอักษรไทย/ช่องว่าง), มีข้อมูลร้านจริงในมืออย่างน้อย เมนู+ราคา และใบเสร็จ/ต้นทุน 5 อย่าง, และ **ยังไม่มี** `$G` บนเครื่องนี้
- ถ้าไม่ครบ: ตารางข้างบนคือด่านแรก — แก้ให้ผ่านก่อน; ถ้าข้อมูลร้านไม่ครบ → ทำข้อ 8 ด้วย 3 วัตถุ (ยังได้ตัวเลข) **ห้ามใช้ข้อมูลปลอมหรือราคาจากความจำ**
- กฎที่ต้องอ่านก่อนเริ่ม: ตัวเลขจาก S1 คือ **ตัวเลขที่ยังไม่ตรวจ** ห้ามใช้ตัดสินราคา — ใช้ได้หลังผ่านข้อ 12 เท่านั้น

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน ไม่ใช่ความรู้)

- ต้นทุนวัตถุดิบต่อแก้วของลาเต้ร้อน 16 oz จากใบเสร็จจริงของร้าน ไม่ใช่ค่าเฉลี่ยอุตสาหกรรม
- food-cost % ของเมนูนั้นที่ราคาขายจริง และวัตถุดิบ 3 อย่างที่กินเงินต่อแก้วมากที่สุด
- ตัวเลขชุดเดียวกันที่ **คุณบวกเองแล้วตรงกัน** (delta ≤1 บาท) จึงเอาไปตั้งราคาได้
- repo ร้านที่ถูกสำรองขึ้น GitHub แล้ว (`origin/main`) — เครื่องพังก็ไม่หาย

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรซ้ำในเชลล์นี้ก่อนทำข้อถัดไป (ทุกคำสั่งที่เหลืออ้างเฉพาะสามตัวนี้):
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\cafe-brain'
   $S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
   ```
1. `(10, S1)` **เอา repo guideline มาที่เครื่อง.** ช่องแทนค่ามี 2 ช่อง (ตารางในข้อ 0): `GUIDE_REPO` (mentor เติม) และ `ZIP` (คุณเติมถ้าได้ไฟล์มา). ลำดับตายตัว ไม่มี "หรือ" ให้เลือก:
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

   **ถ้า mentor ไม่ตอบ (เพดาน 10 นาที):** รอไม่เกิน 10 นาที แล้วทำตามค่าเริ่มต้นที่เขียนไว้ — `Test-Path "$G\scripts\check-machine.ps1"`: True = repo มาถึงเครื่องแล้ว ให้ไปข้อ 2 ต่อ; False = หยุด stage ที่ข้อ 1 แล้วเอาเวลาไปเตรียมข้อมูลร้าน (ใบเสร็จ/เมนูให้ครบ 5 วัตถุ) **ห้ามเดา slug ของ repo เอง**
2. `(17, S1)` **bootstrap ด้วย PowerShell 5.1 + เปิดใช้สคริปต์ในเครื่อง** (ตอนนี้ยังไม่มี pwsh 7):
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
   Test-Path "$S\guide-version.txt"              # ต้องได้ True ที่ %LOCALAPPDATA%\cafe-brain
   ```
3. `(10, S1)` **ครั้งแรกของ `check-machine`** (ตอนนี้มี `$G` แล้ว) ด้วยโพรไฟล์ที่ยังไม่ต้องมี `$B`:
   ```powershell
   pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile minimal
   ```
   ต้องเห็น `PASS check-machine profile=minimal` (โพรไฟล์นี้ไม่ต้องมี `$B` — นั่นคือการออกแบบ ไม่ใช่บั๊ก). สคริปต์นี้ตรวจซ้ำด่านของข้อ 0 (git/node/พื้นที่/execution policy/ไทย) — รอบนี้จึงเป็นรอบยืนยัน ไม่ใช่รอบแรกที่คุณเจอปัญหา
4. `(10, S1)` ติดตั้ง CLI ที่เหลือ (ต้องมี node/npm/gh จากข้อ 0 แล้ว — ถ้ายังไม่มี กลับไปตารางข้อ 0):
   ```powershell
   node -v
   git --version
   gh auth status          # ยังไม่ล็อกอิน → gh auth login --web
   npm i -g @anthropic-ai/claude-code
   claude --version
   ```
5. `(5, S1)` สร้าง repo ร้าน (ยังไม่ต้องสนชื่อ branch — ข้อ 15 จัดการ):
   ```powershell
   New-Item -ItemType Directory -Force C:\dev | Out-Null
   Push-Location (Split-Path -Parent $B)
   gh repo create cafe-brain --private --clone
   Pop-Location
   git -C $B status -sb          # จะขึ้น "No commits yet on master" หรือ main — ปกติทั้งคู่
   ```
6. `(10, S1)` สร้างโครงสมองของร้าน — **10 โฟลเดอร์** (`personal business knowledge knowledge/competitors decisions inbox skills content scratch notes`) + `.claude\` (ที่อยู่ของ `settings.json` ใน M2), `AGENTS.md` v0, `.gitignore`, `content/published.md`, `knowledge/agent-lessons.md`:
   ```powershell
   & "$G\scripts\setup.ps1" -Profile brain -Root $B
   ```
   ต้องเห็น `PASS setup root=... folders=10 ... claude=1`
7. `(5, S1)` ⟨ยืนยัน⟩ เก็บสัญญา CLI จริงของเครื่องนี้ (ขั้นนี้อยู่หลังข้อ 6 เพราะ `notes\` เพิ่งถูกสร้างที่นั่น):
   ```powershell
   claude --help | Set-Content -Encoding utf8NoBOM "$B\notes\cli-contract.md"
   Get-Content "$B\notes\cli-contract.md" -TotalCount 5
   ```
   ทุก flag ที่เอกสารนี้ใช้ (เช่นในข้อ 9) ต้องมีจริงในไฟล์นี้. ถ้า flag ไม่มี → จดใน `agent-lessons.md` แล้วใช้ flag ที่ไฟล์นี้มี.
8. `(11, S1)` **seed 5 แถว** ใน `$B\business\costs.md` — เฉพาะวัตถุดิบ 5 อย่างที่ใช้มากที่สุดในเมนูที่ขายดีที่สุด. คอลัมน์ตายตัว: `item` / `qty` / `unit` / `cost_thb` / `source`; `source` = เลขใบเสร็จหรือวันที่ (ห้ามเว้น ห้ามใส่ขีด). 5 แถวนี้พอสำหรับตัวเลขแรก; S2 ขยายเป็น 12.
9. `(10, S1)` เปิด agent ที่ cwd = repo ร้าน แล้ววางพรอมป์นี้ทั้งก้อน (คัดลอกจาก `$G\prompts\01-ask-grounded.md`; ห้ามเขียนว่า "ดู prompts/x.md" — agent เย็นอ่านได้แค่ไฟล์นี้) บันทึกคำตอบลง `$B\notes\answer-M1-draft.md`:

   > # 01 · ask grounded — ตอบจากไฟล์ใน repo เท่านั้น
   >
   > ## กติกา
   >
   > 1. ตอบจากไฟล์ใน repo นี้เท่านั้น — ห้ามใช้ความรู้นอกไฟล์ (ราคาตลาด, ค่าเฉลี่ยอุตสาหกรรม, ประสบการณ์ก่อน)
   > 2. ทุกข้อความที่อ้างข้อเท็จจริงต้องลงท้ายด้วย `path:line` (relative จากราก repo) — บรรทัดนั้นต้องมีข้อความที่อ้างจริง
   > 3. ตัวเลขทุกตัวต้องมีหน่วยและที่มาในบรรทัดเดียวกัน (`12.50 บาท/กรัม · business/costs.md:8`)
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
   > ลาเต้ร้อน 16 oz ต้นทุนวัตถุดิบต่อแก้วเท่าไร แยกบรรทัด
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

   **S1 จบที่นี่** — คุณได้ตัวเลขหนึ่งตัวจากข้อมูลของตัวเอง (ยังไม่ตรวจ) และถูกห้ามใช้ตัดสินราคาจนกว่าจะผ่านข้อ 12.

10. `(20, S2)` **ขยายเป็น 12 แถว** ใน `$B\business\costs.md` (วัตถุดิบที่เหลือซึ่งปรากฏในเมนูขายดี) — ทุกแถวมี `source`
11. `(20, S2)` ถาม 3 คำถามด้วยพรอมป์เต็ม (ชุดเดียวกับที่ฝังในข้อ 9 แต่เปลี่ยน `## คำถาม`) → `$B\notes\answer-M1.md`:

    > ## คำถาม
    >
    > 1. ลาเต้ร้อน 16 oz ต้นทุนวัตถุดิบต่อแก้วเท่าไร แยกบรรทัด
    > 2. ราคาขาย 85 บาท คิดเป็น food cost กี่เปอร์เซ็นต์ (แสดงสูตร)
    > 3. วัตถุดิบ 3 อย่างที่กินเงินต่อแก้วมากสุด เรียงจากมากไปน้อย พร้อมตัวเลขและที่มา
    >
    > กติกาเดิมทั้ง 6 ข้อของ 01-ask-grounded ยังใช้: ทุกตัวเลขมีหน่วย + `path:line`, ขาดข้อมูลให้พิมพ์ `ไม่มีข้อมูลใน brain:`, ห้ามแก้ไฟล์.

    `85` คือราคาจริงของร้านคุณ — แทนด้วยราคาจริงก่อนส่ง (ห้ามใช้ค่าตัวอย่างนี้ถ้าไม่ตรง).
12. `(20, S2)` **ตรวจด้วยมือ** — เครื่องคิดเลขหรือ Excel: บวกต้นทุนเองทุกบรรทัด แล้วเขียน `$B\notes\verify-M1.md` เป็นตาราง 3 คอลัมน์ `agent` / `mine` / `delta` + 1 บรรทัดว่า delta มาจากไหน. ตัวเลขที่ยังไม่ตรงกันคือตัวเลขที่ยังใช้ไม่ได้.
13. `(5, S2)` ตรวจว่าคำตอบอ้างบรรทัดจริง:
    ```powershell
    & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 4 -RequireNumber
    ```
    ต้องเห็น `PASS check-citations` (`-RequireNumber` เปิดได้เพราะคำตอบชุดนี้เป็นเรื่องเงิน — ทุกบรรทัดที่อ้างต้องมีตัวเลข)
14. `(10, S2)` ถาม agent "อ่าน repo นี้แล้วเสนอ 10 งานที่เธอทำได้ให้ร้านนี้ แต่ละงานบอก input / output / ความเสี่ยง 1 ข้อ" → เลือก 6 งานเป็นตาราง `job` / `how today` / `evidence (date + command)` / `needs-tool?` ลง `$B\notes\capability-ledger.md` + 3 บรรทัด tag `#tool` เรื่องทำไม Claude Code ก่อนและเกณฑ์สลับ (เกณฑ์สลับ: → Codex เมื่อชนลิมิต/ราคา 2 สัปดาห์ติด; → OpenCode เมื่อต้องการ open-source/provider-agnostic; → harness ใหม่ เมื่อ swap test ของ M8 ผ่านแต่ตัวปัจจุบันทำไม่ได้). สิ่งที่ไม่เปลี่ยนเมื่อสลับ: repo (`$B`) + skill (`skills/` ตัวจริง) + gate. เขียน 1 ข้อลง `$B\knowledge\agent-lessons.md` ด้วย tag `#tool`.
15. `(7, S2)` **commit แรก + ตั้งชื่อ branch + สำรองขึ้น GitHub** — ลำดับนี้สำคัญ:
    ```powershell
    git -C $B add business/costs.md knowledge/agent-lessons.md
    git -C $B commit -m "seed(business): costs with units and sources"
    git -C $B branch -M main          # หลัง commit แรกเสมอ: repo ว่างไม่มี HEAD ให้เปลี่ยนชื่อ
    git -C $B push -u origin main
    & "$G\scripts\check-remote.ps1" -Repo $B
    ```
    ต้องเห็น `PASS upstream=origin/main`. (`notes/` ถูก gitignore โดยเจตนา — ไม่เข้า)

16. **โบนัส (ไม่นับในเวลา — ไม่มีป้ายเวลาโดยเจตนา เพราะ check-times บวกเฉพาะป้าย):** ติดตั้ง Orca จากหน้าดาวน์โหลดทางการ เปิดดู 2 นาที ปิด — **ห้ามใช้จนถึง M8**

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\business\costs.md` | `$B` | `setup.ps1` | ≥12 แถว, committed + pushed |
| `$B\notes\answer-M1-draft.md` | `$B` | ข้อ 9 (`New-Item`) | gitignored, ตัวเลขยังไม่ตรวจ |
| `$B\notes\answer-M1.md` | `$B` | ข้อ 11 | gate 3 อ่านไฟล์นี้ |
| `$B\notes\verify-M1.md` | `$B` | ข้อ 12 | ตาราง agent / mine / delta |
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
| `costs.md` มีหัวตารางที่มี `cost_thb`, ทุกแถวมี `unit` + `source` และราคาเป็นตัวเลข | คุณเขียนแถวเอง (ข้อ 8, 10) | `& "$G\scripts\check-brain.ps1" -Repo $B -Rules costs` | `PASS check-brain costs rows=` |
| `answer-M1.md` อ้าง `path:line` ที่เปิดตามได้ ≥4 จุด และทุกบรรทัดที่อ้างมีตัวเลข | agent ตอบ (ข้อ 11) + คุณตรวจมือ (ข้อ 12) | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 4 -RequireNumber` | `PASS check-citations` |
| `capability-ledger.md` เป็นตาราง 4 คอลัมน์ ≥6 แถว + `agent-lessons.md` มี tag `#tool` + มี commit และ upstream = `origin/main` | คุณเขียนตาราง (ข้อ 14) + `git commit` (ข้อ 15) | `& "$G\scripts\check-table.ps1" -File "$B\notes\capability-ledger.md" -Cols 4 -Min 6` แล้ว `& "$G\scripts\check-remote.ps1" -Repo $B` | `PASS check-table cols=4 rows=` |

ถ้าไม่ผ่านข้อใด: ข้อ 1 → ดู `$S\guide-version.txt` กับโฟลเดอร์ `$B`; ข้อ 2 → เปิด `business\costs.md` ทีละแถว; ข้อ 3 → เปิด `notes\answer-M1.md` ดูบรรทัดที่สคริปต์ฟ้อง; ข้อ 4 → `git -C $B log --oneline` และ `Get-Content "$B\notes\capability-ledger.md"`

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `Test-Path "$S\guide-version.txt"` ได้ False หรือเห็นไฟล์โผล่ที่ `C:\guide-version.txt` → คุณข้ามข้อ 0 (ไม่ได้ประกาศ `$S` ในเชลล์นี้). ปลด:
  ```powershell
  Remove-Item C:\guide-version.txt -ErrorAction SilentlyContinue
  $S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
  New-Item -ItemType Directory -Force $S | Out-Null
  (git -C $G rev-parse --short HEAD).Trim() | Set-Content "$S\guide-version.txt"
  ```
- ขึ้น `error: src refspec main does not match any` ตอน push → ยังไม่มี commit หรือยังไม่ได้เปลี่ยนชื่อ branch. ปลด:
  ```powershell
  git -C $B add business/costs.md knowledge/agent-lessons.md
  git -C $B commit -m "seed(business): costs with units and sources"
  git -C $B branch -M main
  git -C $B push -u origin main
  ```
- ขึ้น `FAIL cite ... : file does not exist` หรือ `line ... outside` จาก `check-citations` → agent อ้างบรรทัดที่ไม่มีจริง. ปลด (ถามใหม่โดยบังคับให้เปิดไฟล์ก่อนตอบ):
  ```powershell
  & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 4 -RequireNumber
  ```
  แล้วสั่ง agent: "เปิด `business/costs.md` จริงก่อนตอบ และคัดลอกตัวเลขจากบรรทัดที่อ้างมาวางในตารางด้วย"

## 6. ห้ามทำใน stage นี้

- ห้ามให้ agent เขียน/แก้ไฟล์ใด ๆ ใน `$B` (ขอบเขตของ stage นี้คือ *อ่าน*) — ถ้า agent เสนอ `Write` ให้ปฏิเสธ
- ห้ามใช้ตัวเลขจาก S1 ตัดสินราคา — ยังไม่ผ่านข้อ 12
- ห้ามใช้ราคาตลาด ค่าเฉลี่ยอุตสาหกรรม หรือ "ประมาณ" แทนข้อมูลในใบเสร็จ
- ห้าม `git push --force`, ห้าม `git add -A`, ห้าม commit `notes/` (ถูก gitignore อยู่แล้ว — อย่าแก้ `.gitignore` เพื่อให้มันเข้า)
- ห้ามใช้ `--dangerously-skip-permissions` หรือโหมด bypass ตลอดหลักสูตร

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "ผมรู้กำไรต่อแก้วจากหลักฐานบรรทัด ตรวจเองได้ว่ามันโกหกหรือไม่ และ repo นี้ไม่หายไปกับเครื่อง"

ปลดล็อก: gate M2 ทั้ง 4 ข้อ — M2 ต้องมี `$B` ที่มี commit แรกบน `origin/main`, `AGENTS.md` v0 จาก `setup.ps1` และ `business/costs.md` ≥12 แถว (ใช้เป็นไฟล์ตั้งต้นของ drill "ห้ามลบ")
