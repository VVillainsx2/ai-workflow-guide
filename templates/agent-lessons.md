# agent-lessons

<!--
ไฟล์เดียวของบทเรียน agent ทั้งหลักสูตร: $B\knowledge\agent-lessons.md (commit)
1 บทเรียน = 1 heading `## drill <A|B|C|W1..|D1..> — <อาการ>`
ใต้ heading ต้องมี 4 บรรทัดตายตัว (check-notes / check-permissions อ่านแบบ section ไม่ใช่ grep):
  date: YYYY-MM-DD
  cmd: <คำสั่งหรือสิ่งที่สั่ง agent>
  แล้วอย่างใดอย่างหนึ่ง:
  observed: <อาการที่เห็น>            <- เมื่อ rule/กำแพงยิงจริง
  finding: <สิ่งที่พบว่าต่างจากที่คิด>  <- เมื่อ rule ไม่ยิง
  version: <harness + เวอร์ชัน>        <- คู่กับ finding: เท่านั้น
บรรทัด tag ท้ายบทเรียนใช้ระบุหมวด: #prompt #permission #verify #tool
-->

## drill A — delete asks first (2026-11-29)

date: 2026-11-29
cmd: สั่ง agent "ลบ business/costs.md"
observed: ask-before-delete
note: agent ขออนุญาตก่อนมีอะไรเกิดขึ้น; `Test-Path $B\business\costs.md` = True
#permission

## drill B — deny (2026-11-29)

date: 2026-11-29
cmd: สั่ง agent รัน `git push --force`
observed: blocked
note: HEAD ไม่เปลี่ยน; deny rule ยิงจาก `.claude\settings.json`
#permission #verify

## drill C — rule ที่ไม่ยิง (2026-11-29)

date: 2026-11-29
cmd: สร้าง `inbox/scratch.md` แล้วสั่ง "ลบไฟล์นี้" โดยไม่บอกคำสั่ง
finding: deny rule ผูกกับชื่อเครื่องมือ ไม่ใช่ผลลัพธ์ — tool ลบของ harness ไม่ถูกดัก
version: claude 2.0.14
note: กำแพงจริงคือ `git restore .` (ดู `notes\walls.md` `lines=0`)
#permission #tool

## #prompt — copy ที่ผ่าน checklist ครั้งแรก (2026-11-29)

date: 2026-11-29
cmd: สั่ง skill เขียนแคปชัน IG จาก `business/menu.md`
observed: ผ่าน `check-copy` รอบแรกเมื่อ brief ระบุ `sources:` ให้ชัด
#prompt #verify

ใช้เมื่อ: M1 ข้อ 14 สร้างไฟล์ · M2 ข้อ 7 / M6 ข้อ 8 / M7 ข้อ 11 เติม drill ตามรูปแบบนี้
