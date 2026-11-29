---
stage: 2.6
title: ถามคนที่รู้ในสิ่งที่ฉันไม่รู้
boundary: agent ช่วยเขียนคำถาม แต่คนที่ตอบคือคนจริง — และผมเป็นคนส่ง
prereq: [m1, m2]
time_h: 1.5
sessions: [90]
payoff_at: S1
artifact: $B\knowledge\questions\<recipient>-<yyyy-mm-dd>.md + (≥3 คำตอบที่กรอก source:+asked_on: หรือ .pending) + $B\knowledge\<domain>\<date>-<topic>.md
---

# M2.6 · ถามคนที่รู้ในสิ่งที่ฉันไม่รู้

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
& "$G\scripts\check-inbox.ps1" -Repo $B
& "$G\scripts\check-citations.ps1" -Repo $B -Answer personal\capabilities.md -Min 5
```

ต้องเห็น 3 บรรทัดนี้ (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10): `PASS check-machine profile=full` · `PASS check-inbox` · `PASS check-citations`

- สภาพที่ต้องมี: M1 + M2 ผ่าน (มี `personal/` 6 ไฟล์) และ **M2.5 ผ่าน** — `personal\capabilities.md` ≥5 แถว **และ** ทุก citation เปิดบรรทัดนั้นเจอจริง (`PASS check-citations` ข้างบนคือตัวพิสูจน์ ไม่ใช่การอ่านจำนวนแถว) — เพราะคำถามที่ดีงอกจากช่องว่างที่ระบุไว้แล้ว; `tooling-log.md` มีอยู่; `inbox\` ไม่มีไฟล์ค้างเกิน 7 วัน
- ถ้าไม่ครบ: `FAIL check-machine profile=full failed=<n>` → รัน `& "$G\scripts\setup.ps1" -Root $B` แล้วตรวจซ้ำ; `FAIL check-citations n citation(s) < min 5` → M2.5 ข้อ 2 (เติมแถวที่มี citation จริง); `inbox\` มีของค้าง → `& "$G\scripts\check-inbox.ps1" -Repo $B` อ่านบรรทัด `FAIL inbox/... : n days old` แล้วเก็บเข้า `knowledge\` ก่อนเริ่ม
- **stage นี้มีเวลารอ 3–5 วัน** — gate ออกแบบให้ผ่านได้สองทาง: มีคำตอบจริง ≥3 ข้อ **หรือ** มีใบคำถามที่ส่งจริง + `.pending` ผู้ป่วยช้าไม่ทำให้หลักสูตรค้าง
- กฎที่ต้องอ่านก่อนเริ่ม: **agent เขียนได้แค่ใบคำถาม ห้ามแต่งคำตอบ** — คำตอบทุกข้อต้องมี `source:` (ใครตอบ) และ `asked_on:` (ถามเมื่อไร) มิฉะนั้นมันคือความรู้ที่กุขึ้น

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับคนจริง ไม่ใช่ความรู้)

- ใบคำถาม ≤8 ข้อที่ **ส่งออกไปจริง** ทาง LINE / สิ่งพิมพ์ / ปากเปล่าที่ร้าน — ไม่ใช่ draft ในเครื่อง
- ความรู้ใหม่ ≥3 ข้อที่ agent ไม่มีทางรู้เอง (ราคาคู่ค้า, เวลาส่งของ, กติกาของลูกค้า) และถูกเก็บเป็นไฟล์ที่มี `source:` + `asked_on:`
- ทักษะที่สำคัญกว่าการเขียนเก่ง: **แยก "สิ่งที่ฉันไม่รู้" ออกจาก "สิ่งที่ฉันเดา"** แล้วถามเฉพาะข้องแรก

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรซ้ำในเชลล์นี้ก่อนทำข้อถัดไป:
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\second-brain'
   $S = Join-Path $env:LOCALAPPDATA 'second-brain'
   ```
