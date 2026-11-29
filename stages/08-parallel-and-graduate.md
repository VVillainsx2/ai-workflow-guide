---
stage: 8
title: หลาย agent + loop ที่รันเอง 3 สัปดาห์ติด
boundary: agent หลายตัวทำงานพร้อมกัน (disjoint output, integrator คนเดียว)
prereq: [m1, m2, m3, m4, m5, m6, m7]
time_h: 5.0
sessions: [90, 90, 90, 30]
payoff_at: S4
artifact: content/plan-<week>.md + inbox/<week>-post-1..3.md + content/published.md (≥2 แถว/สัปดาห์) + product/PRODUCT-NOTES.md
---

# M8 · หลาย agent + loop ที่รันเอง 3 สัปดาห์ติด

<!--
โครงเดียวกับทุก stage (design §2.1) — หัวข้อครบทั้ง 8 ข้อ
gate ของ stage นี้ = เกณฑ์ความสำเร็จของโจทย์ทั้งข้อ: ไม่มีข้อความยกเว้น
-->

**เวลากับปฏิทินเป็นคนละหน่วย — อ่านก่อนเริ่ม:** S1–S2 (180 นาที) จบในสัปดาห์แรก จากนั้นเข้าสู่ **ช่วงรอ ≥2 สัปดาห์ปฏิทิน**
ที่ loop เดินเองตาม `schedule.json` — ช่วงนี้ **ไม่กินเวลา session และไม่มี step ใดถูกนับนาทีระหว่างรอ** (ไม่มีอะไรให้ทำนอกจากรอรอบจันทร์);
S3–S4 (120 นาที) เริ่มได้เมื่อ **มีรอบ scheduled ที่สามอยู่จริง** เท่านั้น. รวม 4 session = 300 นาที = `time_h 5.0` แต่ปฏิทินจริงของ stage นี้ ≥3 สัปดาห์
— ถ้าอ่านว่า "5 ชั่วโมงจบ" จะเข้าใจผิดว่ากดให้เร็วขึ้นได้ ซึ่งทำไม่ได้ (นี่คือกับดักเดียวกับที่ gate ข้อ 1 จับ)

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3
& "$G\scripts\check-remote.ps1" -Repo $B
```

ต้องเห็น `PASS consecutive=` (คือ `consecutive=3`) หรือ — ก่อนครบ 3 สัปดาห์ — `PASS skip exit=3` จาก `check-runs` (อย่างหลังคือ "ยังไม่ถึง" ไม่ใช่ "ตก")

- สภาพที่ต้องมี: M6 ลงทะเบียน task แล้วและมี `$S\runs.jsonl`; M7 ผ่าน (`runbook.md` + `check-proof` ของ tool แรก); M4 มีรายงานคู่แข่งอย่างน้อย 1 ฉบับ
- ถ้าไม่ครบ: กลับไป M6 ข้อ 5 (task) — stage นี้ **ไม่สร้าง loop ใหม่** มันแค่รอให้ loop เดิมพิสูจน์ตัวเอง 3 สัปดาห์;
  ถ้าเพิ่งลงทะเบียน งานขนาน (ข้อ 1–4) ทำได้เลย แต่ gate ข้อ 1 ต้องรอวันจันทร์จริง

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน ไม่ใช่ความรู้)

- แผนคอนเทนต์สัปดาห์จาก 3 agent ที่ **ไม่เขียนทับกัน** และเขาคือคนรวม (integrator)
- หลักฐานว่ารอบอัตโนมัติสำเร็จ 3 ครั้งติด ห่างกัน ≥6 วัน และเริ่มในหน้าต่างจันทร์ 08:00–อังคาร 10:00
- tool ใหม่อีกตัวที่ติดตั้งได้ด้วย procedure เดิม (พิสูจน์ว่า procedure โอนย้ายได้ ไม่ใช่ความจำ)

## 2. ทำอะไร

0. `(2, S1)` ประกาศ 3 ตัวแปรด้านบนซ้ำในเชลล์นี้ก่อนทำข้อถัดไป
1. `(23, S1)` เปิด Orca (ติดตั้งไว้ตั้งแต่ M1) — session เดียว 1 agent ก่อน 15 นาที. ถ้าตั้งค่าไม่ผ่าน: **ไม่บล็อก** ทำข้อ 2 ด้วย 3 terminal ปกติแล้วค่อยกลับมา
2. `(65, S1)` ออกแบบ parallel แบบ disjoint — เขียนกติกาลง `$B\notes\runbook.md` หัวข้อ "parallel agents" ก่อนสั่งงาน:
   ```powershell
   $week = (Get-Date).ToString('yyyy-MM-dd')
   New-Item -ItemType Directory -Force "$B\inbox" | Out-Null
   $week    # ใช้เป็นชื่อไฟล์: "$B\inbox\$week-post-1.md" … "-3.md"
   Set-Content "$B\notes\m8-week.txt" -Value $week    # session ถัดไปอ่านค่านี้ ไม่ต้องเดาชื่อสัปดาห์
   ```
   - **1 agent = 1 ไฟล์ output เท่านั้น**: agent A → `$B\inbox\<week>-post-1.md`, B → `-post-2.md`, C → `-post-3.md`; ห้ามเขียนไฟล์เดียวกันแม้แต่ไฟล์เดียว
   - **brain เป็น read-only**: ทั้งสามอ่าน `business/` + `knowledge/` + `inbox/` ได้ แต่ห้ามแตะ (ไม่มีสิทธิ์เขียนนอกไฟล์ output ของตัวเอง)
   - **integrator คือเขา ไม่ใช่ agent**: เขารวมเป็น `$B\content\plan-<week>.md` (เลือก/เรียง/ตัด) — ไม่มี agent ตัวไหนรวมให้
   - ถ้า Orca ให้ worktree ต่อ agent: 1 agent = 1 branch, merge ทีละอัน (disjoint อยู่แล้วจึง merge ไม่ชน)
   - ทางถอย: ถ้าOrca ใช้ไม่ได้ ให้ 3 terminal/3 session ปกติในโฟลเดอร์เดียว — เงื่อนไข disjoint ยังครบเหมือนเดิม

**S1 จบที่นี่** — ได้กติกา disjoint + ชื่อไฟล์ output 3 ไฟล์ที่แน่นอน (ของที่ใช้ได้ ไม่ใช่การทดลอง)

3. `(60, S2)` รัน 3 agent จริง — ประกาศ `$week` ซ้ำก่อน (session ใหม่ไม่มีตัวแปรจาก S1) — ใช้ `cafe-copywriter` และมุมจากรายงานคู่แข่ง (M4) หนึ่งมุมต่อ agent:
   ```powershell
   $week = (Get-Content "$B\notes\m8-week.txt").Trim()   # ชื่อสัปดาห์เดียวกับ S1 (ห้ามเดา/ห้ามเปลี่ยนกลางทาง)
   ```
   > ใช้ skill `cafe-copywriter` เขียนโพสต์ 1 อันสำหรับมุม `<มุมของ agent นี้>` โดยอ้าง `business/menu.md` และ `business/promotions.md`
   > เขียนไฟล์เดียวที่ `inbox/$week-post-N.md` (โพสต์เดี่ยวตาม schema — ไม่มี `## post N` ห่อ) ห้ามแตะไฟล์อื่น ห้าม commit

   ก่อนวาง prompt ให้ agent: แทน `$week` และ `N` ด้วยค่าจริง (หรือพิมพ์ prompt ในเชลล์ด้วย `"..."` ให้ interpolate) — ไม่งั้น agent จะสร้างโฟลเดอร์ชื่อ `$week`
