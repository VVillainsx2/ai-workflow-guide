# progress

stage: 0
step: 0
status: not-started        # not-started | in-progress | blocked | done
blocked_on:
last_check:
last_updated: 1970-01-01

## ไฟล์นี้ใช้อย่างไร

ไฟล์นี้คือ **ตำแหน่งปัจจุบันของผู้เรียนหนึ่งคน** — agent อ่านเพื่อรู้ว่าต้องให้ขั้นไหนต่อ ไม่ใช่เพื่อเดา
มันอยู่ที่รากของ repo ร้าน (`$B\progress.md`) ไม่ใช่ใน `$G` — คัดลอกจากแม่แบบนี้ครั้งเดียวแล้ว `next-step.ps1` เป็นคนเขียนตลอดหลักสูตร

- `stage` = เลข stage ที่ตรงกับ front matter `stage:` ใน `$G\stages\*.md` (มีทศนิยมได้: `2.5`, `2.6`)
- `step` = **จำนวนข้อที่ผ่านแล้ว** ใน §2 ของ stage นั้น (`0` = ยังไม่เริ่มข้อแรก; `3` = ผ่านข้อ 0,1,2 แล้ว)
- `status` = `not-started` | `in-progress` | `blocked` | `done`
- `blocked_on` = อาการที่ทำให้ติด (บรรทัดเดียว) — เขียนโดย `-Status blocked` เท่านั้น
- `last_check` = ข้อสุดท้ายที่ผ่าน (รูปแบบ `stage <n> step <k>`) — หลักฐานว่าก้าวล่าสุดคืออะไร
- `last_updated` = เวลาที่สคริปต์เขียนล่าสุด (`yyyy-MM-dd HH:mm:ss`, InvariantCulture)

## กติกา

- **`scripts\next-step.ps1` เป็นผู้เขียนไฟล์นี้คนเดียว** — มนุษย์อ่านได้ แต่ห้ามแก้ด้วยมือ (แก้มือ = สถานะโกหก แล้ว agent จะพาไปผิดขั้น)
- อยากถอยไปเริ่ม stage ใหม่: `next-step.ps1 -Status reset` · อยากกระโดด: `-Stage <n>` (ปฏิเสธถ้า stage ที่ต้องผ่านก่อนยังไม่จบ)
- อยากเริ่มใหม่ทั้งหลักสูตร: คัดลอกแม่แบบนี้ทับ (stage 0 / step 0 / not-started)
- ห้ามใส่ความลับหรือข้อมูลร้านลงไฟล์นี้ — มันถูก commit ไปกับ repo ร้าน