1. `(8, S1)` **grill เฉพาะ "การส่ง" — ไม่ใช่เนื้อคำถาม** — ใช้ skill `to-questionnaire` ถ้าติดตั้งไว้ (M2.5) พิมพ์ `/to-questionnaire` ใน agent ที่ cwd = `$B`; ถ้าไม่มี ให้วางพรอมป์นี้ทั้งก้อน:
   > ก่อนเขียนคำถามข้อแรก ตอบ 4 ข้อนี้ให้ครบ (ทีละข้อ สั้น ๆ):
   > (1) **ใครคือคนที่จะตอบ** — ชื่อ/บทบาท และเขารู้อะไรที่ผมไม่มีทางรู้ (2) **ผมต้องการอะไรกลับมา** — 1 ประโยคที่วัดได้ เช่น "เวลาส่งของจริงของ 3 คู่ค้า" (3) **ช่องทางที่จะส่งจริง** — LINE / สิ่งพิมพ์ / ถามที่ร้าน และใครเป็นคนส่ง (4) **เพดานเวลาตอบ** — กี่วันแล้วผมเลิกถามซ้ำ
   > ห้ามเสนอคำถามก่อนตอบครบ 4 ข้อ. หลังตอบครบ ให้ถามผม 1 คำถามเดียว: "ข้อไหนของ 4 ข้อนี้ผมยังไม่แน่ใจ"
2. `(12, S1)` **ลิสต์ "สิ่งที่ฉันไม่รู้" แล้วตัดให้เหลือ ≤8 ข้อ** — agent อ่าน `personal\capabilities.md` + `personal/` แล้วเสนอเฉพาะข้องที่คนผู้นั้นตอบได้:
   > จาก `personal/capabilities.md` และไฟล์ใน `personal/` ให้ลิสต์ "สิ่งที่ผมไม่รู้แต่คนที่จะตอบรู้" แล้วคัดเหลือ **ไม่เกิน 8 ข้อ** เรียงจากสำคัญสุดไปน้อยสุด
   > เกณฑ์คัดออก (เขียนเหตุผลกำกับข้อที่ตัด): (ก) หาคำตอบได้จากไฟล์ใน repo นี้ (ข) ต้องไปวัด/ทดลองเองไม่ใช่ความรู้ของเขา (ค) เป็นคำถามที่ชี้นำคำตอบอยู่แล้ว (ง) เขาต้องไปถามคนอื่นต่อ
   > ห้ามเกิน 8 ข้อ — ถ้าจำเป็นต้องมี 9 ข้อ ให้ตัดข้อที่สำคัญน้อยสุดออก ไม่ใช่ย่อข้ออื่นให้สั้นลง
