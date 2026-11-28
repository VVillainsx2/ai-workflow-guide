# published

<!-- 1 แถว = 1 โพสต์ที่ออกจริงแล้ว (ไม่ใช่ draft) · `post file` = ไฟล์ที่ใช้โพสต์จริง -->
<!-- platform: ig | line | sign · url = ลิงก์โพสต์ (sign = ใส่ `-` เพราะไม่มี URL) -->
<!-- checked-by = ชื่อคนที่อ่านก่อนโพสต์ (design §8 เรียกคอลัมน์นี้ว่า published_by — ห้ามปล่อยว่าง) -->

| date | platform | post file | url | checked-by |
| --- | --- | --- | --- | --- |
| YYYY-MM-DD | ig | notes/copy-M5-1.md | https://... | <ชื่อเจ้าของ> |

ใช้เมื่อ: `setup.ps1` สร้างหัวตารางใน `$B\content\published.md` · M5 ข้อ 7 เติมแถวแรก · M8 gate นับแถวต่อสัปดาห์
(ถ้า `setup.ps1` ยังสร้างหัวตาราง 4 คอลัมน์ `date | platform | file | published_by` ให้แก้ builtin `published` ให้ตรงไฟล์นี้)
