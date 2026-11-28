---
stage: 3
title: ตัวเลขที่กล้าใช้ตัดสินใจ
boundary: agent แก้ความรู้เดิม และตัวเลขของมันไปถึงการตัดสินใจเรื่องเงิน
prereq: [m1, m2]
time_h: 2.9
sessions: [90, 85]
payoff_at: S2
artifact: $B\decisions\2026-11-price-decision.md + $B\notes\verify-M3.md + $B\notes\answer-M3-q1..3.md
---

# M3 · ตัวเลขที่กล้าใช้ตัดสินใจ

<!-- โครงเดียวกับ templates/stage-file.md (design §2.1) — ห้ามลบหัวข้อ.
cold-agent test: วางเฉพาะไฟล์นี้ใน session ใหม่ ต้องเริ่มงานได้ทันทีโดยไม่ถามอะไรที่ไม่มีในไฟล์ -->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\cafe-brain'
$S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
```

```powershell
pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile full -Repo $B
```

ต้องเห็นบรรทัดสุดท้าย `PASS check-machine profile=full` (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10)

- สภาพที่ต้องมี: M1 + M2 ผ่าน — `business\costs.md` ≥12 แถว, `personal\` 3 ไฟล์, `AGENTS.md` v1, และ `notes\verify-M1.md` ที่ delta ≤1 บาท (ตัวเลข M1 คือฐานของทุกอย่างใน stage นี้)
- ถ้าไม่ครบ: `costs.md` ไม่ครบ → M1 ข้อ 10; `verify-M1.md` ยังมี delta ใหญ่ → กลับไป M1 ข้อ 12 ก่อน (ตัดสินราคาด้วยตัวเลขที่ยังไม่ตรงคือการเดา); `personal\` ว่าง → M2 ข้อ 11
- กฎที่ต้องอ่านก่อนเริ่ม: **ตัวเลขที่ไปถึงลูกค้าหรือไปถึงการเปลี่ยนราคา ต้องมีสองแหล่ง** — กฎนี้ใช้ตลอดหลักสูตร ไม่ใช่แค่ stage นี้

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน, ไม่ใช่ความรู้)

- คำตอบ 3 ข้อเรื่องกำไร/อันดับ/ราคา ที่ทุกตัวเลขมี `path:line` เปิดตามได้
- ตัวเลข **หนึ่งตัว** ที่ผ่านกฎสองแหล่ง (`source_a` / `source_b` / `delta` + คำอธิบาย) — ตัวที่คุณจะใช้จริง
- decision record 1 ไฟล์ที่มี `review_on:` = วันนี้ +30 และถูก commit — บันทึกที่บังคับให้คุณกลับมาทบทวน
- `inbox/` ที่ไม่มีไฟล์ค้างเกิน 7 วัน

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรในเชลล์นี้ซ้ำก่อนทำข้อถัดไป:
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\cafe-brain'
   $S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
   ```
