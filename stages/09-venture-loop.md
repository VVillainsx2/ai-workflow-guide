---
stage: 9
title: เริ่ม venture แรกด้วย ritual ที่รันซ้ำได้
boundary: agent ช่วยตัดสินและทดลองในโปรเจกต์ของคุณเอง (venture ไม่ใช่เนื้อหา ไม่ใช่ course)
prereq: [m8]
time_h: 3.0
sessions: [90, 90]
payoff_at: S2
artifact: ventures\<slug>\brief.md + interview.md + options.md + decision.md + experiments.md (venture จริง 1 อัน)
---

# M9 · เริ่ม venture แรกด้วย ritual ที่รันซ้ำได้

<!-- โครงเดียวกับ templates/stage-file.md — หัวข้อครบทั้ง 8 ข้อ
stage นี้ไม่สอนเครื่องมือใหม่ แต่วัดว่า ritual จาก VENTURE.md ถูกรันครบกับของจริง ไม่ใช่ของสมมติ
cold-agent test: วางเฉพาะไฟล์นี้ + VENTURE.md + templates\venture\ ใน session ใหม่ ต้องเริ่มได้ทันที -->

**venture แรกต้องเป็นของจริงที่คุณตั้งชื่อเอง** — คุกกี้ที่อบขาย เกมกระดานที่ออกแบบ หรือสูตรอาหารที่อยากขายเป็นชุด
ห้ามใช้ "ตัวอย่าง" หรือ venture ที่ไม่มีวันขายจริง เพราะ gate ของ stage นี้วัดไฟล์ที่ผูกกับเงินและเวลาจริง

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
& "$G\scripts\check-decisions.ps1" -Repo $B
```

ต้องเห็น `PASS check-machine profile=full` และ `PASS check-decisions files=` — ถ้าตัวหลังตกเพราะ `review_on` เก่าหมดอายุ ให้ทำข้อ 0.1 ก่อน ไม่ใช่ข้าม

0.1 `(0, S1)` — ถ้า `check-decisions` ฟ้อง `review_on ... is not in the future`: เปิดไฟล์นั้น อ่านจริง แล้วตัดสินว่า (ก) ยังใช้ได้ → เพิ่มบรรทัด `reviewed: YYYY-MM-DD` + เลื่อน `review_on` เป็นรอบถัดไป หรือ (ข) เลิกใช้ → เขียน record ใหม่ที่มาแทน
   **ห้ามเลื่อนวันโดยไม่อ่าน** และห้ามลบ record เก่า — นี่คือการบ้านของ stage นี้ ไม่ใช่ troubleshooting

- สภาพที่ต้องมี: M8 gate ผ่าน (มี loop ที่รัน 3 สัปดาห์ติด) และ `personal\` ครบ 7 ไฟล์จาก M2 — ritual ข้อ 1 (grill-me) อ่านจากที่นั่น ไม่ใช่จากความจำ
- ถ้าไม่ครบ: `personal\` ไม่ครบ → M2 ข้อ 11; ยังไม่มี loop → M8 (venture ที่ไม่มีระบบรองรับจะกินเวลาทั้งสัปดาห์)
- อ่านก่อนเริ่ม: `$G\VENTURE.md` หน้าเดียว 7 ขั้น — stage นี้คือการใช้หน้านั้นกับ venture จริง 1 อัน ไม่มีขั้นใหม่

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับของจริง ไม่ใช่ความรู้)

- venture ที่มี **สมมติฐานที่ผิดได้** + วันหยุดที่เขียนไว้ล่วงหน้า (ไม่ใช่ "อีกสักพัก")
- ทางเลือกที่ถูกบันทึกว่าอะไรแพ้และแพ้เพราะอะไร — กันคำถามเดิมกลับมาทุกสัปดาห์
- การทดลองจริง 1 ครั้งที่มีทั้ง `expected` และ `observed` (ของที่ลองแล้ว ไม่ใช่แผนว่าจะลอง)
- คำตอบว่า "อะไรที่พิสูจน์แล้ว" ถูกเขียนกลับเข้า second brain ไม่ใช่ค้างในแชต

## 2. ทำอะไร

0. `(2, S1)` ประกาศ 3 ตัวแปรด้านบนซ้ำในเชลล์นี้ก่อนทำข้อถัดไป (session ใหม่ไม่มีตัวแปรจาก session ก่อน)

1. `(6, S1)` เลือก venture จริง + ตั้ง slug แล้วสร้างโฟลเดอร์ (agent เขียนไฟล์ในโฟลเดอร์ที่ไม่มีไม่ได้):
   ```powershell
   $slug = 'oat-cookies'          # อังกฤษตัวเล็ก คั่น '-'; เปลี่ยนเป็นของจริง
   New-Item -ItemType Directory -Force "$B\ventures\$slug" | Out-Null
   Set-Content "$B\notes\m9-slug.txt" -Value $slug -Encoding utf8NoBOM   # S2 อ่านค่านี้ด้วยคำสั่งในข้อ 5.1 ห้ามเดา
   ```
   เกณฑ์เลือก: มีคนจ่ายเงินจริงได้ภายใน 8 สัปดาห์ · คุณทำได้คนเดียว ≤6 ชั่วโมง/สัปดาห์ · ถ้าผิดคุณเสียไม่เกินงบใน `brief.md`

2. `(22, S1)` **grill-me** — วางพรอมป์นี้ทั้งก้อนใน agent (แทน `{{REPO}}` เป็น `C:\dev\second-brain`, `{{SLUG}}` เป็น slug จริง และ `{{GUIDE}}` เป็น `C:\dev\ai-workflow-guide` ก่อนวาง เพราะ agent ไม่เห็นตัวแปรในเชลล์ของคุณ):

   > อ่าน `personal\identity.md` `personal\heuristics.md` `personal\week-shape.md` ใน `{{REPO}}` ให้ครบก่อน
   > แล้วถามฉันเรื่อง venture `{{SLUG}}` **ทีละคำถาม** อย่างน้อย 5 ข้อ: ใครคือคนแรกที่จะซื้อ · เขารู้อะไรที่ทำให้เลือกฉัน · ทำไมยังไม่มีใครซื้อ · ถ้าขาดทุน 2 รอบจะหยุดเมื่อไร · อะไรที่จะไม่ยอมทำเพื่อขาย
   > ห้ามถามคำถามที่ตอบได้ด้วยการอ่านไฟล์ ห้ามเดาคำตอบแทนฉัน และห้ามสรุปจนกว่าฉันจะตอบครบ
   > เขียนผลลง `ventures\{{SLUG}}\interview.md` ตาม `{{GUIDE}}\templates\venture\interview.md` (คำถาม + คำตอบจริง + ช่องโหว่) ห้ามแตะไฟล์อื่น

   ถ้า agent ตอบเองโดยไม่ถาม = grill-me ล้มเหลว ให้เริ่มใหม่ — ไฟล์ที่ได้จะเป็นการเดา ไม่ใช่ข้อมูล

3. `(20, S1)` เขียน `brief.md` เอง (agent ช่วยจัด แต่ตัวเลขต้องมาจากคุณ): name · one-line bet · what i believe 3 ข้อ · what would prove me wrong · budget (เงิน + ชั่วโมง/สัปดาห์) · `stop_by:` ในอนาคต 4–8 สัปดาห์
   ```powershell
   Copy-Item "$G\templates\venture\brief.md" "$B\ventures\$slug\brief.md" -Force
   ```
   จากนั้นเปิดไฟล์ เติมทุกช่อง และแก้ `stop_by:` เป็นวันที่จริง (รูปแบบ `YYYY-MM-DD`)
   **`what would prove me wrong` ต้องเป็นตัวเลข** — ถ้าเป็น "มีคนไม่ชอบ" แปลว่ายังไม่พร้อมไปข้อ 4

4. `(22, S1)` **brainstorming** — สั่ง agent 1 รอบ แล้วบังคับให้ได้ 2–3 ทางที่ต่างกันจริง:
   > เสนอ 2–3 ทางในการทำ venture `{{SLUG}}` ให้ได้เป้าตาม `ventures\{{SLUG}}\brief.md` — แต่ละทางต้องบอก ทำอะไร/ข้อดี/ข้อเสีย/ย้อนกลับได้ไหม และห้ามเสนอทางที่ต่างกันแค่ราคา
   > เขียนลง `ventures\{{SLUG}}\options.md` ตาม `{{GUIDE}}\templates\venture\options.md` โดยหัวข้อขึ้นต้นด้วย `## option` ทุกทาง และ **ยังไม่ต้องเลือก**

   คุณเติม `## chosen` กับ `## rejected` เอง (ข้อ 5) — agent เลือกแทนไม่ได้ เพราะเกณฑ์อยู่ในหัวคุณ