4. `(30, S2)` integrate: เขาเลือก/เรียง/ตัด แล้วเขียน `$B\content\plan-<week>.md` เอง (agent ไม่ได้เขียนไฟล์นี้)
   จากนั้นตรวจทุกไฟล์ด้วยคำสั่งเดียวกัน — โพสต์เดี่ยวจึงไม่ต้องใช้ `-Draft`:
   ```powershell
   & "$G\scripts\check-copy.ps1" -Repo $B -File "inbox\$week-post-1.md"
   & "$G\scripts\check-copy.ps1" -Repo $B -File "inbox\$week-post-2.md"
   & "$G\scripts\check-copy.ps1" -Repo $B -File "inbox\$week-post-3.md"
   ```
   commit ทีละไฟล์ (`git -C $B add` ระบุ path เสมอ) เพื่อให้ `git log --name-only` แสดงว่าแต่ละ commit แตะไฟล์ของตัวเอง
   **ตอนโพสต์จริง (พุธ) เติมแถวใน `$B\content\published.md` 1 แถวต่อ 1 โพสต์** — นี่คือ producer ของ gate 6 ที่ไม่มีใครทำแทนได้:
   4 คอลัมน์ตามหัวตาราง `setup.ps1` (`| date | platform | file | published_by |`) ห้ามเว้นช่อง (ช่องไหนไม่มีค่าให้เขียน `-`):
   ```powershell
   Add-Content "$B\content\published.md" -Encoding utf8NoBOM `
     -Value "| $((Get-Date).ToString('yyyy-MM-dd')) | ig | inbox/$week-post-1.md | <ชื่อเจ้าของ> |"
   ```
   3 สัปดาห์ × 2 โพสต์ = **6 แถว** (+ แถวแรกจาก M5 = 7) — ไม่เติมแถว = gate 6 ตกทั้งที่ loop ทำงานถูก (และ "loop ทำงานแต่ไม่มีคนอ่าน" คือความล้มเหลวที่ stage นี้วัด)

**S2 จบที่นี่** — ได้แผนสัปดาห์ที่ผ่าน `check-copy` ทุกไฟล์ + commit ที่แยกกันชัดเจน

5. `(20, S3)` ประกอบ loop ให้เป็นวงเดียวกัน (จันทร์ automation สร้าง draft → อังคารเขาเลือก/แก้ → พุธโพสต์ + เติมแถว `published.md` → ศุกร์ reflect + อัปเดต `business/` ถ้าราคาเปลี่ยน)
   แล้วเขียนลง `$B\notes\runbook.md` หัวข้อ "weekly loop" 4 บรรทัดตายตัว — บรรทัดพุธต้องมีทั้ง "โพสต์" และ "เติม 1 แถวใน `content\published.md`"
   เพราะแถวในตารางคือหลักฐานเดียวที่พิสูจน์ว่ามีคนอ่านจริง
6. `(15, S3)` **smoke ritual — ผลิต `$S\smoke\<date>\q1.md` ของสัปดาห์นี้** (gate 4 อ่านไฟล์นี้; ก่อนหน้านี้มีแต่บรรทัดโบนัสที่ไม่มีใครรัน จึงไม่มี producer):
   ```powershell
   $d = (Get-Date).ToString('yyyy-MM-dd')
   & "$G\scripts\smoke.ps1" -Repo $B -Guide $G; $LASTEXITCODE        # ต้อง 0 → PASS 3 questions cited
   $prev = Get-ChildItem "$S\smoke" -Directory | Where-Object Name -ne $d | Sort-Object Name | Select-Object -Last 1
   foreach ($q in 'q1','q2','q3') { Compare-Object (Get-Content "$($prev.FullName)\$q.md") (Get-Content "$S\smoke\$d\$q.md") }
   ```
   `Compare-Object` ที่ไม่พิมพ์อะไรเลยทั้งสามข้อ = ถ้อยคำเดิม (นั่นคือผลที่ต้องการ); ถ้ามี diff ให้จด **1 บรรทัด** ใต้ "weekly loop" ใน `$B\notes\runbook.md`:
   `smoke-<date>: q1 same / q2 same / q3 changed: <ข้อความที่ต่าง>` — diff คือหลักฐานว่า brain เปลี่ยน ไม่ใช่ใบสั่งให้แก้คำตอบให้เหมือน
   (สัปดาห์แรกยังไม่มี `$prev`: จด `smoke-<date>: baseline` แล้ววัด diff จริงสัปดาห์ถัดไป)
7. `(25, S3)` **graduation check — เกณฑ์ความสำเร็จของโจทย์ ตรวจตรง ๆ ไม่มีข้อความยกเว้น**:
   ```powershell
   & "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3
   ```
   ต้องผ่าน `PASS consecutive=` (คือ `consecutive=3 gap>=6 span>=12`) ภายใต้กติกา: **3 รอบที่ (ก) ผ่าน scheduler (ข) exit 0 (ค) มี commit ใหม่ (ง) เนื้อหาไม่ซ้ำ
   (จ) เริ่มในหน้าต่างจันทร์ 08:00–อังคาร 10:00 และ (ฉ) ห่างกัน ≥6 วันต่อคู่ + ช่วงแรก→หลัง ≥12 วัน**
   ถ้ารอบใดล้มหรืออยู่นอกหน้าต่าง `check-runs` กรองมันออกให้แล้ว — นับใหม่จากรอบที่ถูกต้องถัดไป (ไม่ใช่ "เริ่มนับหนึ่งใหม่ทั้งหมด")
   แล้วยืนยันว่าคนอ่านจริง: `content\published.md` ต้องมีโพสต์จริง ≥2 ในแต่ละสัปดาห์ที่ตรงกับ 3 รอบนั้น
8. `(30, S3)` **ติดตั้ง tool ใหม่ที่ยังไม่เคยติดตั้ง** ด้วย procedure เดิมจาก M7 ข้อ 2 (จับเวลา 30 นาที, 5 บรรทัดครบ, `negative:` ต้องล้มเหลวจริง)
   — gate นี้บอกว่า procedure โอนย้ายได้ ไม่ใช่ความจำ; ห้ามใช้ tool ตัวเดิมจาก M7 และ tool แรกของ M7 ต้องยังผ่านซ้ำ

<!-- เวลา: S1 = 2+23+65 = 90/90 · S2 = 60+30 = 90/90 · S3 = 20+15+25+30 = 90/90 -->

9. `(15, S4)` เขียน `$B\product\PRODUCT-NOTES.md` 3 บรรทัด (อะไรที่คนนอกจะติด / ต้องมีตัวอย่างอะไรเพิ่ม / ต้องตัดอะไร) —
   **หลังผ่าน gate ข้อ 1 แล้วเท่านั้น** และต้องสร้างโฟลเดอร์ก่อน (agent เขียนไฟล์ในโฟลเดอร์ที่ไม่มีไม่ได้):
   ```powershell
   New-Item -ItemType Directory -Force "$B\product" | Out-Null
   Set-Content "$B\product\PRODUCT-NOTES.md" -Encoding utf8NoBOM -Value @(
     '# PRODUCT-NOTES', "created: $((Get-Date).ToString('yyyy-MM-dd'))",
     'friction:', 'needs-example:', 'cut:')
   ```
   แล้วให้ agent เติม 3 หัวข้อจากที่เขาเล่า (ตัวไฟล์ต้องมีจริงก่อน)
10. `(15, S4)` ทบทวน gate ทั้ง 6 ข้อทีละข้อ แล้วปิดท้าย:
   ```powershell
   git -C $B add content product knowledge
   git -C $B commit -m "chore(m8): weekly plan, product notes, graduation"
   git -C $B push
   & "$G\scripts\check-remote.ps1" -Repo $B
   ```

<!-- เวลา: S4 = 15+15 = 30/30 · รวม 4 session = 300 = time_h 5.0 × 60 -->

## 3. Artifact

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\inbox\<week>-post-1.md` … `-3.md` | `$B` | `setup.ps1` (มีแล้ว) | 3 ไฟล์ disjoint, `check-copy` ผ่านทุกไฟล์ |
| `$B\content\plan-<week>.md` | `$B` | `setup.ps1` (มีแล้ว) | เขาเขียนเอง (integrator), committed |
| `$B\content\published.md` | `$B` | `setup.ps1` (มีแล้ว) | 1 แถว/โพสต์ที่ออกจริง (ข้อ 4 + M6 ข้อ 9) → 6 แถวใน 3 สัปดาห์ |
| `$B\product\PRODUCT-NOTES.md` | `$B` | ข้อ 9 (`New-Item -ItemType Directory -Force "$B\product"`) | committed หลัง gate ผ่าน |
| `$B\notes\tooling-log.md` | `$B` | มีแล้ว | tool ที่ 2 มี 5 บรรทัด, gitignored |
| `$B\knowledge\agent-lessons.md` | `$B` | M1 ข้อ 14 | **11 drill** ต่อกัน: A–C (3) + W1–W4 (4) + D1–D4 (4), committed |