3. `(20, S1)` **เขียนใบคำถามเป็นไฟล์** — โฟลเดอร์ `knowledge\questions\` ยังไม่มี ให้สร้างในขั้นนี้ (ห้ามใช้ `ventures\`):
   ```powershell
   New-Item -ItemType Directory -Force "$B\knowledge\questions" | Out-Null
   $rcpt = '<recipient>'                      # เช่น พี่หน่อย, supplier-a
   $day  = (Get-Date).ToString('yyyy-MM-dd')
   @(
     "# questions — $rcpt",
     "recipient: $rcpt",
     "sent_on: ",
     "channel: ",
     '',
     '| # | question | why the recipient knows |',
     '| --- | --- | --- |',
     '| 1 | <คำถามที่สำคัญที่สุด — ถามก่อนเสมอ> | <เขารู้อะไรที่ผมไม่รู้> |',
     '| 2 | <คำถามข้อ 2> | <...> |',
     '| 3 | <คำถามข้อ 3> | <...> |'
   ) | Set-Content -Encoding utf8NoBOM "$B\knowledge\questions\$rcpt-$day.md"
   & "$G\scripts\check-table.ps1" -File "$B\knowledge\questions\$rcpt-$day.md" -Cols 3 -Min 3 -Max 8
   ```
   ต้องเห็น `PASS check-table cols=3` — ใบคำถามมีตารางเดียว 3 คอลัมน์, ≥3 ข้อ และ **ไม่เกิน 8 ข้อ** (`-Max 8`; ถ้าเกินจะขึ้น `FAIL check-table 9 data rows > -Max 8`) และบรรทัด `sent_on:` เว้นว่างไว้จนถึงข้อ 5
4. `(8, S1)` **agent ตรวจคำถามทีละข้อ** (ขั้นนี้คือหัวใจ — คำถามที่ตอบไม่ได้คือคำถามที่เสียเที่ยว):
   > ตรวจ `knowledge/questions/<recipient>-<date>.md` ทีละข้อ แล้วตอบ 3 อย่างต่อข้อ: (1) คนนี้ตอบได้จากสิ่งที่เขารู้จริงหรือไม่ (2) เป็นคำถามปลายเปิดที่ตอบเป็นตัวเลข/ข้อความสั้นได้หรือไม่ (3) ถามได้ทีละข้อโดยไม่ต้องมีคำถามก่อนหน้าหรือไม่
   > ข้อไหนไม่ผ่าน ให้เขียนคำถามใหม่ในที่เดิม (ไม่เพิ่มแถว) แล้วสรุป 1 บรรทัดว่าข้อไหนถูกเขียนใหม่เพราะอะไร
   > ห้ามเพิ่มคำถามเกิน 8 ข้อ และห้ามเปลี่ยนลำดับความสำคัญ
5. `(14, S1)` **ส่งจริง** — คุณเป็นคนส่ง (agent ส่งแทนไม่ได้): คัดลอกข้อความไป LINE / พิมพ์กระดาษ / ถามที่ร้าน แล้วเติมสองบรรทัดนี้ + สร้าง marker:
   ```powershell
   $rcpt = '<recipient>'
   $day  = '<yyyy-mm-dd>'
   Get-ChildItem "$B\knowledge\questions" -Filter "$rcpt-$day.md" | Select-Object -ExpandProperty FullName
   New-Item -ItemType File -Force "$B\knowledge\questions\$rcpt-$day.md.pending" | Out-Null
   ```
   แล้วแก้สองบรรทัดในไฟล์ให้เป็นค่าจริง (ห้ามใส่เวลาที่คาดไว้ว่าจะได้คำตอบ):
   ```
   sent_on: <yyyy-mm-dd ที่ส่งจริง>
   channel: <line|print|in-person>
   ```
   ```powershell
   Select-String -LiteralPath "$B\knowledge\questions\$rcpt-$day.md" -Pattern '^sent_on: \d{4}-\d{2}-\d{2}$'
   Test-Path "$B\knowledge\questions\$rcpt-$day.md.pending"    # ต้องได้ True
   ```

**S1 จบที่นี่** — ใบคำถามที่ส่งจริง 1 ใบ + marker ที่บอกว่า "ยังรอคำตอบ" (นี่คือของที่ใช้ได้ ไม่ใช่การเตรียมของ)

6. `(6, S1)` **เตรียมที่เก็บคำตอบ + กฎการเก็บ** — โฟลเดอร์ปลายทางคือ `knowledge\<domain>\` (เช่น `knowledge\suppliers\`, `knowledge\customers\`) และทุกไฟล์ต้องมี `source:` + `asked_on:`:
   ```powershell
   $dom = '<domain>'        # suppliers / customers / ops — เลือก 1 คำ
   New-Item -ItemType Directory -Force "$B\knowledge\$dom" | Out-Null
   Test-Path "$B\knowledge\$dom"    # ต้องได้ True
   ```
   **เมื่อคำตอบมาถึง (ภายใน 3–5 วัน หรือกลับมาทำข้อนี้ทีหลัง)** ให้ agent เขียนไฟล์ `knowledge\<domain>\<date>-<topic>.md` ต่อ 1 คำตอบ (หรือ 1 ชุด) โดยมีหัวสองบรรทัดนี้เสมอ — ถ้าไม่มี `source:` และ `asked_on:` ถือว่าคำตอบนั้นยังใช้ไม่ได้:
   ```
   source: <ชื่อคนที่ตอบ> (<บทบาท>)
   asked_on: <yyyy-mm-dd ที่ส่งคำถาม>
   ```
   **ห้ามลบ `.pending` ในขั้นนี้** — marker ถูกปิดที่ข้อ 7 เฉพาะเมื่อ `answers.md` มี ≥3 แถวแล้วเท่านั้น. การลบ marker คือการบอกว่า "ได้ครบแล้ว" ซึ่งยังไม่จริง — และถ้าลบตอนที่ยังมีคำตอบ 1–2 ข้อ คุณจะตกอยู่ระหว่างทาง (i) กับ (ii) ที่ไม่ผ่านทั้งคู่
7. `(5, S1)` **ทำดัชนีคำตอบ + ทำ inbox ให้สะอาด** — `knowledge\questions\answers.md` เป็นตารางเดียว 5 คอลัมน์ (ใช้เป็นทางผ่าน (i) ของ gate). คอลัมน์ `file` ลงท้ายด้วย `:1` — บรรทัดที่ 1 ของไฟล์คำตอบคือบรรทัด `source:` ที่ `check-citations` เปิดตามได้.

   **ถ้ามีคำตอบจริง ≥3 ข้อ** — เขียนดัชนีด้วยบล็อกนี้ แล้วปิด marker:
   ```powershell
   @(
     '# answers',
     '',
     '| date | topic | file | source | asked_on |',
     '| --- | --- | --- | --- | --- |',
     '| <yyyy-mm-dd ที่ได้คำตอบ> | <topic> | knowledge/<domain>/<date>-<topic>.md:1 | <ชื่อคนตอบ> | <yyyy-mm-dd ที่ถาม> |'
   ) | Set-Content -Encoding utf8NoBOM "$B\knowledge\questions\answers.md"
   & "$G\scripts\check-table.ps1" -File "$B\knowledge\questions\answers.md" -Cols 5 -Min 3
   & "$G\scripts\check-citations.ps1" -Repo $B -Answer knowledge\questions\answers.md -Min 3
   & "$G\scripts\check-inbox.ps1" -Repo $B
   Remove-Item "$B\knowledge\questions\$rcpt-$day.md.pending" -ErrorAction SilentlyContinue
   ```
   ต้องเห็น `PASS check-table cols=5` · `PASS check-citations` · `PASS check-inbox` ก่อนลบ `.pending` — ถ้ายังไม่ครบ 3 แถว อย่ารัน `Remove-Item`

   **ถ้ามีคำตอบ 1–2 ข้อ** — **ห้ามสร้าง `answers.md`** (ตาราง 2 แถวจะตก `-Min 3` และทำให้เข้าใจผิดว่าทาง (i) ใกล้เสร็จ): เก็บไฟล์คำตอบไว้ที่ `knowledge\<domain>\` ตามข้อ 6, **เก็บ `.pending` ไว้**, รัน `& "$G\scripts\check-inbox.ps1" -Repo $B` ให้สะอาด แล้วปิด session ที่ทาง (ii)

   **ถ้าคำตอบยังไม่มาเลย** — เหมือนกัน: ไม่สร้าง `answers.md`, ไม่ลบ `.pending`, ปิดที่ทาง (ii) (ใบคำถาม + `sent_on:` + `.pending` คือหลักฐานของวันนี้); `answers.md` เกิดเมื่อมีคำตอบจริง ≥3 ข้อเท่านั้น
8. `(15, S1)` **ปิด session ด้วยการกระทำ** — เขียน 2–3 บรรทัด (tag `#question`) ลง `$B\knowledge\agent-lessons.md` ว่า "วันนี้ผ่านทาง (i) หรือ (ii)" + commit + push:
   ```powershell
   git -C $B add knowledge/
   git -C $B commit -m "feat(m2.6): questionnaire sent to <recipient>"
   git -C $B push
   ```

