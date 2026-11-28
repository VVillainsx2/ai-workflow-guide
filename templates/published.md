# published

<!-- 1 แถว = 1 โพสต์ที่ออกจริงแล้ว (ไม่ใช่ draft) — `file` = ไฟล์ที่ใช้เป็นต้นทางของโพสต์นั้น -->
<!-- platform: ig | line | sign — `published_by` = ใครตรวจ/กดโพสต์ (ไม่ใช่ชื่อ agent) -->
<!-- ทำไมต้องมีตารางนี้: M8 gate 6 นับแถวเพื่อพิสูจน์ว่า loop ออกของจริง ≥2 โพสต์/สัปดาห์ ไม่ใช่แค่มี draft -->

| date | platform | file | published_by |
| --- | --- | --- | --- |
| YYYY-MM-DD | ig | notes/copy-M5-1.md | <ชื่อคนที่กดโพสต์> |

> คอลัมน์ต้องตรงกับที่ `setup.ps1` เขียน (`date | platform | file | published_by`) — ถ้าแก้ที่นี่ต้องแก้ `scripts\setup.ps1` ด้วย ไม่งั้น `check-table -Cols 4` ใน M8 gate 6 จะตก