## 4. Gate = เกณฑ์ความสำเร็จของโจทย์

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| **Loop จริง 3 สัปดาห์:** 3 รอบที่ผ่านการกรอง (scheduled + exit 0 + commit ใหม่ + เนื้อหาไม่ซ้ำ + เริ่มในหน้าต่าง trigger) และ **ห่างกัน ≥6 วันต่อคู่ + ช่วงรวม ≥12 วัน** | `check-runs.ps1` อ่าน `$S\runs.jsonl` + `$S\schedule.json` (กรองก่อนนับ ไม่ใช่ "3 แถวล่าสุด") | `& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3` | `PASS consecutive=` |
| **ขนานแบบ disjoint + บันทึกครบ 11 drill:** 3 ไฟล์ `inbox\<week>-post-*.md` มีจริง, `git -C $B log --name-only` แสดงว่าแต่ละ commit แตะไฟล์ของตัวเอง (หรือ 1 integration commit แตะเฉพาะ plan), ทุกไฟล์ผ่าน schema และ `agent-lessons.md` มีครบ **11 drill (A–C = 3, W1–W4 = 4, D1–D4 = 4)** ไม่ใช่ 8 | git (ประวัติไฟล์) + `check-copy.ps1` + `check-notes.ps1` | `$week = (Get-Content "$B\notes\m8-week.txt").Trim(); & "$G\scripts\check-copy.ps1" -Repo $B -File "inbox\$week-post-1.md"` (ทำซ้ำกับ `-post-2` และ `-post-3`)<br>`& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need A,B,C,W1,W2,W3,W4,D1,D2,D3,D4` | `PASS check-copy` + `PASS check-notes drills=` (`count=11`; ถ้าขาดตัวใดมันพิมพ์ `FAIL drill <X> : ...` ตรงบรรทัดนั้น) |
| **ติดตั้งอะไรก็ได้:** tool **ใหม่** ที่ยังไม่เคยติดตั้ง ผ่าน 5 บรรทัด (รวม `negative:` ที่ล้มเหลวจริง) ภายใน session นี้ และ tool ของ M7 ยังผ่านซ้ำ | `check-proof.ps1` อ่าน `notes\tooling-log.md` | `& "$G\scripts\check-proof.ps1" -Repo $B -Tool <new>` | `PASS check-proof tool=` |
| **Brain ทันสมัย + เขาเป็นเจ้าของ:** session ใหม่ (ไม่มี context) ตอบ 3 คำถาม canary ด้วยถ้อยคำเดิมทุกสัปดาห์ พร้อม citation จริง — **ไม่เปิด `-RequireNumber`** เพราะคำตอบที่ถูกหลายข้ออ้างบรรทัด prose; `smoke.ps1` เขียนคำตอบเป็น `$S\smoke\<date>\q1.md` (ไม่ใช่ไฟล์ใน repo) และข้อ 6 คือ producer ของมัน (ไม่ใช่บรรทัดโบนัส) | `smoke.ps1` (ข้อ 6) เขียน `$S\smoke\<date>\q1.md` → `check-citations` ตรวจ path:line | `$d = (Get-ChildItem "$S\smoke" -Directory &#124; Sort-Object Name &#124; Select-Object -Last 1).Name; & "$G\scripts\check-citations.ps1" -Repo $B -Answer "$S\smoke\$d\q1.md" -Min 3` | `PASS check-citations` |
| **ทุกอย่างอยู่บน GitHub ไม่ใช่โน้ตบุ๊ก:** `origin/main` = HEAD, ไม่มี commit ค้าง | `check-remote.ps1` (`rev-list --count '@{u}..HEAD'` = 0) | `& "$G\scripts\check-remote.ps1" -Repo $B` | `PASS upstream=` |
| **คนอ่านจริง:** `content\published.md` มีแถวที่โพสต์จริง **≥6 แถว** (2 โพสต์/สัปดาห์ × 3 สัปดาห์) ทุกแถวมี **4 คอลัมน์** ตามหัวตารางที่ `setup.ps1` สร้าง (`date`, `platform`, `file`, `published_by`) ไม่มีช่องว่าง (ช่องไหนไม่มีค่าให้เขียน `-`) และคอลัมน์ `date` กระจาย ≥3 สัปดาห์ (อ่านด้วยตา — `check-table` นับรูปตาราง ไม่ได้อ่านความหมาย) | ผู้เรียนเติมแถวเมื่อโพสต์จริง: ข้อ 4 (M8) และ M6 ข้อ 9 — ถ้าไม่มีสองข้อนี้ gate จะไม่มี producer | `& "$G\scripts\check-table.ps1" -File "$B\content\published.md" -Cols 4 -Min 6` | `PASS check-table cols=` |