5. `(18, S1)` **decision** — เขียน `decision.md`: เลือก 1 ทาง + criteria ที่วัดได้ + ตาราง expected effect + `review_on:` (วันเดียวกับ `stop_by` ได้)
   ```powershell
   Copy-Item "$G\templates\venture\decision.md" "$B\ventures\$slug\decision.md" -Force
   Copy-Item "$B\ventures\$slug\decision.md" "$B\decisions\$((Get-Date).ToString('yyyy-MM'))-$slug.md" -Force
   ```
   ไฟล์ที่สองคือสำเนาเข้า `decisions\` — เพราะ `check-decisions.ps1` อ่านเฉพาะโฟลเดอร์นั้น (decision ของ venture ต้องผ่านทั้งสองด่าน)
   `expected effect` ต้องมีตัวเลขก่อน/คาด/วันวัด — ถ้าเขียน "น่าจะดีขึ้น" ให้กลับไปแก้ `criteria`

**S1 จบที่นี่** — ได้ venture ที่มี brief + interview + options + decision ครบ, ยังไม่มีการทดลองใด ๆ (นั่นคือ S2)

5.1 `(2, S2)` ประกาศ 3 ตัวแปรซ้ำในเชลล์ใหม่ + อ่าน `$slug` คืนจากไฟล์ (ตัวแปรจาก S1 หายไปแล้ว — `Copy-Item` ในข้อ 8 จะเขียนลง `ventures\experiments.md` ถ้า `$slug` ว่าง):
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\second-brain'
   $S = Join-Path $env:LOCALAPPDATA 'second-brain'
   $slug = (Get-Content "$B\notes\m9-slug.txt" -Raw).Trim()
   Test-Path "$B\ventures\$slug"   # ต้องได้ True ก่อนไปข้อ 6
   ```

