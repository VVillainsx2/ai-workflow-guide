---
title: brain-schema
version: 1
---

# brain-schema — โฟลเดอร์ไหนเก็บอะไร

หลักเดียว: **agent ตัวใหม่เปิด repo นี้ ต้องหาไฟล์ที่ถูกต้องได้ใน 1 นาที**
ทุกไฟล์ `.md` เป็น UTF-8 ไม่มี BOM · ชื่อไฟล์อังกฤษ ตัวเล็ก คั่นด้วย `-` · 1 เรื่อง = 1 ไฟล์

## 1. `personal/` — ตัวเจ้าของ (grillme, M2)

| ไฟล์ | เก็บอะไร |
| --- | --- |
| `identity.md` | บทบาท เป้าหมาย ข้อจำกัด เวลาที่มีจริง |
| `habits.md` | ทำงานแบบไหน ชอบ/ไม่ชอบอะไร |
| `heuristics.md` | กติกาตัดสินใจที่เจ้าของยอมรับว่าจริง |

กติกา: ไฟล์ละ ≥5 ข้อ ข้อละ 1 บรรทัด และขึ้นต้นด้วยเลข (`1.` / `- 1.`) เพราะ `check-brain -Rules personal` นับบรรทัดที่ขึ้นต้นด้วยเลข
หัวไฟล์ใส่ `source: grillme YYYY-MM-DD`

## 2. `business/` — ข้อมูลร้านที่ตรวจได้

| ไฟล์ | เก็บอะไร |
| --- | --- |
| `menu.md` | เมนู + ราคา + ขนาด/หน่วย (คอลัมน์แรก = ชื่อเมนู) |
| `costs.md` | ต้นทุนต่อหน่วย + ที่มา |
| `costs-YYYY-MM.md` | ใบเสร็จ/ต้นทุนรายเดือน |
| `suppliers.md` | ผู้ขาย เงื่อนไขส่งของ |
| `brand-voice.md` | โพสต์ตัวอย่าง 3 อัน + คำห้ามใช้ + คำที่ร้านใช้ |
| `promotions.md` | โปรที่ยังใช้ได้ |
| `sales-YYYY-MM.md` | ยอดขายรายเดือน (export จาก POS) |

`costs.md` ต้องมีหัวตารางคอลัมน์เหล่านี้เป๊ะ ๆ (ตัวพิมพ์เล็ก):

| item | qty | unit | cost_thb | source |
| --- | --- | --- | --- | --- |

- `unit` = หน่วยจริง (`กรัม`, `มล.`, `แก้ว`) ห้ามเว้น ห้ามใส่ `-`
- `cost_thb` = ตัวเลขล้วน (`12.50`) ไม่ใส่ `฿` หรือ `บาท`
- `source` = เลขใบเสร็จ/วันที่/ชื่อร้านผู้ขาย ห้ามเว้น
- **กฎหน่วย+ที่มา:** ตัวเลขที่ไม่มีหน่วยและไม่มีที่มา = ยังไม่ใช่ข้อมูล ใช้ตัดสินใจไม่ได้
- `menu.md` / `promotions.md` ใช้ตารางที่คอลัมน์แรกเป็นชื่อแถว เพราะ `check-copy` ตรวจว่าตัวเลขทุกตัวอยู่ในแถวที่ถูกเอ่ยชื่อ

## 3. `knowledge/` — สิ่งที่เรียนรู้แล้ว

| ที่ | เก็บอะไร |
| --- | --- |
| `knowledge/competitors/YYYY-MM-DD-<slug>.md` | รายงานคู่แข่ง 1 ร้าน = 1 ไฟล์ |
| `knowledge/competitors/_action-YYYY-MM-DD.md` | ข้อที่เลือกไปใช้จริง + สิ่งที่จะวัด |
| `knowledge/agent-lessons.md` | บทเรียน agent (ที่เดียวของหลักสูตร) — drill ตามรูปแบบ `templates/agent-lessons.md` |

กติกา: 1 ร้าน 1 ไฟล์ 1 commit — ห้าม append ร้านใหม่ทับไฟล์เดิม · ชื่อไฟล์ขึ้นต้นด้วยวันที่เข้าถึง

## 4. `knowledge/competitors/` — รายงานคู่แข่ง

ไฟล์ละ 1 ร้าน ใช้ `templates/competitor-report.md` → 10 field + `## confidence` ≥3 แถว + `## what-we-can-use` 3 ข้อ
ห้ามมีไฟล์รวมหลายร้าน และห้ามใส่ตัวเลขที่ไม่มี `source:` + `accessed:`

## 5. `decisions/` — บันทึกการตัดสินใจ

