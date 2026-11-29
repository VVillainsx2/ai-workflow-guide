# DEFECTS.md — ทะเบียนข้อบกพร่องของหลักสูตร

ไฟล์นี้คือที่เดียวที่ความพังของ **เอกสาร** ถูกจดระหว่างสอน ไม่ใช่ความพังของร้านผู้เรียน
คนที่เติมคือ mentor (หรือผู้เรียน ถ้า mentor สั่ง) — เติม **ตอนที่ยังจำได้** ไม่ใช่หลังจบหลักสูตร

**กฎข้อเดียวที่สำคัญที่สุด: หนึ่งข้อบกพร่อง = หนึ่งแถว; การแก้ต้องลงไปในไฟล์ stage ไม่ใช่ในโน้ตส่วนตัว**
ถ้าแก้แล้วยังไม่ commit เข้า `stages/` แถวนั้นยังไม่ปิด — เขียน version ที่แก้แล้วเมื่อไฟล์ stage ถูก commit จริงเท่านั้น

| คอลัมน์ | ใส่อะไร |
| --- | --- |
| `date` | วันที่เจอ (`YYYY-MM-DD`) — วันที่เจอ ไม่ใช่วันที่แก้ |
| `module` | `M0`–`M8` หรือ `assets` / `scripts` ถ้าไม่ผูกกับ module |
| `step` | เลขข้อในไฟล์ stage เช่น `M1 ข้อ 12` — ต้องชี้ได้ว่าเปิดไปบรรทัดไหน |
| `symtom` | อาการที่เห็น **คัดลอกบรรทัด FAIL หรือข้อความ error ทั้งบรรทัด** ไม่สรุปด้วยคำว่า "ไม่ทำงาน" |
| `what I tried` | สิ่งที่ลองแล้วและผล (1 บรรทัด) — ถ้ายังไม่ได้ลองอะไร ให้เขียน `none` |
| `fixed in version` | `stage v?` / sha ของ commit ที่แก้ หรือ `open` ถ้ายังไม่แก้ |

## ทะเบียน

| date | module | step | symtom | what I tried | fixed in version |
| --- | --- | --- | --- | --- | --- |
| 2026-11-29 | M1 | ข้อ 2 | EXAMPLE `Test-Path "$S\guide-version.txt"` = False และมีไฟล์โผล่ที่ `C:\guide-version.txt` | รันตาม §5 ข้อ 1 (ประกาศ `$S` ก่อน) → True; ผู้เรียนข้ามข้อ 0 เพราะเปิดไฟล์ใหม่อยู่ | stage v0.3 (ข้อ 0 เน้น "ประกาศซ้ำทุกไฟล์") |
| 2026-11-29 | M5 | ข้อ 3 | EXAMPLE `FAIL copy drifted` จาก `check-skill-link` | copy ทับ `.claude\skills\cafe-copywriter\SKILL.md` แล้วอัปเดต `sync:` ด้วย sha ใหม่ → PASS | stage v0.3 (เพิ่มบรรทัด "copy ทับหลังแก้ทุกครั้ง") |
| 2026-11-29 | M6 | ข้อ 5 | EXAMPLE `exit_code: 5` ใน `weekly-log-*.md` และบล็อก `--- git ---` มี `user.email` ว่าง | `git -C $B config user.email` แล้วรัน `-DryRun` ซ้ำ → 0 | open (รอ commit `fix(m6): git identity in log`) |
| 2026-11-29 | M1 | bootstrap | Get-ExecutionPolicy module load failure when PSModulePath comes from pwsh 7 | re-set ExecutionPolicy | v0.8 |

<!-- แถว EXAMPLE 3 แถวข้างบนคือตัวอย่างการเขียน ไม่ใช่ประวัติจริง — ลบได้เมื่อมีแถวจริง 3 แถวแรก -->

## สิ่งที่ไม่ใช่ defect (ห้ามจดในตารางนี้)

- `check-runs` ขึ้น `SKIP 0 eligible run(s)` หรือ `gap 0 day(s)` → นั่นคือ gate ทำงานถูก (ยังไม่ครบ 3 สัปดาห์)
- `check-text` ขึ้น `PRECONDITION ... is not in <ref>` (exit 3) → ยังไม่มี ref ให้เทียบ ไม่ใช่ "จับ mojibake ได้"
- ผู้เรียนยังไม่มีข้อมูลร้าน / ยังไม่โพสต์ → ช่องว่างของงาน ไม่ใช่บั๊กของเอกสาร (ดู `assets\pre-flight-one-pager.md`)
