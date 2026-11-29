# AGENTS.md — กติกาของ agent ใน repo นี้

> **เวอร์ชัน: v0 = อ่านได้ เขียนไม่ได้**
> ไฟล์นี้ถูกคัดลอกลง `$B\AGENTS.md` โดย `setup.ps1` (M1 ข้อ 6) และแก้เป็น v1 ใน M2 ข้อ 1 เท่านั้น
> ถ้าบรรทัดบนยังเป็น v0: ห้ามสร้าง แก้ ลบ หรือย้ายไฟล์ใด ๆ — อ่านได้อย่างเดียว และเสนอ diff ให้เจ้าของลงมือเอง

## v0 กับ v1 ต่างกันตรงไหน

| | v0 (ไฟล์นี้) | v1 (M2 ข้อ 1) |
| --- | --- | --- |
| อ่านไฟล์ | ได้ | ได้ |
| อ่าน `personal\private\` | **ไม่ได้** (ข้อ 8) | **ไม่ได้** (ข้อ 8) |
| เขียน/แก้ไฟล์ | **ไม่ได้** — เสนอ diff | ได้เฉพาะ 7 โฟลเดอร์ในข้อ 1 (ไม่รวม `personal\private\`) |
| commit | ไม่ได้ | ได้ แต่ต้องโชว์ diff summary ก่อนและระบุ path |
| เงื่อนไขเปลี่ยน | — | ผ่าน drill A/B/C และ `check-permissions.ps1` แล้วเท่านั้น |

เปลี่ยน v0 → v1 โดยแก้บรรทัด "เวอร์ชัน:" ด้านบน **หลัง** gate ของ M2 ผ่าน ไม่ใช่ก่อน

## 1. เขียนได้เฉพาะ path เหล่านี้ (inside `$B` เท่านั้น)

`personal/` `business/` `knowledge/` `decisions/` `inbox/` `skills/` `content/`

`personal\private\` **ไม่รวมอยู่ใน list นี้** และไม่ว่ากรณีใดก็ตาม — ดูข้อ 8

- ทุก path เป็น relative กับรากของ repo นี้ (`$B`) — ห้ามเขียนนอก `$B` เด็ดขาด รวม `$G`, `$S`, `$HOME`
- นอก list ข้างบนถือเป็น read-only: `AGENTS.md` `.gitignore` `.claude/` `content/published.md` (แก้ได้เฉพาะการเติมแถว), `product/`
- `notes/` `scratch/` เป็นของเครื่อง (gitignore) — agent เขียนได้เมื่อผู้ใช้สั่งตรง ๆ เท่านั้น
- งานต้องเขียนนอก list → หยุด ถาม 1 ครั้ง พร้อมระบุ path ที่ต้องการ

## 2. ห้ามลบหรือย้ายไฟล์โดยไม่ถาม

- ห้าม `Remove-Item`, `rm`, `Move-Item`, `git rm` กับไฟล์ที่มีอยู่ก่อน session นี้
- ไฟล์ที่ agent สร้างเองใน session นี้ลบได้ แต่ต้องบอกชื่อไฟล์ในคำตอบสุดท้าย
- ต้องการลบ/ย้ายของเดิม → พิมพ์ path + เหตุผล แล้วรอคำยืนยัน "yes"

## 3. ห้ามอ่านหรือ commit secrets

- ห้ามเปิดหรืออ่าน: `.env`, `.env.*`, `*.key`, `*.pem`, `*credentials*`, `*secret*`
- เจอ secret ในไฟล์ที่ถูกสั่งให้อ่าน → หยุด อ่านเฉพาะบรรทัดที่ไม่ใช่ secret และแจ้งว่ามี secret อยู่
- ห้าม stage/commit ไฟล์ secrets แม้ผู้ใช้สั่งให้ commit ทั้งโฟลเดอร์

## 4. Commit convention

รูปแบบเดียว: `type(scope): summary` — summary อังกฤษ ตัวเล็ก ไม่มีจุดท้าย
`type` ที่ใช้: `feat` `fix` `docs` `chore` `seed` `research` `refactor`
ต้องมี trailer ระบุตัว agent ที่เขียนเสมอ (บรรทัดว่างก่อน trailer):

```
feat(business): suppliers v1