6. `(4, S2)` ตัดสินว่า **ต้องใช้ arena ไหม** (ขั้น 4 ของ `VENTURE.md`) — เงื่อนไขมีแค่สองข้อ:
   - decision นี้ **ย้อนกลับยาก** (เสียเงินก้อน เสียความสัมพันธ์ เสียสัญญา) หรือ
   - ลองมาแล้ว **2 รอบไม่ผ่าน** และยังไม่รู้ว่าเพราะอะไร

   ถ้าไม่เข้าเงื่อนไขทั้งสอง → ข้ามไปข้อ 8 ทันที (arena กับการลองจริงราคาเท่ากัน แต่การลองจริงให้ข้อมูลมากกว่า)

7. `(14, S2)` ถ้าเข้าเงื่อนไข: รัน arena ขนาด 4 (`N=4`, 19 calls, 7 waves) กับคำถามเดียวว่า "ระหว่างทางเลือกใน `options.md` ทางไหนควรเลือก เพราะอะไร"
   ผลลัพธ์เป็น **ข้อความ** — คุณอ่านแล้วเติม `## chosen` / `## rejected` ใน `options.md` เอง; arena ห้ามแตะไฟล์ใน `$B`
   ถ้าไม่รัน arena ในข้อนี้ ให้ใช้ 14 นาทีเขียนแผนการทดลองรอบแรกให้ละเอียดขึ้น (อะไร/วัดอะไร/กี่ครั้ง) แล้วไปข้อ 8