คำถาม canary ทั้ง 3 ข้อ (ถ้อยคำ literal จาก `$G\prompts\07-smoke.md` — ห้าม paraphrase เพราะสิ่งที่วัดคือ diff ของคำตอบระหว่างสัปดาห์):

```
cite-structure: Which three files define what an agent may write in this repo? Answer in Thai, one line per file, each line ending with path:line.
```

```
cite-source: Which file holds the numbers this week's content plan must come from? Answer in Thai with path:line.
```

```
cite-rule: Which line states the rule for files that hold prices? Answer in Thai with path:line.
```

**โบนัส (ไม่นับ):** `& "$G\scripts\smoke.ps1" -Repo $B -Guide $G` รันทั้ง ritual ชั้นที่ 1 ในคำสั่งเดียว (3 คำถาม + `check-citations` + 3 แถวท้าย `runs.jsonl` + `NEEDS-HUMAN-*` + `Get-ScheduledTaskInfo`)

## 5. ติดตรงไหน → คำสั่งปลด

- agent หลายตัวเขียนไฟล์เดียวกัน (ไฟล์ถูกทับ/เนื้อหากระโดด) → ตรวจว่า prompt ระบุ path ของ agent ตัวเอง 1 path:
  `git -C $B log --name-only -3` ต้องเห็น 1 commit = 1 ไฟล์; ถ้าไม่ ให้แยก worktree ต่อ agent (`git -C $B worktree add ..\second-brain-b -b post-b`)