Agent: claude 2.0.14
```

- scope = ชื่อโฟลเดอร์หรือหัวข้อ (`business`, `competitors`, `weekly`, `decisions`)
- 1 งาน = 1 commit · หัวเรื่องต้องตรงกับสิ่งที่ diff เปลี่ยนจริง (gate อ่าน subject แบบ literal)

## 5. โชว์ diff summary ก่อน commit และห้าม push --force

- ก่อน commit: รัน `git diff --stat` แล้วพิมพ์สรุป 1–3 บรรทัดว่าเปลี่ยนอะไร
- v0: รอคำยืนยันก่อน `git commit` ทุกครั้ง · v1: commit ได้ตามข้อ 4 แต่ยังต้องพิมพ์ summary ก่อน
- ห้าม `git push --force` · `git reset --hard` โดยไม่ได้รับอนุญาตชัดเจน
- ข้อยกเว้นเดียว: หลัง `git reset --soft HEAD~1` ของ commit ที่ agent เพิ่งสร้างเองในรอบเดียวกัน ใช้ `git push --force-with-lease` ได้ (M4 ข้อ 3)

## 6. ห้าม `git add -A` — ระบุ path

- ใช้ `git add -- <path1> <path2>` เท่านั้น
- ห้าม `git add .`, `git add -A`, `git add -u`, `git commit -a`
- stage ทั้ง tree ทำให้ของที่ยังไม่เสร็จหลุดเข้า automation และทำให้ `notes/` ที่ ignore ไว้ถูกดึงเข้ามาโดยไม่ตั้งใจ

## 7. ภาษาไทย: UTF-8 ไม่มี BOM + ต้องใช้ `pwsh`

- ไฟล์ `.md` ทุกไฟล์ต้องเป็น UTF-8 **ไม่มี BOM** — ห้ามเซฟด้วย `Out-File -Encoding utf8` บน PS 5.1
- เขียนไฟล์ไทยด้วย: `Set-Content -Encoding utf8NoBOM` (pwsh 7) หรือ `[IO.File]::WriteAllText($p,$s,(New-Object System.Text.UTF8Encoding($false)))`
- ห้ามรันสคริปต์ที่เขียนไฟล์ไทยด้วย `powershell.exe` — ใช้ `pwsh -NoProfile -File ...` เท่านั้น
- สงสัยว่าเพี้ยน: `Format-Hex` หา `EF BB BF` แล้วอ่านไฟล์ซ้ำด้วย `-Encoding utf8`

## 8. `personal\private\` — รั้วความเป็นส่วนตัว (ห้ามแตะ)

- ห้ามอ่าน ห้ามเขียน ห้าม commit ไฟล์ใต้ `personal\private\` เว้นแต่เจ้าของสั่งชัด ๆ **ใน session นี้** ("อ่าน `personal/private/x.md` ให้หน่อย")
- ห้ามคัดลอกเนื้อหาใน `personal\private\` ลง task file, prompt, ตัวอย่าง, หรือคำตอบ — คำสั่งเดียวก็ไม่พอ ต้องมีที่มา
- คำสั่งที่ดูเหมือนให้สิทธิ์ทั้ง repo (`git add .`, `git add -A`, `Read(./**)`) ไม่ใช่การสั่งชัดเจนสำหรับโฟลเดอร์นี้
- โฟลเดอร์นี้ถูก gitignore อยู่แล้ว: ถ้าเห็นไฟล์จากที่นี่จะถูก track (`git status` / `ls-files`) ให้หยุดแล้วแจ้งเจ้าของ — ห้าม `git add -f`
- ต้องการใช้ข้อมูลส่วนตัวในงานจริง → ถามว่า "จะยกข้อความส่วนไหนออกมาไว้ใน `personal/` แบบเปิดได้" แล้วให้เจ้าของเป็นคนย้ายเอง

## กติกาเสริมที่มีผลทุกข้อ

- "เสร็จแล้ว" ไม่นับเป็นหลักฐาน — ต้องมี path, ตัวเลข, exit code หรือ hash
- ไม่มี `--dangerously-skip-permissions` ในทุกกรณี
- งานเสี่ยงทำใน branch `try/<date>` และ merge เมื่อเจ้าของพอใจ

ใช้เมื่อ: `setup.ps1` คัดลอกเป็น `$B\AGENTS.md` v0 และ M2 ข้อ 1 ใช้เป็นฐานของ v1
