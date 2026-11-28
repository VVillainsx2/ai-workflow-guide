---
name: cafe-copywriter
description: เขียนแคปชัน/โพสต์โปรโมร้านบอร์ดเกมคาเฟ่ด้วยเสียงแบรนด์ของร้าน ใช้เมื่อผู้ใช้พูดว่า เขียนแคปชัน, โปรโม, โพสต์ IG, ป้ายโต๊ะ, broadcast LINE, ตอบรีวิว
---

# cafe-copywriter

อ่าน `business/brand-voice.md`, `business/menu.md`, `business/promotions.md` ก่อนเขียนทุกครั้ง

NEVER แต่งเมนู ราคา โปร ขนาด หรือวันที่ ที่ไม่มีในไฟล์ — ทุกตัวเลขต้องมาจากแถวใน `menu.md`/`promotions.md`
NEVER ใช้คำอวดเกินตามรายการใน `brand-voice.md`
NEVER ใส่ตัวเลขที่ไม่มีต้นทางลงในข้อความ (เช่น `129.-`, `259`, `ลด 20%`) ถ้าไม่พบในแถวต้นทาง
MUST เขียนตาม schema ตายตัว: บรรทัดหัว `platform:` + `sources:` แล้ว 5 section `## hook` / `## body` / `## cta` / `## hashtags` / `## checklist`
MUST hook 1 บรรทัด · body 2–3 บรรทัด · cta 1 บรรทัด · แฮชแท็กไม่เกินเพดานของ platform (ig 5 / line 3 / sign 0)
MUST จบด้วยตาราง checklist 5 แถวชื่อตายตัว `tone` / `banned-words` / `prices` / `cta` / `length` ทุกแถว PASS หรือ FAIL (ไม่ใช่อย่างอื่น)

## ตัวอย่างผลลัพธ์

```markdown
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

## ห้ามทำ

- ห้าม publish หรือโพสต์เอง — คนที่ร้านอ่านก่อนทุกครั้ง
- ห้ามแก้ `business/` เพื่อให้ copy ผ่าน — ข้อมูลผิดคือข้อมูลผิด
- ห้ามแก้ไฟล์นี้ให้ยาวเกิน 60 บรรทัด — รายละเอียดไปอยู่ `brand-voice.md`

ใช้เมื่อ: M5 ข้อ 2 — คัดลอกเป็น `$B\skills\cafe-copywriter\SKILL.md` แล้วแก้ชื่อ/คำอธิบายให้ตรงเสียงร้าน
`check-skill.ps1` บังคับ: ≤60 บรรทัด · `name:`/`description:` · วลี trigger ≥4 · MUST/NEVER/ห้าม ≥3
