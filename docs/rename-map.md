# docs/rename-map.md — v2 rename: ชื่อ repo ไม่ผูกกับชื่อร้านอีกต่อไป

v1 ฝังชื่อร้านลงในชื่อ repo ตรง ๆ (`C:\dev\<ชื่อร้าน>-brain`) ทำให้หลักสูตรผูกกับธุรกิจเดียว
v2 ตัดชื่อร้านออก: repo คือ **second brain** ของผู้เรียน ส่วนชั้นธุรกิจยังอยู่ใน `business\` ข้างในเหมือนเดิม
ตารางนี้จึงเขียนชื่อเดิมแบบ generic (`<ชื่อร้าน>-brain`) และเขียนชื่อใหม่แบบตรงตัว

## สิ่งที่เปลี่ยน

| # | สิ่งที่เปลี่ยน | ชื่อเดิม (v1) | ชื่อใหม่ (v2) |
| --- | --- | --- | --- |
| 1 | repo path ของผู้เรียน (`$B`) | `C:\dev\<ชื่อร้าน>-brain` | `C:\dev\second-brain` |
| 2 | state dir ของเครื่อง (`$S`) | `%LOCALAPPDATA%\<ชื่อร้าน>-brain` | `%LOCALAPPDATA%\second-brain` |
| 3 | ชื่อ repo บน GitHub | `gh repo create <ชื่อร้าน>-brain --private --clone` | `gh repo create second-brain --private --clone` |
| 4 | ค่า default ของ `-Repo` ในทุก `scripts\*.ps1` | `C:\dev\<ชื่อร้าน>-brain` | `C:\dev\second-brain` |
| 5 | `-Root` default ของ `scripts\setup.ps1` | `C:\dev\<ชื่อร้าน>-brain` | `C:\dev\second-brain` |
| 6 | ตัวอย่าง path บน macOS (design §11) | `~/dev/<ชื่อร้าน>-brain`, `~/Library/Application Support/<ชื่อร้าน>-brain/` | `~/dev/second-brain`, `~/Library/Application Support/second-brain/` |
| 7 | ตัวอย่าง worktree (M8) | `..\<ชื่อร้าน>-brain-b` | `..\second-brain-b` |
| 8 | โฟลเดอร์ scratch ตอนทดสอบ `weekly-content` (plan) | `%TEMP%\<ชื่อร้าน>-brain-scratch` | `%TEMP%\second-brain-scratch` |
| 9 | ข้อความ `-Fix` ใน `check-machine.ps1` (เขียน `guide-version.txt`) | `%LOCALAPPDATA%\<ชื่อร้าน>-brain\guide-version.txt` | `%LOCALAPPDATA%\second-brain\guide-version.txt` |
| 10 | คำในเนื้อหา (prose) | "repo ของร้าน" / "สมองร้าน" | "second brain" / `second-brain` |

## สิ่งที่ไม่เปลี่ยน (และเหตุผล)

| ของ | เหตุผล |
| --- | --- |
| `business\` (โฟลเดอร์ใน repo) | ชั้นธุรกิจยังอยู่ *ข้างใน* second brain — เปลี่ยนชื่อ repo ไม่ได้แปลว่าตัดธุรกิจออก |
| `skills\cafe-copywriter` | เป็นชื่อ skill = เสียงของร้าน ไม่ใช่ชื่อ repo |
| task `cafe-weekly`, `cafe-watchdog`, `cafe-preflight` | เป็นแค่ label ของ scheduled task บนเครื่อง (ดูหมายเหตุใน `docs\design.md` §3.10 และ `stages\06-unattended.md`) |
| `com.cafe.weekly.plist` (ตัวอย่าง macOS) | เป็น label ของ launchd ไม่ใช่ path |

## Breaking change

**v2 เป็น breaking rename:** เครื่องที่ติดตั้ง v1 ไว้ต้อง **re-clone หรือย้ายโฟลเดอร์เอง** และ **`$S` ต้อง reset**
(สร้างโฟลเดอร์ใหม่ + เขียน `guide-version.txt` ใหม่) — ไม่มี auto-migration และห้ามให้สคริปต์เดา path เก่าให้
เพราะ path ของร้านเป็นของเครื่องนั้น ไม่ใช่ของสินค้า