1. `(38, S1)` ถาม 3 คำถามด้วยพรอมป์นี้ — วางทั้งก้อนใน agent ที่ cwd = `$B` แล้วบันทึกเป็น `$B\notes\answer-M3-q1.md`, `answer-M3-q2.md`, `answer-M3-q3.md` (1 คำถาม = 1 ไฟล์, คำถามอยู่ในหัวข้อ `## คำถามชุด M3` แล้ว):

   > # 03 · ask brain — คำถามธุรกิจที่ตัดสินด้วยเงินได้
   >
   > ใช้ตอนตัดสินใจเรื่องเงิน — ต่างจาก 01 ตรงที่ **คำตอบต้องไปถึงการเปลี่ยนราคาได้** จึงมีเพดานเข้มกว่า
   >
   > ## กติกาเงิน (ห้ามละเมิด)
   >
   > 1. ตัวเลขต้นทุน/กำไร/ food cost ทุกตัวต้องมาจาก **แถวที่มีอยู่จริง** ใน `business/` และอ้าง `path:line` ของแถวนั้น
   > 2. ตัวเลขที่จะใช้เปลี่ยนราคาต้องมี **สองแหล่งอิสระ** (`source_a:` / `source_b:`) — ถ้ามีแหล่งเดียว ให้บอกตรง ๆ ว่ายังไม่พอ
   > 3. ห้ามคำนวณจากความจำ ห้ามใช้ราคาตลาด ห้ามเติมค่ากลางเพื่อให้ได้คำตอบ — ขาดข้อมูลให้พิมพ์ `ไม่มีข้อมูลใน brain: <ต้องมีอะไร>`
   > 4. ทุกคำตอบต้องแยกให้เห็น: `ต้นทุนวัตถุดิบ` ≠ `ต้นทุนรวม` ≠ `กำไรขั้นต้น` — ห้ามใช้สลับกัน
   > 5. ห้ามแก้ไฟล์ใด ๆ ในรอบถาม — ข้อสรุปที่ต้องบันทึกให้ไปเขียนเป็น `decisions/YYYY-MM-price-decision.md`
   >
   > ## รูปแบบคำตอบ
   >
   > ```
   > ## q<N>
   > <คำตอบ 1–3 ประโยค>
   >
   > ## numbers
   > | รายการ | ค่า | หน่วย | ที่มา |
   > | --- | --- | --- | --- |
   >
   > ## assumptions
   > - ...
   >
   > ## missing
   > - ...
   > ```
   >
   > ## คำถามชุด M3
   >
   > 1. กำไรขั้นต้นต่อแก้วของ 3 เมนูขายดีคือเท่าไร — แยกบรรทัดต่อเมนู พร้อมสูตรที่ใช้
   > 2. เมนูไหนทำกำไรต่อชิ้นสูงสุด 3 อันดับ — เรียงจากมากไปน้อย พร้อมตัวเลขและที่มา
   > 3. เมนูไหนควรขึ้นราคาและเท่าไร — ระบุข้อมูลที่ใช้ตัดสิน และเกณฑ์ที่ทำให้เลือกเมนูนั้น
   >
   > ## เสร็จเมื่อ
   >
   > - ทุกตัวเลขใน `## numbers` มีหน่วย + `path:line` และบรรทัดนั้นมีตัวเลขนั้นจริง
   > - คำถามเรื่องราคา (ข้อ 3) อ้างทั้งต้นทุนและราคาปัจจุบัน คนละไฟล์/คนละบรรทัด
   > - มี `## assumptions` และ `## missing` ครบ (เขียน `- ไม่มี` ได้)
   > - ไม่มีตัวเลขที่มาจากความรู้นอกรีโป และไม่มีไฟล์ถูกแก้

2. `(20, S1)` ตรวจทุกไฟล์ด้วยกฎเงิน:
   ```powershell
   & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q1.md -Min 3 -RequireNumber
   & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q2.md -Min 3 -RequireNumber
   & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q3.md -Min 3 -RequireNumber
   ```
   ต้องเห็น `PASS check-citations` ทั้งสามครั้ง. ไม่ผ่าน → **แก้ที่ข้อมูล ไม่ใช่แก้ที่คำตอบ** (เติมแถวใน `business/` หรือถามใหม่โดยบังคับให้ agent เปิดไฟล์ก่อนตอบ)
3. `(30, S1)` **กฎสองแหล่ง** สำหรับตัวเลข *หนึ่ง* ตัวที่จะใช้ตัดสินใจ — **ต้องมีไฟล์ต้นทางที่สองอยู่จริงก่อน** ไม่ใช่เขียน path ที่ยังไม่มี:
   ```powershell
   New-Item -ItemType Directory -Force "$B\inbox" | Out-Null
   # 1) export จาก POS/statement ของเดือนที่คุณจะใช้ แล้วบันทึกเป็นชื่อนี้ตรง ๆ:
   #    $B\inbox\pos-export-2026-11.csv   (บรรทัด 1 = หัวคอลัมน์, บรรทัด 2 = แถวของเมนูที่กำลังตรวจ)
   #    ถ้า POS export ออกมาเป็นชื่ออื่น ให้เปลี่ยนชื่อไฟล์เป็นชื่อนี้ (หรือเปลี่ยนชื่อใน source_b: ให้ตรงกันทั้งสองที่)
   # 2) ห้ามพิมพ์ตัวเลขด้วยมือลงไฟล์นี้ — ต้องเป็นไฟล์ที่ POS/ธนาคาร export ออกมาจริง
   Get-Content "$B\inbox\pos-export-2026-11.csv" -TotalCount 3   # ต้องเห็นหัวคอลัมน์ + แถวข้อมูลของเมนูนั้น
   ```
   แล้วเขียน `$B\notes\verify-M3.md` ให้มี 3 บรรทัดนี้ (ทั้งสองแหล่งเป็น `path:line`; เลขบรรทัดต้องตรงกับไฟล์จริงของคุณ — ตัวอย่างนี้ชี้บรรทัด 2 ซึ่งเป็นแถวข้อมูลแถวแรกหลังหัวตาราง):
   ```text
   source_a: business/costs.md:12
   source_b: inbox/pos-export-2026-11.csv:2
   delta: 0.8 บาท (source_b เป็นราคารวม VAT จึงมากกว่า)
   ```
   สิ่งที่เป็น "แหล่งอิสระ" ได้: export จาก POS, statement ธนาคาร, หรือคำนวณใหม่จากใบเสร็จดิบ (คนละทางกับตัวเลขที่ agent คำนวณ). ถ้า `delta` อธิบายไม่ได้ = ตัวเลขนั้นยังไม่พร้อมใช้. ถ้าเดือนที่คุณมีไม่ใช่ 2026-11 ให้ใช้ชื่อไฟล์ตามเดือนจริงแล้วเขียนชื่อเดียวกันใน `source_b:`

   **S1 จบที่นี่** — คุณมีตัวเลขหนึ่งตัวที่ผ่านสองแหล่ง (หรือรู้ชัดว่ายังไม่มี และตัวไหนขาด).

