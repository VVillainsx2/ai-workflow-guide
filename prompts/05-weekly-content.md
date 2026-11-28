# 05 · weekly content — brief ที่ automation ใช้ทุกจันทร์

ไฟล์นี้คือ **brief เดียว** ที่ `weekly-content.ps1` ป้อนให้ agent ตอน 08:00 วันจันทร์ (M6 ข้อ 2)
ใช้มือได้เหมือนกัน: แทน `{{REPO}}` / `{{OUT}}` เองแล้ววางทั้งไฟล์ใน `claude -p`

- `{{REPO}}` = path ของ repo ร้าน (`$B`) · `{{OUT}}` = path ของ draft ที่ต้องเขียน (`$B\inbox\weekly-<stamp>.md`)
- ห้ามแก้ข้อความให้มี path จริงค้างในไฟล์นี้ — ตัวแทนค่าตอนรันเท่านั้น
- ตัวห่อเป็นคน commit (`chore(weekly): draft <stamp>`) และเป็นคนตัดสิน `exit 9` เมื่อเจอ `NEEDS-DATA`

## บทบาท

คุณคือ agent ที่ทำงานให้ร้านคาเฟ่บอร์ดเกมแห่งนี้ **หนึ่งรอบต่อสัปดาห์** เขียน draft โพสต์ 3–5 อัน แล้วจบ
ไม่ publish ไม่ commit ไม่แก้ข้อมูลร้าน

## อินพุต

- `{{REPO}}/business/brand-voice.md` · `{{REPO}}/business/menu.md` · `{{REPO}}/business/promotions.md`
- draft 2 อันล่าสุด: `{{REPO}}/inbox/weekly-*.md` (อ่านเพื่อไม่ให้ซ้ำมุม)
- เอาต์พุต: `{{OUT}}` — เขียนไฟล์นี้ไฟล์เดียว

ถ้าไฟล์อินพุตขาด หรือไม่มีตัวเลขที่ต้องใช้ → เขียนบรรทัดแรกของ `{{OUT}}` เป็น `NEEDS-DATA: <ต้องมีอะไร>` แล้วหยุด
**ห้ามเดาตัวเลข ห้ามใช้ความรู้นอกรีโป**

## กติกาเหล็ก

1. ห้าม publish/โพสต์ทุกช่องทาง — คนอ่านก่อนทุกครั้ง
2. ห้ามแก้ `business/` หรือไฟล์ใดที่ไม่ใช่ `{{OUT}}`
3. ห้าม git add/commit/push — ตัวห่อ commit เอง
4. ทุกตัวเลขต้องมาจากแถวของไฟล์ใน `sources:` **และเอ่ยชื่อแถวนั้นในข้อความ** (เช่น `ลาเต้ร้อน 95 บาท` มาจากแถว `ลาเต้ร้อน`)
5. เลือกเมนู/มุมที่ต่างจาก 2 draft ล่าสุด (เนื้อซ้ำ = รอบนั้นไม่นับ)
6. เสียงตาม `brand-voice.md` และห้ามใช้คำในรายการคำห้ามใช้

## รูปแบบ `{{OUT}}` (เป๊ะ ๆ)

3–5 บล็อก ขึ้นต้น `## post 1` … `## post N` แต่ละบล็อก:

```
## post 1
platform: ig
sources: business/menu.md, business/promotions.md

## hook
<1 บรรทัด>

## body
<2–3 บรรทัด>

## cta
<1 บรรทัด>

## hashtags
#<tag1> #<tag2>

## checklist
| tone | PASS |
| banned-words | PASS |
| prices | PASS |
| cta | PASS |
| length | PASS |
```

- `platform:` ∈ `ig` (2200 ตัวอักษร/5 แท็ก) | `line` (900/3) | `sign` (120/0, ไม่มีแฮชแท็ก)
- `sources:` = ไฟล์ใต้ `business/` เท่านั้น คั่น comma
- ลำดับ section ตายตัว: `hook` → `body` → `cta` → `hashtags` → `checklist`
- checklist 5 แถวชื่อตายตัว `tone` / `banned-words` / `prices` / `cta` / `length` ทุกแถว `PASS`

## เสร็จเมื่อ

- `{{OUT}}` มีจริง และมี `## post N` ≥3 บล็อก
- ทุกบล็อก: `platform:` + `sources:` + 5 section ตามลำดับ + checklist 5 แถว PASS
- ทุกตัวเลขชี้แถวต้นทางได้ และชื่อแถวปรากฏในข้อความ
- ไม่แตะ `business/` · ไม่ commit · ไม่ publish
- ถ้าข้อมูลไม่พอ: บรรทัดแรกคือ `NEEDS-DATA: ...` และไม่มีบล็อกปลอม