<!-- เวลา: S1 = 2+8+12+20+8+14+6+5+15 = 90/90 = time_h 1.5 × 60 -->

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\knowledge\questions\<recipient>-<yyyy-mm-dd>.md` | `$B` | ข้อ 3 (`New-Item -ItemType Directory -Force`) | 3 คอลัมน์ ≥3 แถว + `sent_on:` |
| `$B\knowledge\questions\<recipient>-<yyyy-mm-dd>.md.pending` | `$B` | ข้อ 5 (`New-Item -ItemType File`) | มีอยู่ = ยังรอคำตอบ |
| `$B\knowledge\questions\answers.md` | `$B` | ข้อ 7 (`Set-Content`) | 5 คอลัมน์ ≥3 แถว (ทาง (i) เท่านั้น) |
| `$B\knowledge\<domain>\<date>-<topic>.md` | `$B` | ข้อ 6 (`New-Item -ItemType Directory -Force`) | `source:` + `asked_on:` |

## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)

<!-- gate rule 1: ผ่านได้เสมอเมื่องานสมบูรณ์ — มีสองทางผ่าน และทั้งคู่คือ "งานเสร็จ" ไม่ใช่ "ของผิด" -->
<!-- gate rule 2: ทุกข้อมี producer — ไฟล์ที่เขียน / marker ที่สร้าง / ใบคำถามที่ส่ง -->

**gate ผ่านเมื่อ (i) หรือ (ii)** — เขียน 1 บรรทัดใน `knowledge\agent-lessons.md` ว่าวันนี้ผ่านทางไหน

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| **ทาง (i):** มีคำตอบจริง ≥3 ข้อที่กรอกแล้ว พร้อม `source:` (ใคร) + `asked_on:` (ถามเมื่อไร) | agent กรอก (ข้อ 6) + ดัชนี (ข้อ 7) | `& "$G\scripts\check-table.ps1" -File "$B\knowledge\questions\answers.md" -Cols 5 -Min 3` | `PASS check-table cols=5` |
| **ทาง (ii):** ใบคำถามมีอยู่จริง ≤8 ข้อ + บรรทัด `sent_on:` ที่เป็นวันที่จริง + ไฟล์ `.pending` | คุณส่งจริง (ข้อ 5) | `& "$G\scripts\check-table.ps1" -File "$B\knowledge\questions\<recipient>-<date>.md" -Cols 3 -Min 3 -Max 8` · `Select-String -LiteralPath "$B\knowledge\questions\<recipient>-<date>.md" -Pattern '^sent_on: \d{4}-\d{2}-\d{2}$'` · `Test-Path "$B\knowledge\questions\<recipient>-<date>.md.pending"` | `PASS check-table cols=3` · `sent_on: ` · `True` |
| `inbox\` ไม่มีไฟล์ดิบค้างเกิน 7 วัน (ไฟล์ที่ยังไม่ถูกเก็บเข้า `knowledge\`) | `check-inbox.ps1` อ่าน `$B\inbox\` | `& "$G\scripts\check-inbox.ps1" -Repo $B` | `PASS check-inbox` |
| ทุกคำตอบที่กรอกชี้ไฟล์ที่ agent เก็บจริง (ไม่มีแถวที่ `file` ชี้ไฟล์ที่ไม่มี) — ทาง (i) เท่านั้น | `check-citations.ps1` อ่าน `answers.md` | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer knowledge\questions\answers.md -Min 3` | `PASS check-citations` |