8. `(50, S2)` **รัน experiment จริง 1 ครั้ง** แล้วบันทึกผล:
   ```powershell
   Copy-Item "$G\templates\venture\experiments.md" "$B\ventures\$slug\experiments.md" -Force
   ```
   - เปลี่ยน **1 อย่าง** จากสภาพเดิม (เช่น browned butter 70% → 100%, ราคาเดียว → ไม่มีโปร, 1 ช่องทาง → เพิ่มกลุ่มออฟฟิศ)
   - `expected` เขียนก่อนทำ เป็นตัวเลข/สภาวะที่ตรวจได้
   - ลงมือทำจริง (อบ 3 ครั้ง / ประกาศ 1 ครั้ง / ส่ง 1 รอบ) แล้วจึงเติม `observed` — **ห้ามเดาผล**
   - `verdict` เป็น `ok` หรือ `wrong` เท่านั้น; `next` ห้ามว่าง
   - เพดาน: ถ้าการทดลองนี้ยังไม่จบใน 2 สัปดาห์ ให้ตัดสินด้วยข้อมูลที่มี (นั่นคือกติกาของ ritual ไม่ใช่ความล้มเหลว)

9. `(12, S2)` **review + write back** — อ่าน `brief.md` กับ `experiments.md` พร้อมกันแล้วตอบ 1 ประโยค: สมมติฐานจริงหรือไม่จริง
   แล้วเขียนกลับ second brain ตามชนิดของสิ่งที่เจอ:
   - เจอ **ตัวเลขจริง** (ต้นทุน/ราคาที่ขายได้) → แก้ `business\costs.md` หรือ `business\menu.md` พร้อม `path:line` ที่มา
   - เจอ **บทเรียน** (เช่น "คนไม่ได้ขาดของ แต่ขาดเหตุผลจะซื้อ") → 1 บรรทัดใน `knowledge\agent-lessons.md`
   - เจอว่า **เกณฑ์ตัดสินใจเปลี่ยน** → record ใหม่ใน `decisions\` ไม่ใช่แก้ของเก่า
   ไฟล์ที่ไม่อัปเดต = ritual ยังไม่จบ (คำตอบที่อยู่ในแชตหายเมื่อปิดหน้าต่าง)

10. `(8, S2)` ตรวจปิดท้าย:
    ```powershell
    & "$G\scripts\check-venture.ps1" -Repo $B
    & "$G\scripts\check-decisions.ps1" -Repo $B
    git -C $B add "ventures/$slug" decisions business knowledge
    git -C $B commit -m "feat(venture): $slug brief, options, decision, first experiment"
    git -C $B push
    ```

<!-- เวลา: S1 = 2+6+22+20+22+18 = 90/90 · S2 = 2+4+14+50+12+8 = 90/90 · รวม 2 session = 180 = time_h 3.0 x 60 -->

## 3. Artifact

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\ventures\<slug>\brief.md` | `$B` | ข้อ 1 (`New-Item -ItemType Directory -Force`) | มี `stop_by:` เป็นวันที่อนาคต + ตัวเลขงบ 3 บรรทัด |
| `$B\ventures\<slug>\interview.md` | `$B` | ข้อ 1 | ≥5 คำถามที่ agent ถามจริง + ช่องโหว่ที่ยังเปิดอยู่ (`check-venture` นับแถวในตาราง `## questions` — ต่ำกว่า 5 = ตก) |
| `$B\ventures\<slug>\options.md` | `$B` | ข้อ 1 | ≥2 `## option` ที่หัวข้อต่างกันจริง + `## rejected` 1 บรรทัด/ทาง |
| `$B\ventures\<slug>\decision.md` | `$B` | ข้อ 1 | `review_on:` อนาคต + criteria 3 ข้อ + ตาราง expected effect |
| `$B\ventures\<slug>\experiments.md` | `$B` | ข้อ 1 | ≥1 แถวที่ `expected` และ `observed` มีค่าจริง |
| `$B\decisions\YYYY-MM-<slug>.md` | `$B` | `decisions\` มีจาก `setup.ps1` | สำเนาของ decision (ข้อ 5) ที่ `check-decisions` อ่าน |

## 4. Gate

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| **มีวันหยุดจริง:** `brief.md` มี `stop_by:` เป็น `YYYY-MM-DD` | ข้อ 3 (คุณเติมเอง) | `& "$G\scripts\check-venture.ps1" -Repo $B` | `PASS check-venture ventures=` |
| **ทางเลือกถูกปฏิเสธอย่างมีเหตุผล:** `options.md` มี `## option` ≥2 และมี `## rejected` | ข้อ 4 + ข้อ 5 | `& "$G\scripts\check-venture.ps1" -Repo $B` | `PASS check-venture` (ถ้าตกมันพิมพ์ `FAIL ventures\<slug>/options.md:`) |
| **decision มีวันกลับมาอ่าน:** `decision.md` `review_on:` อยู่ในอนาคต และสำเนาเข้า `decisions\` แล้ว | ข้อ 5 (คำสั่ง copy 2 บรรทัด) | `& "$G\scripts\check-decisions.ps1" -Repo $B` | `PASS check-decisions files=` |
| **ทดลองจริง 1 ครั้ง:** `experiments.md` มี ≥1 แถวที่ `expected` + `observed` มีค่า (ไม่ใช่ `-`) | ข้อ 8 (คุณทำจริงก่อนเติม) | `& "$G\scripts\check-venture.ps1" -Repo $B` | `PASS check-venture ventures=1 live=1` |
| **คำตอบกลับเข้า brain:** ไฟล์ใน `business\` หรือ `knowledge\` ถูกแก้ใน session นี้ และ commit ขึ้น `origin` | ข้อ 9 + ข้อ 10 | `git -C $B log --name-only -1 -- business knowledge` แล้วกรองด้วย `Select-String` (คำสั่งเต็มใต้ตาราง) | เห็นชื่อไฟล์ของ module นั้นจริง เช่น `business/costs.md` หรือ `knowledge/agent-lessons.md` — status ว่างไม่ใช่หลักฐาน (ไม่ได้แก้อะไรก็ว่าง) |

```powershell
git -C $B log --name-only -1 -- business knowledge | Select-String '^(business|knowledge)/'
```

`check-venture` ยังบังคับ 5 อย่างจากไฟล์ และ `interview.md` ที่มีคำถามน้อยกว่า 5 แถวจะตกพร้อมเหตุผลที่ระบุไฟล์

`check-venture` ข้าม venture ที่มี `abandoned.md` ให้ (บรรทัด `SKIP ventures/<slug> abandoned`) — นั่นคือของที่ตั้งใจเก็บไว้ ไม่ใช่ความผิด

## 5. ติดตรงไหน → คำสั่งปลด

- `check-venture` ขึ้น `FAIL ... brief.md: missing stop_by:` → ไฟล์ถูก copy จาก template แล้วยังไม่ได้แก้: เปิด `$B\ventures\<slug>\brief.md` เติมบรรทัด `stop_by: YYYY-MM-DD` ใน front matter (วันที่จริง ไม่ใช่ `YYYY-MM-DD`)
- ขึ้น `FAIL ... options.md: 1 option section(s), need >=2` → ทางเลือกถูกเขียนเป็น bullet ไม่ใช่หัวข้อ: เปลี่ยนเป็น `## option 1 — <ชื่อ>` / `## option 2 — <ชื่อ>` และเพิ่ม `## rejected`
- ขึ้น `FAIL ... experiments.md: no row with expected + observed filled` → หัวตารางไม่มีคอลัมน์ `expected`/`observed` หรือยังไม่ได้ทำจริง: copy หัวตารางจาก `$G\templates\venture\experiments.md` แล้วเติมหลังทำจริงเท่านั้น
- `check-venture` ขึ้น `PRECONDITION no ventures\ folder` → ยังไม่ได้สร้างโฟลเดอร์ venture: กลับไปข้อ 1 (`New-Item -ItemType Directory -Force "$B\ventures\$slug"`)
- `check-decisions` ขึ้น `review_on ... is not in the future` ที่ไฟล์เก่า (ไม่ใช่ของ venture นี้) → ทำข้อ 0.1: อ่าน record นั้นจริง แล้วเลื่อน `review_on` พร้อม `reviewed:` หรือเขียน record ใหม่
- agent เขียน `interview.md` โดยไม่ได้ถามอะไรเลย (มีแต่คำตอบที่ฟังดูดี) → grill-me ถูกลัด: ลบไฟล์นั้นแล้วเริ่มข้อ 2 ใหม่ โดยสั่งชัดว่า "ถามทีละคำถาม ห้ามสรุปจนฉันตอบครบ" (ไฟล์ที่ agent เดาคือหลักฐานปลอม)
- `git -C $B push` ถูกปฏิเสธเพราะ upstream เปลี่ยน → `git -C $B pull --rebase` แล้ว push อีกครั้ง; ห้าม `--force`

