# 04 · competitor report — 10 field ตายตัว + ที่มา

ใช้ใน M4 ข้อ 2 — 1 ร้าน = 1 ไฟล์ = 1 commit · ผลลัพธ์เขียนที่
`knowledge/competitors/YYYY-MM-DD-<slug>.md` (relative จาก `$B`, `<slug>` = อังกฤษตัวเล็ก คั่น `-`)

## กติกา

1. ทุก field ต้องมี `source:` (URL หรือหลักฐานที่เปิดตามได้) + `accessed:` (วันที่เข้าถึงจริง `YYYY-MM-DD`)
2. ไม่มีข้อมูล → พิมพ์ `not_found` บรรทัดเดียวใน field นั้น **ห้ามเดา ห้ามประมาณ ห้ามเติมให้ครบ**
3. ห้ามใส่ตัวเลข (ราคา, ระยะ, เวลาเปิด) ที่ไม่มีในแหล่ง — ถ้าแหล่งบอก "ประมาณ 60–80" ให้เขียนตามนั้นพร้อมแหล่ง
4. ทุกข้อความ factual ต้องมาจากหน้าที่อ้างจริง ไม่ใช่ความจำของ agent
5. ถ้าเว็บบล็อก/อ่านไม่ได้: บอกตรง ๆ แล้วใช้ path สำรอง (ผู้ใช้ copy หน้าเว็บลง `inbox/<slug>-raw.md` แล้วสั่ง "สรุปจากไฟล์นี้เท่านั้น")
6. เขียนเสร็จแล้ว **commit + push เอง** ด้วย subject `research(competitors): add <name> YYYY-MM-DD` (M4)

## 10 field (ชื่อหัวข้อตรงกับ `templates/competitor-report.md`)

| # | field | ใส่อะไร |
| --- | --- | --- |
| 1 | `## name` | ชื่อร้านตามป้าย/แผนที่ |
| 2 | `## address` | ที่อยู่ + ระยะจากร้านเรา (กม.) |
| 3 | `## hours` | เวลาเปิด-ปิด (แยกวันถ้าไม่เท่ากัน) |
| 4 | `## price_range` | ช่วงราคาเครื่องดื่ม + หน่วยบาท + เมนูฐาน |
| 5 | `## signature_item` | เมนูเด่น 1–3 + ราคา |
| 6 | `## promo` | โปรที่ยังใช้ได้ + เงื่อนไข |
| 7 | `## atmosphere` | บรรยากาศ + กลุ่มลูกค้า |
| 8 | `## social` | ช่องทาง + handle/ลิงก์ |
| 9 | `## difference` | จุดที่เราต่าง 1–3 ข้อ (factual) |
| 10 | `## provenance` | เก็บข้อมูลอย่างไร + วันที่ไป |

ปิดท้ายด้วย:

- `## confidence` ≥3 แถว: `| field | high\|medium\|low | เหตุผล |`
- `## what-we-can-use` 3 ข้อ ที่ชี้ของจริงในไฟล์ (ไม่ใช่คำแนะนำลอย ๆ)

## ตัวอย่าง field ที่ถูก

```
## price_range

ลาเต้ร้อน 65–80 บาท · อเมริกาโน 55–65 บาท
source: https://example.com/menu
accessed: 2026-11-29
```

## เสร็จเมื่อ

- ไฟล์อยู่ที่ `knowledge/competitors/YYYY-MM-DD-<slug>.md` และมี 10 field ครบตามลำดับ
- ทุก field มี `source:` + `accessed:` (วันที่จริง ไม่เป็นอนาคต) หรือ `not_found` — ไม่มี field ที่ว่างหรือใส่ `-`
- `## confidence` ≥3 แถว มี high/medium/low + เหตุผลทุกแถว
- `check-report.ps1 -Repo $B -File <path> -Rules fields` และ `-Rules confidence` ผ่าน
- commit 1 อัน subject `research(competitors): add <name> YYYY-MM-DD` และ push แล้ว