เหตุผลของ gate 2 (เขียนไว้เพราะเป็นข้อที่คนเถียงบ่อย): ลูกค้าบางคนตอบช้า 3–5 วัน และบางคนไม่ตอบเลย. ถ้า gate บังคับ "ต้องมีคำตอบ" หลักสูตรจะค้างที่คนนอก. สิ่งที่วัดได้จริงคือ "คุณส่งของจริงออกไปแล้วหรือยัง" — และ `sent_on:` + `.pending` คือหลักฐานนั้น; เมื่อคำตอบมาถึง มันจะกลายเป็นทาง (i) เอง

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `FAIL check-table cols=` (อ่านว่า 5 หรือ 3 ไม่ตรง) → ไฟล์เดียวมีสองตารางต่างรูป. ปลด: ใบคำถามต้องมี **ตารางเดียว 3 คอลัมน์** และดัชนีคำตอบคือ `answers.md` **5 คอลัมน์** — ย้ายตารางผิดที่ออก:
  ```powershell
  & "$G\scripts\check-table.ps1" -File "$B\knowledge\questions\$rcpt-$day.md" -Cols 3 -Min 3 -Max 8
  ```
- ขึ้น `FAIL check-inbox files=<n> stale=<m>` → มีไฟล์ดิบใน `inbox\` เกิน 7 วัน. ปลด (เก็บเข้า `knowledge\` ไม่ใช่ลบ):
  ```powershell
  & "$G\scripts\check-inbox.ps1" -Repo $B
  ```
  แล้วย้ายไฟล์ที่มันฟ้องเข้า `$B\knowledge\<domain>\` พร้อมเติม `source:` + `asked_on:`
- ขึ้น `FAIL PRECONDITION file not found: ...\knowledge\questions\...` → ชื่อไฟล์ไม่ตรงรูปแบบ. ปลด: ชื่อต้องเป็น `<recipient>-<yyyy-mm-dd>.md` (อักษรอังกฤษ/ตัวเลข/ขีด, ไม่มีช่องว่าง) ภายใต้ `knowledge\questions\`:
  ```powershell
  Get-ChildItem "$B\knowledge\questions" | Select-Object Name
  ```
- ขึ้น `sent_on: ` ว่างหลังส่งแล้ว → คุณลืมเติมบรรทัด (marker มีแต่ใบคำถามยังไม่มีวันที่). ปลด: เติม `sent_on: <วันที่ส่งจริง>` ด้วย `Set-Content -Encoding utf8NoBOM` ผ่าน pwsh 7 แล้วรัน `Select-String` ซ้ำ

## 6. ห้ามทำใน stage นี้

- ห้ามให้ agent เขียนคำตอบเองหรือ "เติมให้ครบ" — คำตอบที่ไม่มีคนจริงตอบคือความรู้ปลอม และ gate 4 จะจับได้แค่บางส่วนเท่านั้น
- ห้ามส่งคำถามเกิน 8 ข้อ และห้ามเปลี่ยนลำดับความสำคัญหลังส่งแล้ว (ผู้ตอบจะตอบข้อท้าย ๆ ก่อน)
- ห้ามลบ `.pending` ก่อนมีคำตอบจริง (การลบ marker = การโกหกตัวเองว่าได้รับแล้ว)
- ห้ามถามเรื่องที่ตอบได้จากไฟล์ใน repo นี้ (`personal/`, `knowledge/`) — นั่นคือการรบกวนคนอื่นด้วยสิ่งที่ agent ทำได้
- ห้ามใส่ข้อมูลส่วนตัวของคนที่ตอบลง `personal\private\` ของคุณ — คำตอบของเขาเก็บที่ `knowledge\<domain>\` พร้อม `source:`
- ห้ามสร้าง `$B\ventures\` และห้ามใช้ stage นี้เป็นข้ออ้างเลื่อน M3 (ตัวเลขเงินยังต้องรอข้อมูลจริง)

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "ผมแยกได้ว่าอะไรที่ผมไม่รู้และใครรู้ แล้วผมส่งคำถามที่ตอบได้จริงออกไป — และเมื่อคำตอบมา มันกลายเป็นไฟล์ที่อ้างที่มาได้ ไม่ใช่ความจำ"

ปลดล็อก: **gate M3** — ตัวเลขที่ต้องมีสองแหล่งจะมาจากคำตอบที่กรอกใน stage นี้ (`knowledge\<domain>\`) ไม่ใช่จากการเดาของ agent; ถ้า `source:`/`asked_on:` ว่าง M3 จะเหลือแหล่งเดียวและ `check-citations` จะตก

ใช้เมื่อ: ทุกไฟล์ใน `$G\stages\` — `check-template.ps1 -Template stage-file`, `check-times.ps1`, `check-paths.ps1` อ่านไฟล์ที่เติมแล้ว
