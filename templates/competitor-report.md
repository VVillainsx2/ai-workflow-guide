# competitor report

<!-- คัดลอกไฟล์นี้เป็น knowledge/competitors/YYYY-MM-DD-<slug>.md (1 ร้าน = 1 ไฟล์ = 1 commit) -->
<!-- ทุก field: มี `source:` (URL/หลักฐาน) + `accessed:` (วันที่จริง) หรือพิมพ์ `not_found` บรรทัดเดียว -->

## name

<ชื่อร้านตามที่ป้าย/แผนที่เขียน>
source: <URL>
accessed: YYYY-MM-DD

## address

<ที่อยู่ + ระยะจากร้านเรา (กม.)>
source: <URL>
accessed: YYYY-MM-DD

## hours

<เวลาเปิด-ปิด แยกวันถ้าไม่เท่ากัน>
source: <URL>
accessed: YYYY-MM-DD

## price_range

<ช่วงราคาเครื่องดื่ม + หน่วยบาท + เมนูที่ใช้เป็นฐาน>
source: <URL>
accessed: YYYY-MM-DD

## signature_item

<เมนูเด่น 1–3 อย่าง + ราคา>
source: <URL>
accessed: YYYY-MM-DD

## promo

<โปรที่ยังใช้ได้ + เงื่อนไข> — ไม่มีโปรตอนนี้ให้พิมพ์ `not_found`
source: <URL>
accessed: YYYY-MM-DD

## atmosphere

<บรรยากาศ + กลุ่มลูกค้าที่เห็น>
source: <URL>
accessed: YYYY-MM-DD

## social

<ช่องทาง + handle/ลิงก์>
source: <URL>
accessed: YYYY-MM-DD

## difference

<จุดที่เราต่างจากร้านนี้ 1–3 ข้อ —  factual ไม่ใช่คำโฆษณา>
source: <URL>
accessed: YYYY-MM-DD

## provenance

<สรุปว่าเก็บข้อมูลอย่างไร: หน้าร้าน/แผนที่/โซเชียล และวันที่ไป>
source: <URL ที่ใช้ยืนยันภาพรวม>
accessed: YYYY-MM-DD

## confidence

| field | confidence | reason |
| --- | --- | --- |
| name | high | เห็นป้ายหน้าร้านเอง |
| hours | medium | เห็นป้าย แต่ไม่มีแหล่งที่สอง |
| promo | low | เพื่อนเล่า ไม่มีหลักฐานบนหน้าเว็บ |

## what-we-can-use

1. <ข้อที่ยกไปใช้ได้จริง + อ้างอิง field ด้านบน>
2. <ข้อที่ 2>
3. <ข้อที่ 3>

ใช้เมื่อ: M4 ข้อ 2 (`check-report.ps1 -Rules fields` และ `-Rules confidence`) — field ต้องมี `source:`+`accessed:` หรือ `not_found` เท่านั้น