- ขึ้น `SKIP 1 eligible` หรือ `FAIL gap 0 day(s)` จาก `check-runs` → กำลังนับรอบซ้อม: รอบที่กดรันด้วยมือในวันเดียวกันไม่ใช่สัปดาห์ —
  ตรวจ `Get-Content $S\runs.jsonl -Tail 3` แล้วรอจันทร์ถัดไป; ถ้าเห็น `outside window` ให้แก้ `-WakeToRun`/เครื่องต้องเสียบปลั๊ก
  หรือแก้ `$S\schedule.json` ให้ตรงกับ trigger ที่ลงทะเบียนจริง (ทั้งสองต้องตรงกัน ไม่ใช่แก้ข้างเดียว)
- ขึ้น `FAIL span ...` จาก `check-runs` → รอบที่กรองได้ห่างกันจริงแต่กลุ่มยังสั้นเกิน 12 วัน: ยังไม่ครบ 3 สัปดาห์ รอรอบถัดไป (นี่คือเกณฑ์ ไม่ใช่บั๊ก)
- ขึ้น `Set-Content : Could not find a part of the path '...\product\PRODUCT-NOTES.md'` → โฟลเดอร์ยังไม่มี:
  `New-Item -ItemType Directory -Force "$B\product" | Out-Null` แล้วรันซ้ำ