ชื่อ: `YYYY-MM-<slug>.md` (เช่น `2026-11-latte-price.md`)
ใช้ `templates/decision-record.md` ทุกครั้ง และ front matter ต้องมี `review_on:` เป็นวันในอนาคต
`evidence` ทุกบรรทัดเป็น `path:line` ที่เปิดตามได้จริง · ไฟล์นี้เข้า git (ประวัติการตัดสินใจคือของร้าน)

## 6. `inbox/` — ของดิบ ของที่ยังไม่ถูกจัด

| ไฟล์ | เก็บอะไร |
| --- | --- |
| `inbox/<หัวข้อ>-raw.md` | ข้อมูลดิบที่ยังไม่กลั่น (ใบเสร็จ, หน้าเว็บ, บันทึกเสียงถอดความ) |
| `inbox/weekly-YYYY-MM-DD-HHmmss.md` | draft จาก `weekly-content.ps1` (commit) |
| `inbox/weekly-log-YYYY-MM-DD-HHmmss.md` | log ของรอบนั้น (gitignore — ของเครื่อง) |
| `inbox/NEEDS-HUMAN-YYYY-MM-DD.md` | flag จาก `watchdog.ps1` (gitignore) |
| `inbox/smoke-YYYY-MM-DD.md` | ผล canary รายสัปดาห์ |

กติกาเดียว: ไฟล์ที่อายุเกิน 7 วันต้องถูกย้ายออกหรือลบ (ยกเว้น `weekly-log-*`, `NEEDS-HUMAN-*`, `weekly-*.md` ที่ยังไม่ถึงรอบอ่าน)

## 7. `skills/` — skill ที่เป็นของร้าน

โครง: `skills/<skill-name>/SKILL.md` — โฟลเดอร์นี้คือตัวจริง
`.claude/skills/<skill-name>` เป็นแค่ทางเข้า (junction) หรือ copy ที่มี `sync:` ใน `notes/tooling-log.md`
ถ้าเป็น copy: แก้ตัวจริงแล้วต้อง copy ใหม่ + อัปเดต `sync:` ทุกครั้ง ไม่งั้น `check-skill-link` รายงาน `drifted`

## 8. `content/` — แผนและประวัติการโพสต์

| ไฟล์ | เก็บอะไร |
| --- | --- |
| `content/published.md` | ทุกโพสต์ที่ออกจริง 1 แถว/โพสต์ (หัวตารางจาก `templates/published.md`) |
| `content/plan-YYYY-Wnn.md` | แผนสัปดาห์ (M8) รวม draft จากหลาย agent |

กติกา: `published.md` เติมได้เฉพาะโพสต์ที่ออกจริงแล้ว และต้องมีชื่อคนตรวจก่อนโพสต์

## 9. `scratch/` — ที่ทดลอง (gitignore)

ของที่ยังไม่ควรเข้า git: draft ที่ถูกตัดทิ้ง, `weekly-*.md` จาก `-DryRun`, ไฟล์ทดลอง skill
ไม่มีอะไรใน `scratch/` เป็นหลักฐานของ gate — ถ้าต้องอ้าง ต้องย้ายไป `notes/` หรือโฟลเดอร์ถาวรก่อน

## 10. `notes/` — ของเครื่องนี้ (gitignore)

`cli-contract.md` `walls.md` `runbook.md` `verify-*` `answer-*` `tooling-log.md` `capability-ledger.md` `copy-*`
ไฟล์พวกนี้ผูกกับเครื่อง/รอบนั้น ไม่ใช่ประวัติร้าน จึงไม่ commit — แต่ gate หลายข้ออ่านจากที่นี่ (เช่น `walls.md`)

## `product/` — สร้างที่ M8 เท่านั้น

ยังไม่มีจนถึง M8 ข้อ 8 (`New-Item -ItemType Directory -Force`) — ก่อนหน้านั้นการเขียนเรื่องสินค้าคือกับดัก

## กติกาการตั้งชื่อ (ใช้ทั้ง repo)

- วันที่นำหน้าเสมอเมื่อไฟล์เกี่ยวกับวัน: `YYYY-MM-DD-`
- เดือน: `YYYY-MM-` · สัปดาห์: `YYYY-Wnn`
- slug อังกฤษ ตัวเล็ก คั่น `-` ห้ามช่องว่างหรืออักษรไทยในชื่อไฟล์
- 1 เรื่อง = 1 ไฟล์ — ไม่มี `misc.md`, `notes.md`, `temp.md` ในโฟลเดอร์ถาวร

ใช้เมื่อ: M1 ข้อ 6 (`setup.ps1` สร้างโฟลเดอร์) และ M2 ข้อ 11 (agent เขียน `personal/`) — ทุกไฟล์ที่ agent สร้างต้องตรงตารางนี้