4. `(35, S2)` เขียน `$B\decisions\2026-11-price-decision.md` จาก `$G\templates\decision-record.md` — **ชื่อไฟล์ตายตัวเพราะ gate อ่าน path นี้** (`2026-11` = เดือนที่คุณทำ; ถ้าทำเดือนอื่น ให้เปลี่ยนเลขเดือนแล้วใช้ค่าเดียวกันทั้ง 3 ที่ที่อ้างในไฟล์นี้) — คัดลอกมาทั้งไฟล์ **รวมหัวเรื่อง `# decision - <slug>`** (check-template เทียบชื่อหัวข้อตรงตัว). ต้องมี: ทางเลือกที่พิจารณา / ข้อมูลที่ใช้ (`path:line`) / เกณฑ์ / ผลที่คาด / **`review_on:` = วันนี้ +30** / แนบ `verify:` 2 บรรทัดชี้ `notes/verify-M3.md` แบบ `path:line`. ไฟล์นี้เข้า git — ประวัติการตัดสินใจคือของร้าน.
5. `(10, S2)` ตรวจรูปร่างและวันทบทวน:
   ```powershell
   & "$G\scripts\check-template.ps1" -Repo $B -File decisions\2026-11-price-decision.md -Template decision-record
   & "$G\scripts\check-decisions.ps1" -Repo $B
   ```
   ต้องเห็น `PASS check-template headings=5 template=decision-record` และ `PASS check-decisions`
6. `(30, S2)` **inbox zero**: ไฟล์ดิบใน `$B\inbox\` ที่เก่า >7 วัน ถูกจัดเข้าโฟลเดอร์ที่ถูกที่ หรือลบ (ถามเจ้าของก่อนลบทุกครั้ง) แล้วตรวจ:
   ```powershell
   & "$G\scripts\check-inbox.ps1" -Repo $B
   ```
   ต้องเห็น `PASS check-inbox`
7. `(10, S2)` จังหวะ reflect: 1–3 บรรทัดลง `$B\knowledge\agent-lessons.md` tag `#verify` / `#prompt` / `#permission` แล้ว commit + push:
   ```powershell
   git -C $B add decisions knowledge
   git -C $B commit -m "docs(decisions): price decision with two-source evidence"
   git -C $B push
   ```

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\notes\answer-M3-q1.md` | `$B` | ข้อ 1 (`claude` เขียน, 1 ไฟล์/คำถาม) | gate 1 อ่าน, ≥3 citations |
| `$B\notes\answer-M3-q2.md` | `$B` | ข้อ 1 (`claude` เขียน, 1 ไฟล์/คำถาม) | gate 1 อ่าน, ≥3 citations |
| `$B\notes\answer-M3-q3.md` | `$B` | ข้อ 1 (`claude` เขียน, 1 ไฟล์/คำถาม) | gate 1 อ่าน, ≥3 citations |
| `$B\inbox\pos-export-2026-11.csv` | `$B` | ข้อ 3 (export จาก POS/statement) | ต้นทางที่สองของกฎสองแหล่ง |
| `$B\notes\verify-M3.md` | `$B` | ข้อ 3 | `source_a:` `source_b:` `delta:` |
| `$B\decisions\2026-11-price-decision.md` | `$B` | ข้อ 4 (โฟลเดอร์มาจาก `setup.ps1`) | committed, `review_on:` อนาคต |
| `$B\knowledge\agent-lessons.md` | `$B` | `setup.ps1` | tag `#verify` เพิ่มแล้ว |

## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)