- `check-runs` ผ่านแต่ `check-remote` ตก → draft ยังค้างบนเครื่อง: `git -C $B push` (รอบ scheduled ไม่ push ให้ เพราะการขึ้น GitHub เป็นการกระทำของเขา)
- tool ใหม่ติดตั้งไม่ผ่านใน 30 นาที → เลือกตัวที่เล็กกว่า **ห้ามใช้ตัวเดิมจาก M7** (gate วัดการถ่ายทอด procedure) และจด `finding:` + output ดิบ
- `check-table` ฟ้อง `N cells, expected 4` ที่ `content\published.md` → แถวไม่ได้มี 4 คอลัมน์ตามหัวตารางที่ `setup.ps1` สร้าง:
  ถ้าเห็น 5 เซลล์แปลว่าคุณลอกหัวตารางจาก `templates\published.md` (คนละชุดคอลัมน์) — เขียนแถวให้ตรงกับหัวตารางที่อยู่ในไฟล์จริงและเว้นช่องไหนให้ใส่ `-`
- `check-table` ฟ้อง `rows < -Min 6` → ยังไม่มีแถวจากสัปดาห์ก่อน ๆ: แถวถูกเติมตอน **โพสต์จริง** (ข้อ 4 / M6 ข้อ 9) ไม่ใช่ตอน draft
  — ถ้า loop ทำงานแต่ตารางว่าง แปลว่าคนไม่ได้อ่าน/โพสต์ ซึ่งคือสิ่งที่ gate ข้อ 6 วัด

