# M1 · Cheatsheet — วางข้างคีย์บอร์ดตอน session 1

> ใช้กับ `stages\01-read-first-answer.md` เท่านั้น. คำสั่งทุกบรรทัดคัดจากไฟล์นั้น — ถ้าไม่ตรงกับไฟล์ stage ให้เชื่อไฟล์ stage
> กติกาเดียว: **พิมพ์เองทุกบรรทัด** (mentor ห้ามพิมพ์แทน) และจบทุก session ด้วย `push`

## 1. 3 ตัวแปร — ประกาศก่อนทำอะไรทั้งสิ้น (ข้อ 0)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

`$S` ที่ไม่ประกาศ = ไฟล์ไปเกิดที่ `C:\guide-version.txt` แล้ว gate M1 ตกถาวรทั้งที่งานถูก. เปิด terminal ใหม่ = ประกาศใหม่

## 2. 6 คำสั่งที่คุณจะพิมพ์จริง

| # | เมื่อไร | คำสั่ง |
| --- | --- | --- |
| 1 | ข้อ 3 — ด่านแรกหลังได้ repo | `pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile minimal` |
| 2 | ข้อ 6 — สร้างโครงสมอง 10 โฟลเดอร์ + `personal\private\` | `& "$G\scripts\setup.ps1" -Profile brain -Root $B` |
| 3 | ข้อ 8 / gate — seed 3 ไฟล์ผ่านด่านนับข้อ | `& "$G\scripts\check-brain.ps1" -Repo $B -Rules personal` |
| 4 | ข้อ 13 / gate ข้อ 3 — คำตอบอ้างบรรทัดจริง | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 6` |
| 5 | ข้อ 15 — commit แรก (ระบุ path ห้าม `-A`) | `git -C $B add personal/identity-seed.md personal/how-i-decide-seed.md personal/week-shape.md` |
| 6 | gate ข้อ 4 / ปิด session | `& "$G\scripts\check-remote.ps1" -Repo $B` |

## 3. ก่อนพูดว่า "เสร็จ" — เช็ค 3 อย่างนี้

- [ ] **อ่าน diff แล้ว** — `git -C $B diff` และ `git -C $B status -sb`: ทุกไฟล์ที่เปลี่ยนคือไฟล์ที่คุณตั้งใจเปลี่ยน ไม่มี `notes/` หลุดเข้า commit
- [ ] **เห็นบรรทัด gate เป็น `PASS`** ไม่ใช่แค่ exit 0 — ต้องอ่านออกเสียงได้: `PASS check-brain` (seed 3 ไฟล์) / `PASS check-citations` / `PASS check-remote upstream=origin/main`
- [ ] **push แล้ว** — `git -C $B push -u origin main` (ครั้งแรก) หรือ `git -C $B push`; `check-remote` ต้องขึ้น `PASS upstream=origin/main`

## 4. 3 ความพังที่เจอบ่อยที่สุด (ข้อ 5 ของ stage — คำสั่งปลดพร้อมรัน)

**1) `Test-Path "$S\guide-version.txt"` = False หรือเห็นไฟล์ที่ `C:\guide-version.txt`**
คุณข้ามข้อ 0 (ไม่ได้ประกาศ `$S` ในเชลล์นี้)

```powershell
Remove-Item C:\guide-version.txt -ErrorAction SilentlyContinue
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
New-Item -ItemType Directory -Force $S | Out-Null
(git -C $G rev-parse --short HEAD).Trim() | Set-Content "$S\guide-version.txt"
```

**2) `error: src refspec main does not match any` ตอน push**
ยังไม่มี commit หรือยังไม่ได้เปลี่ยนชื่อ branch

```powershell
git -C $B add personal/identity-seed.md personal/how-i-decide-seed.md personal/week-shape.md
git -C $B commit -m "seed(personal): identity, decisions, week shape"
git -C $B branch -M main
git -C $B push -u origin main
```

**3) `FAIL cite ... : file does not exist` หรือ `line ... outside` จาก `check-citations`**
agent อ้างบรรทัดที่ไม่มีจริง — รันซ้ำแล้วสั่ง agent ใหม่:

```powershell
& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 6
```

แล้วสั่ง agent: "เปิด `personal/how-i-decide-seed.md` จริงก่อนตอบ และคัดลอกประโยคจากบรรทัดที่อ้างมาวางในตารางด้วย"

## 5. ติดเกิน 45 นาที

`& "$G\scripts\doctor.ps1" -Repo $B -Guide $G` → ถ้ายังไม่ผ่าน ส่ง mentor ≤3 บรรทัด: บรรทัด `FAIL` ทั้งบรรทัด / สิ่งที่ลองแล้ว / ต้องการอะไร