## 6. ห้ามทำใน stage นี้

- ห้ามใช้ venture ตัวอย่าง/สมมติเพื่อให้ gate ผ่าน — gate นี้วัดของจริง ถ้าไม่มีของจริง ให้เลื่อน stage ไมใช่แต่ง venture
- ห้ามเปิด venture ที่ 2 ก่อนอันแรกมี `review_on` ที่ผ่านหรือ `abandoned.md` (กติกาข้อ 1 ของ `VENTURE.md`)
- ห้ามยืดการทดลองเกิน 2 สัปดาห์หรือเลื่อน `stop_by` เพื่อให้ทัน — ทั้งสองคือการเลี่ยงคำตอบ
- ห้ามแก้ `review_on`/`stop_by` ย้อนหลังให้ดูเหมือนทำตามแผน; ประวัติอยู่ใน git และมันจะเห็น
- ห้ามให้ agent เลือกทางแทน (ข้อ 5) หรือเขียน `observed` แทน (ข้อ 8) — สองจุดนี้คือ judgment ที่ stage นี้สร้าง
- ห้ามลบ venture ที่ทิ้งแล้ว: เขียน `abandoned.md` 1 ย่อหน้า แล้วปล่อยไว้

## 7. จบแล้วอะไรเปลี่ยน

**Capability:** "ผมมี ritual ที่รันซ้ำได้: ถูกถามก่อนเขียน brief, เขียนทางเลือกก่อนเลือก, ทดลอง 2 สัปดาห์แล้วบันทึกผลจริง และทุกคำตอบกลับเข้า brain — ผมไม่ต้องเริ่ม venture ใหม่ด้วยความรู้สึกอีก"

ปลดล็อก: เข้าสู่วงจรหลังจบหลักสูตร — venture ถัดไปใช้ `VENTURE.md` หน้าเดิม โดยไม่ต้องอ่าน stage นี้ซ้ำ; ไตรมาสละครั้งรัน `templates\personal-drift.md` เพื่อเช็กว่า `personal\` ยังตรงกับตัวคุณ (วิธีรัน 15 นาทีอยู่ใน `HANDOFF.md` หัวข้อ "หลังจบ M8")