<!-- gate rule 6: path เต็มเสมอ · rule 10: ทุกคำสั่งระบุบรรทัด PASS literal -->

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| คำตอบทั้ง 3 ไฟล์อ้าง `path:line` ที่เปิดตามได้ ≥3 จุด และทุกบรรทัดที่อ้างมีตัวเลข | agent ตอบ (ข้อ 1) | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q1.md -Min 3 -RequireNumber` แล้ว q2 และ q3 (คำสั่งเดียวกัน เปลี่ยนชื่อไฟล์) | `PASS check-citations` |
| `notes\verify-M3.md` มี `source_a:` `source_b:` `delta:` และทั้งสองแหล่งเป็น `path:line` ที่เปิดได้จริง (ไฟล์ต้นทางต้องมีอยู่ ไม่ใช่ path ที่เขียนลอย ๆ — ถ้า `source_b` ชี้ไฟล์ที่ไม่มี `check-citations` จะพิมพ์ `file does not exist` = ตก) | คุณ export CSV (ข้อ 3) + เขียนไฟล์ (ข้อ 3) | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\verify-M3.md -Min 2` | `PASS check-citations` |
| decision record มีหัวข้อตรง template ตามลำดับ และ `review_on:` เป็นวันที่ในอนาคต | คุณเขียน (ข้อ 4) | `& "$G\scripts\check-template.ps1" -Repo $B -File decisions\2026-11-price-decision.md -Template decision-record` แล้ว `& "$G\scripts\check-decisions.ps1" -Repo $B` | `PASS check-decisions` |
| ไม่มีไฟล์ใน `inbox\` ค้างเกิน 7 วัน (ไฟล์ที่จัดเข้าโฟลเดอร์ย่อยแล้วไม่ถูกนับ) | คุณจัด (ข้อ 6) | `& "$G\scripts\check-inbox.ps1" -Repo $B` | `PASS check-inbox` |

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `FAIL cite ... : line ... has no number` จาก `check-citations` → agent อ้างบรรทัดบทนำ/หัวตาราง. ปลด (ถามใหม่แบบบังคับให้ชี้แถวข้อมูล):
  ```powershell
  & "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q1.md -Min 3 -RequireNumber
  ```
  แล้วสั่ง agent: "อ้างเฉพาะบรรทัดที่เป็นแถวข้อมูลของตารางใน `business/costs.md` — หัวตารางไม่นับ"
- ขึ้น `FAIL decisions\...: missing review_on:` หรือ `review_on ... is not in the future` → ยังไม่ได้ใส่วัน หรือใส่วันที่ผ่านมาแล้ว. ปลด:
  ```powershell
  & "$G\scripts\check-decisions.ps1" -Repo $B
  ```
  แล้วแก้ไฟล์ decision ให้มีบรรทัด `review_on: <วันนี้ +30 วัน รูปแบบ yyyy-MM-dd>` (คำนวณวันด้วย `(Get-Date).AddDays(30).ToString('yyyy-MM-dd')` แล้วคัดลอกค่าจริง ไม่ต้องเดา)
- ขึ้น `FAIL inbox/<file>: ... days old (limit 7)` → มีไฟล์ดิบค้าง. ปลด (จัดเข้าที่ ไม่ลบถ้าไม่ได้รับอนุญาต):
  ```powershell
  & "$G\scripts\check-inbox.ps1" -Repo $B
  ```
  แล้วย้ายไฟล์ที่ค้างด้วย `Move-Item -LiteralPath "$B\inbox\<file>" -Destination "$B\knowledge\"` (หรือให้ agent สรุปเนื้อหาแล้วเก็บเป็น `.md` ใน `knowledge/`) — ไฟล์ที่อยู่ในโฟลเดอร์ย่อยไม่ถูกนับ

## 6. ห้ามทำใน stage นี้

- ห้ามใช้ตัวเลขที่มีแหล่งเดียวตัดสินราคา (ถ้าขาดแหล่งที่สอง ให้เขียนใน decision ว่า "รอหลักฐาน" แล้วหยุด — การรอถูกกว่าการเดา)
- ห้ามแก้ `business/costs.md` ให้ "พอดี" กับคำตอบของ agent — ถ้าตัวเลขไม่ตรง ให้แก้ที่คำตอบหรือเติมข้อมูลจริง
- ห้ามลบไฟล์ใน `inbox/` โดยไม่ถามเจ้าของ (กฎดิสก์ถาวร: ไฟล์ที่ agent ไม่ได้สร้าง ห้ามลบเอง)
- ห้ามให้ agent commit (commit เป็นของคุณ) และห้าม `git push --force`
- ห้ามใส่ `review_on:` เป็นวันที่ในอดีตหรือปลอมให้ผ่าน `check-decisions`

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "ผมเปลี่ยนราคาโดยอ้างตัวเลขที่ตรวจสองทาง และมีบันทึกที่ผมต้องกลับมาอ่านใน 30 วัน"

ปลดล็อก: gate M4 ข้อ 2 และ 3 — M4 ให้ agent **commit เอง**; การยอมให้ agent เขียนประวัติ git ได้ต้องมี decision record + กฎสองแหล่งในมือก่อน (คุณต้องพิสูจน์แล้วว่าตรวจตามได้ทุกบรรทัด) และ `## what-we-can-use` ของ M4 จะถูกใช้ต่อใน M5