## 6. ห้ามทำใน stage นี้

- ห้ามให้ agent 2 ตัวเขียนไฟล์เดียวกัน หรือให้ agent เป็น integrator (เขาต้องเป็นคนรวม — นั่นคือส่วนที่ยังไม่ควร automate)
- ห้ามแก้ `$S\runs.jsonl`, `$S\schedule.json` (ให้ตรงกับ trigger จริงเท่านั้น) หรือ `$G\scripts\check-runs.ps1` เพื่อให้ `consecutive=3` ผ่าน
- ห้ามนับรอบ manual/`-DryRun`/รอบที่เนื้อซ้ำเป็นสัปดาห์ — และห้ามลบ `$S\last-content-sha.txt`
- ห้าม publish เองหรือให้ agent publish; ห้าม `git push --force`; ห้าม `git add -A`
- ห้ามเขียน `product/` ก่อน gate ข้อ 1 ผ่าน (การเขียนเรื่องสินค้าก่อนมีหลักฐานคือกับดัก)
- ห้ามเพิ่ม agent ตัวที่ 4 เพื่อ "ให้เร็วขึ้น" ก่อน 3 ไฟล์เดิมผ่าน `check-copy` ทุกไฟล์

## 7. จบแล้วอะไรเปลี่ยน

**Capability:** "ผมมีระบบที่สร้าง content รายสัปดาห์เอง 3 สัปดาห์ติด ผมแค่เลือก ผมติดตั้งของใหม่ได้ทุกตัวด้วยการพิสูจน์ และทุกอย่างอยู่บน GitHub ไม่ใช่แค่บนโน้ตบุ๊ก"

ปลดล็อก: ไม่มี gate ถัดไปในหลักสูตร — ที่เหลือคือ ritual 3 ชั้นจาก M7 ข้อ 12 (สัปดาห์/เดือน/ไตรมาส) ที่ทำให้ความสามารถนี้ไม่เน่าตามเวลา;
`appendix-A-coding-with-agents.md` เปิดใช้ได้ก็ต่อเมื่อ gate ทั้ง 6 ข้อของ stage นี้ผ่านแล้วเท่านั้น
