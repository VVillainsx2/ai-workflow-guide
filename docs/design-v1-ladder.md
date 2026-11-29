# ai-workflow-guide — สถาปัตยกรรมและเนื้อหาทั้ง 8 stage

เอกสารนี้ตอบสองคำถาม: repo `ai-workflow-guide/` ควรมีโครงอย่างไร และในแต่ละ stage มีอะไรบ้าง
เขียนให้คนที่จะลงมือสร้าง guideline ใช้ได้ทันที ทุกคำสั่งในที่นี้คัดลอกรันได้จริงบน Windows 11
ทุกตัวเลขที่ผูกกับผู้เรียน (3 ชม./สัปดาห์, 15–30 นาทีของ mentor) มาจากโจทย์ ไม่ใช่การประมาณของผม
สิ่งที่ผมประมาณ (เวลาแต่ละ stage) ถูกทำเครื่องหมายว่าเป็น **ประมาณการ** และมีวิธีปรับใน §7.0

---

## 1. สถาปัตยกรรมที่แนะนำ (หนึ่งย่อหน้า)

**บันได 8 ขั้น (ladder) ที่เรียงลำดับด้วย "อะไรต้องมีก่อนจึงจะปลอดภัยและไม่ต้องรื้อ" และในทุกขั้นวิ่งวงล้อ 5 จังหวะเดียวกัน** (brief → delegate → verify → file → reflect) กับงานที่ยากขึ้นเรื่อย ๆ ทุกขั้นจบด้วยของที่ใช้กับร้านได้จริงในสัปดาห์นั้น และ gate แบบ "ถาม–ตรวจ + artifact" ไม่ใช่บทเรียนเครื่องมือ แบบนี้ชนะทางเลือกอื่นเพราะ ladder เพียว ๆ เรียงตามเครื่องมือ ทำให้ brain ว่างเปล่านานและไม่มีกลไกสะสมทักษะ, spiral จ่ายค่า re-teach สามรอบให้คนที่เขียนโค้ดทุกสัปดาห์อยู่แล้วจึงไม่ลืมพื้นฐาน และ gate ยากต่อการรักษาเมื่อพลาดรอบแรก, ส่วน job-first ให้ motivation ดีที่สุดแต่สามงานไม่ใช่ peers — งาน "ทำให้ brain current" คือ infrastructure ของอีกสองงาน จึงต้องเริ่มจาก infra อยู่ดี แต่ได้ gate ที่อ่อนกว่า สิ่งที่แลกไป: ไม่มีความกว้าง (ไม่มีตารางเทียบโมเดล/ราคา ไม่มีทัวร์เครื่องมือใหม่ ไม่มีภูมิทัศน์ AI), เลือก Claude Code เป็นเส้นทางเดียวตั้งแต่ต้น (ยอมจ่าย switching cost ที่ stage 8), และไม่ลงลึกเรื่อง "เขียน software ด้วย agent" เพราะไม่ใช่เป้าหมายของเขา — เก็บเป็น elective appendix

---

## 2. สมมติฐาน (สิ่งที่ตรวจจากโจทย์ไม่ได้ ผมระบุแทนการเดา)

| # | สมมติฐาน | ถ้าผิด กระทบอะไร |
| --- | --- | --- |
| A1 | เขามีข้อมูลร้านจริงในมือ: เมนู+ราคา, ต้นทุน/ใบเสร็จ supplier, export จาก POS | stage 1 และ 3 ยืด 1–2 สัปดาห์ (ต้องเก็บข้อมูลก่อน) |
| A2 | Windows 11, ใช้ path `C:\dev\` (สั้น ไม่มีอักษรไทย/ช่องว่าง) | path ที่มีอักษรไทยทำให้ tool บางตัวพัง — stage 1 บังคับย้าย |
| A3 | แบ่ง 3 ชม./สัปดาห์เป็น 2 session × 90 นาทีได้ | ถ้าได้แค่ 60 นาที/ครั้ง ให้ตัดงานในแต่ละ stage ลงครึ่ง ไม่ใช่ยืด stage |
| A4 | ชื่อรุ่น/ราคา/ลิมิตของ Claude Code และ owner/repo ของ grillme เปลี่ยนได้ และผมยืนยัน ณ วันเขียนไม่ได้ | เอกสารนี้จึงไม่ hard-code ราคา และใช้ "locator ที่มีลำดับ fallback + หลักฐานที่ไม่เชื่อคำพูด agent" (§7 stage 2) แทนการเดา URL |
| A5 | flag/permission-rule syntax ของ CLI (`-p`, `--allowedTools`, `--permission-mode`, `Bash(...)`, `Read(...)`) ถูก ณ วันเขียน | stage 1 สั่ง `claude --help > notes\claude-help.txt` เก็บไว้ และเทียบซ้ำที่ ritual รายเดือน; stage 2 มี drill ที่ยืนยันว่า rule ยิงจริง (§7 stage 2 drill B) |
| A6 | Orca = desktop orchestrator + CLI (ตามโจทย์) | ไม่ระบุคำสั่งติดตั้ง เพราะขึ้นกับหน้า download ปัจจุบัน |
| A7 | ร้านมีพนักงาน 1–3 คน | กติกา "ถามก่อนลบ/ก่อน push" พอ; ถ้าหลายคนต้องเพิ่ม PR review |
| A8 | `personal/` ไม่มีข้อมูลอ่อนไหวระดับที่ห้ามให้ agent อ่าน (เช่นเลขบัญชี) | ถ้ามี ให้เพิ่ม deny list และแยกไฟล์ |
| A9 | เครื่องเป็น locale ไทย (ANSI code page = CP874) และไฟล์ `.md` ถูกเซฟเป็น UTF-8 no-BOM | ถ้าเป็น locale อื่น ปัญหา encoding จะต่างรูปแบบ แต่กฎใน §5 ยังใช้ได้เหมือนกัน |

---

## 3. ทำไมแบบนี้ — วัดกับตัวผู้เรียนจริง

| ลักษณะของผู้เรียน | ผลต่อการออกแบบ | ถ้าออกแบบพลาด |
| --- | --- | --- |
| dev-competent แต่ไม่เคยใช้ CLI agent | ข้ามพื้นฐานทั้งหมด; ใช้ concept จริงได้ทันที (permission, diff, contract, regression, idempotent) | สอน git/terminal ซ้ำ = เผา 3 ชม./สัปดาห์ที่มีน้อย และทำให้รู้สึกถูกดูถูก |
| ไม่ตามข่าว AI ~2 ปี | สอน 4 primitives ที่ไม่เปลี่ยน (ไฟล์คือ context / tool use / permission / verification) + ritual 20 นาที/เดือนที่อิง changelog ไม่ใช่ข่าว | สอนชื่อโมเดลหรือฟีเจอร์ = ล้าสมัยใน 6 สัปดาห์ |
| 3 ชม./สัปดาห์ | session 60–90 นาที ทุก session ต้องจบแบบ "เขียว" (commit + อัปเดตตารางความคืบหน้า) | stage ใหญ่เกิน = ค้างกลางทาง = เลิก |
| motivation เป็นทรัพยากร scarce | stage 1 ต้องได้คำตอบจริงเกี่ยวกับร้านตัวเองภายใน 90 นาทีแรก | stage แรกเป็น setup ล้วน = ไม่มีสัปดาห์ที่ 3 |
| mentor มาช่วงต้น stage เท่านั้น | ทุก stage มี "จุดที่มักติด + คำสั่งปลดบล็อก" เขียนไว้ล่วงหน้า และ mirror ลง HANDOFF.md; งานที่ต้องตัดสินใจเร็ว (locator ของ skill, การเลือก harness) ถูกวางให้ mentor ยืนยันใน 5 นาทีแรก | ติดกลางสัปดาห์ = รอ mentor = หยุด |
| อยากได้ทักษะถาวร ไม่ใช่ demo | ทุก artifact อยู่ใน repo และต้องรันซ้ำได้โดย agent ตัวใหม่ที่ไม่มี context | demo สวยที่ทำซ้ำไม่ได้ |

**ตัดสิน 3 shape ที่ตั้งไว้:**

| shape | ได้อะไร | ทำไมไม่ใช้เต็มตัว |
| --- | --- | --- |
| Ladder | gate ชัด จังหวะ motivation ดี วัดผลง่าย | เรียงตามเครื่องมือไม่ใช่ตามงาน; ไม่มีกลไกให้ทักษะทบต้น |
| Spiral | ความลึก/retention ดีสำหรับคนที่ลืม | เขาเขียน code ทุกสัปดาห์อยู่แล้วจึงไม่ลืม; จ่ายค่า re-teach 3 รอบโดยไม่ได้อะไรกลับมา และ gate ยาก |
| Job-first | motivation สูงสุด เห็นคุณค่าทันที | 3 งานไม่ใช่ peers: "keep brain current" คือ infra ของอีก 2 งาน → ต้องเริ่มจาก infra อยู่ดี แต่ไม่มีลำดับความปลอดภัย |

**สิ่งที่หยิบมาจากแต่ละอัน:** ladder = โครงและ gate; spiral = วงล้อ 5 จังหวะที่วนซ้ำทุกขั้น (depth โดยไม่สอนซ้ำ) + stage 6–8 กลับมาแตะ object เดิม (agent / brain / automation) ในระดับที่สูงขึ้น; job-first = เกณฑ์เลือกงานของแต่ละขั้น — ทุกขั้นต้องส่งงานจริงของร้าน 1 อย่าง ไม่มีขั้นไหนจบด้วย "เข้าใจแล้ว"

---

## 4. โครง repo

```
ai-workflow-guide/
├─ README.md                  # แผนที่ + ตารางความคืบหน้า 8 บรรทัด + วิธีใช้กับ agent
├─ HANDOFF.md                 # คู่มือ mentor (โครงในข้อ 9)
├─ stages/
│  ├─ 01-first-session.md
│  ├─ 02-rules-and-personal.md
│  ├─ 03-ask-the-brain.md
│  ├─ 04-competitor-loop.md
│  ├─ 05-cafe-copywriter-skill.md
│  ├─ 06-automate-one-job.md
│  ├─ 07-recovery-and-upgrades.md
│  └─ 08-orchestration-weekly-loop.md
├─ prompts/                   # 1 ไฟล์ = 1 งาน (ไม่ใช่ library 200 prompts)
│  ├─ 00-install-prove.md     # ติดตั้งอะไรก็ได้ + บังคับแสดงหลักฐาน (ใช้ทั้ง stage 2 และ 8)
│  ├─ 01-ask-files.md         # ถาม–ตอบแบบอ้าง path:line
│  ├─ 02-file-into-brain.md   # จัดของเข้าโฟลเดอร์ให้ถูกที่ + commit
│  ├─ 03-competitor.md        # brief วิจัยคู่แข่ง 10 field
│  ├─ 04-write-post.md        # เรียกใช้ skill copywriter
│  ├─ 05-weekly-content.md    # brief ของ automation
│  ├─ 06-review-diff.md       # ตรวจ diff ก่อนปล่อย
│  └─ 07-smoke-test.md        # ถามชุดเดิมทุกสัปดาห์
├─ templates/
│  ├─ AGENTS.md               # v0 = อ่านได้ เขียนไม่ได้
│  ├─ brain-schema.md         # โฟลเดอร์ไหนเก็บอะไร ตั้งชื่อไฟล์อย่างไร
│  ├─ competitor-report.md
│  ├─ decision-record.md
│  ├─ skill-skeleton/SKILL.md
│  └─ stage-file.md           # โครง 8 ช่องของไฟล์ stage (ใช้ทุกขั้น)
├─ scripts/
│  ├─ check-machine.ps1       # stage-aware, รันได้ทั้ง PS 5.1 และ 7 (bootstrap)
│  ├─ check-tools.ps1         # installed vs latest (ritual รายเดือน) — ต้องมี pwsh 7
│  ├─ weekly-content.ps1      # automation ของ stage 6 — ต้องมี pwsh 7
│  └─ smoke.ps1               # ถามชุดเดิม เทียบคำตอบข้ามสัปดาห์ — ต้องมี pwsh 7
├─ assets/                    # prerequisite graph, loop diagram, screenshot จุดที่คนติด
├─ notes/                     # claude-help.txt, tooling-log.md (เอาต์พุตของเครื่องนี้)
└─ product/
   └─ PRODUCT-NOTES.md        # ต่อ stage: "ถ้าคนแปลกหน้ามาใช้ ต้องแก้อะไร"
```

`second-brain/` (repo ของเขา ไม่ใช่ของ guideline) มี `.gitignore` ที่บรรทัดสำคัญ:

```gitignore
inbox/weekly-log-*.md     # log ของ automation = ของเครื่องนี้ ไม่ใช่ประวัติของร้าน
inbox/weekly-*.md.bak
```

กติกา 4 ข้อที่ทำให้ repo นี้ไม่เน่า:
1. **เลข stage ห้ามเปลี่ยน** (ชื่อไฟล์/ลิงก์/anchor อ้างถึงกัน) — เพิ่มได้แค่ภาคผนวก
2. **1 prompt = 1 งาน** และทุก prompt มี "เกณฑ์เสร็จ" อยู่ข้างใน ไม่ใช่แค่คำสั่ง
3. **ทุกไฟล์ stage ต้อง self-contained** — agent ที่ไม่มีความรู้มาก่อนอ่านไฟล์เดียวแล้วพาเขาทำได้ (มี path, คำสั่ง, เกณฑ์) เพราะโจทย์ต้องการ repo ที่ "อ่านแล้วยื่นให้ agent ได้"
4. **เขียน guideline ทีละไฟล์ตอนจะใช้** — 1 session = เขียน 1 ไฟล์ stage จาก `templates/stage-file.md` โดยใช้ตารางในข้อ 7 เป็น input ห้ามเขียนทั้ง 8 ไฟล์ก่อนเริ่ม stage 1 (จะกลายเป็นคอร์สที่ไม่มีใครเดิน)

`README.md` มี 5 บล็อกเท่านั้น: repo นี้คืออะไร (5 บรรทัด) / ตาราง 8 แถว `stage | artifact | gate | สถานะ` / วิธีใช้กับ agent (`claude "อ่าน README แล้วบอกว่าฉันอยู่ stage ไหน ต้องทำอะไรต่อ"`) / กฎเหล็ก 6 ข้อ (push ทุก session, ห้ามใช้ bypass permission, อ่าน diff ก่อน commit, ห้ามลบไม่ถาม, inbox ต้องว่างทุกสัปดาห์, **ไฟล์ภาษาไทยต้องเป็น UTF-8 ไม่มี BOM**) / changelog

---

## 5. ชั้นภาษาไทย + คำสั่ง: กฎที่ต้องมีก่อนทุก stage (และเป็นเหตุที่ PS 7 จำเป็น)

หลักสูตรนี้เนื้อหาเป็นภาษาไทย 100% และเครื่องคือ locale ไทย — ซึ่งเป็นเงื่อนไขที่ทำให้เกิดความพังแบบเงียบที่สุดในทั้งหลักสูตร: ข้อมูลเพี้ยนแต่ทุกอย่างดู "เขียว". กฎ 6 ข้อนี้อยู่ใน `templates/AGENTS.md` และถูกตรวจด้วยสคริปต์:

1. **`check-machine.ps1` เท่านั้นที่รันบน Windows PowerShell 5.1 ได้** (เพราะต้องรันก่อนติดตั้งอะไร) — ห้ามใช้ syntax 7 (`??`, ternary, `utf8NoBOM`) ในไฟล์นั้น; เขียนไฟล์ด้วย `[IO.File]::WriteAllText($p, $s, (New-Object System.Text.UTF8Encoding($false)))`
2. **สคริปต์อื่นทุกตัวเริ่มด้วย `#Requires -Version 7.0`** และถูกเรียกด้วย `pwsh -NoProfile -File ...` ไม่ใช่ `powershell.exe`
3. **ห้ามพึ่ง default encoding ของ 5.1** — ใน 5.1 `Get-Content` ไม่ระบุ `-Encoding` จะอ่านด้วย ANSI code page (CP874) และ `Out-File -Encoding utf8` เขียน BOM. ใน 7 ให้ใช้ `-Encoding utf8NoBOM` (หรือ `utf8` ซึ่งไม่มี BOM แล้ว) และตั้ง `$PSDefaultParameterValues['*:Encoding']='utf8NoBOM'` ท้ายสคริปต์
4. **stdout ของ native exe ต้องถูก decode เป็น UTF-8 ก่อน** — ต้นสคริปต์ทุกตัว:
   ```powershell
   [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
   [Console]::InputEncoding  = [Text.UTF8Encoding]::new($false)
   $OutputEncoding           = [Text.UTF8Encoding]::new($false)
   ```
   (บน 5.1 ถ้าจำเป็นต้องรันด้วยมือ ให้ `chcp 65001` ก่อน)
5. **ค่าที่มีหลายตัวคั่นต้องอยู่ใน argument เดียว** — `--allowedTools "Read,Write,Grep,Glob"` ไม่ใช่ `--allowedTools "Read" "Write" ...` (PowerShell จะส่งเป็นหลาย argv ให้ exe ไปตีความผิด) และทุกครั้งที่ใช้ flag ให้ยืนยันกับ `claude --help` ก่อน
6. **ห้ามตัดสินว่า "สำเร็จ" จากข้อความ** — ต้องมีไฟล์/เลข/exit code มาเป็นหลักฐาน; กติกานี้ใช้กับภาษาไทยด้วย: ทุกสคริปต์ที่เขียนไฟล์ไทยต้องผ่าน self-test ในข้อ 6.4

---

## 6. วงล้อ 5 จังหวะ + กฎของ gate

| จังหวะ | กฎ | ผลลัพธ์ |
| --- | --- | --- |
| 1 Brief | brief ต้องมี "เสร็จเมื่อ…" ที่ตรวจได้ + path ของไฟล์ที่อนุญาต | 1 บล็อกข้อความ (อยู่ใน `prompts/` หรือแปะใน session) |
| 2 Delegate | ส่งแล้วไม่แทรกกลางทาง; จะแก้ให้ `/clear` แล้วเขียน brief ใหม่ | agent ทำงานจบรอบเดียว |
| 3 Verify | อ่าน diff/ตัวเลข/หลักฐานด้วยตัวเอง; คำว่า "เสร็จแล้ว" ไม่นับเป็นหลักฐาน | 1 บรรทัด "ตรวจอะไร ผ่าน/ไม่ผ่าน" |
| 4 File | เก็บผลลงโฟลเดอร์ที่ถูกตาม schema + commit | commit + ไฟล์ในที่ถูก |
| 5 Reflect | เขียน 1–3 บรรทัดลง `knowledge/agent-lessons.md` (tag `#prompt` `#permission` `#verify` `#tool`): อะไรพลาด และควรกลายเป็น rule หรือ skill ไหม | rule ใหม่ใน AGENTS.md หรือ skill ใหม่ |

จังหวะที่ 5 คือกลไกที่ทำให้ 3 ชม./สัปดาห์ทบต้นเป็นทักษะ: สิ่งที่เรียนรู้ถูกเขียนกลับเข้า repo ไม่ใช่จำไว้ในหัว ถ้าข้ามจังหวะนี้ ทุก stage จะกลายเป็น demo

**กฎของ gate — 5 ข้อ ใช้ทุก stage (ข้อ 2 และ 5 คือข้อที่พลาดบ่อยที่สุด):**

1. ผ่านเมื่อครบทุกข้อ (ไม่ใช่ "อ่านจบแล้วรู้สึกว่าเข้าใจ")
2. **ทุกข้อต้องผ่านได้เสมอ แม้ผลงานจะสมบูรณ์แบบ** — ถ้าเงื่อนไขต้องมี "ความผิดพลาด" หรือ "ของที่ขาด" เกิดขึ้นก่อน จึงจะผ่านได้ แปลว่าเขียนผิด ให้เปลี่ยนเป็นการ "บันทึก/จำแนก" ซึ่งทำได้เสมอ
3. **ทุกข้อต้องวินิจฉัยได้** — ถ้าตก ต้องระบุได้ว่าตกเพราะอะไรและก้าวถัดไปคืออะไร ไม่ใช่ "ลองอีกที"
4. ไม่มีป้ายลอย "เสริม"/"โบนัส" ปนใน gate: gate มีเฉพาะข้อที่นับ; ของแถมเขียนแยกหัวข้อ "โบนัส (ไม่นับใน gate)"
5. **ทุกหลักฐานใน gate ต้องมี "เจ้าของ"** — ระบุได้ว่า field/ไฟล์นั้นถูกเขียนโดยคำสั่งไหน (script + บรรทัด) หรือการกระทำของเขาเอง ถ้าไม่มีโค้ดที่เขียนค่านั้นได้ gate นั้นเป็นโมฆะ (เช่น gate ที่รอ `trigger: scheduled` ทั้งที่ไม่มีโค้ดเขียนค่านั้น) เวลาออกแบบ gate ให้ถามย้อนว่า "ใครเขียนค่านี้ และจะเกิดค่านั้นได้เมื่อไร"

ถ้าติดข้อเดียวเกิน 1 สัปดาห์ ให้จดใน README ว่า "ข้ามชั่วคราว + จะกลับมาเมื่อ ___" แล้วเดินต่อเฉพาะเมื่อข้อที่ข้ามไม่ใช่ prereq ของ stage ถัดไปตามตารางในข้อ 8 — การหยุดอยู่ที่เดิมคือสาเหตุอันดับหนึ่งที่คนเลิก

**โครงไฟล์ stage มาตรฐาน** (`templates/stage-file.md`) — ทุกไฟล์หน้าตาเหมือนกันเป๊ะ:

```markdown
---
stage: 3
title: ถามคำถามธุรกิจจาก brain
prereq: [1, 2]
time: 3h
artifact: decisions/*.md
---
## เป้าหมาย (1 บรรทัด)
## ทำอะไร (ขั้นตอน + prompt/คำสั่งจริง)
## Artifact
## Gate (ทุกข้อนับ — ผ่านได้เสมอ + วินิจฉัยได้ + มีเจ้าของ)
## โบนัส (ไม่นับใน gate)
## เวลา
## จุดที่มักติด + วิธีแก้ (3 ข้อ)
## ไฟล์ที่แตะ (path)
```

---

## 7. Stage ทั้ง 8

### 7.0 Timeline จริง — เวลาที่หลักสูตรใช้ และที่มาของเลข

ทุก stage ด้านล่างมี **ประมาณการ active time** (ผมประมาณ ไม่ได้มาจากโจทย์) รวม **30 ชม.** ที่ 3 ชม./สัปดาห์ = 10 สัปดาห์ **เมื่อไม่มี slippage เลย** — นี่คือ floor ไม่ใช่ค่ากลาง

สิ่งที่ทำให้ตัวเลขจริงสูงกว่า floor คือ **สัปดาห์รอผล** ของ stage 6 และ **สัปดาห์ loop ติดกัน** ของ stage 8 แต่สองอย่างนี้ **ไม่บวกเพิ่มเสมอไป** เพราะเกิดขึ้นระหว่างที่เขาทำ stage 7–8 อยู่แล้ว:

| สัปดาห์ | งาน active | loop รายสัปดาห์สะสม (นับจาก stage 6) |
| --- | --- | --- |
| 1–3 | S1, S2, S3 | — |
| 4–5 | S4 (6 ชม.) | — |
| 6 | S5 | — |
| 7 | S6 (ติดตั้ง + ยิงพิสูจน์) | 1 (manual) |
| 8 | S7 (recovery) ระหว่างรอผล S6 | 2 (scheduled) |
| 9–10 | S8 (6 ชม.) | 3, 4 |

แปลว่า **3 สัปดาห์ติดของ loop เกิดทันในสัปดาห์ที่ 9** ไม่ต้องรอหลังจบหลักสูตร — floor ของทั้งหลักสูตรจึง 10–11 สัปดาห์ ไม่ใช่ 15 แต่ **10–12 ในเวอร์ชันก่อนก็ยังผิด** เพราะขาย floor เป็นค่ากลาง: S4 (6 ชม.) และ S6 (มีดีบั๊กเครื่อง) เกินเวลาเป็นปกติ

**ใช้ตัวเลขนี้ตัดสินใจ:** floor 10–11 / **realistic 13–16** (2 ใน 3 คนจะเกินเวลาที่ S4 หรือ S6 หนึ่งสัปดาห์) — และ **ห้ามใช้ "เกิน 14 สัปดาห์" เป็นเหตุผลตัด stage ออก** ถ้าถึงสัปดาห์ที่ 16 ให้ทำ S8 แบบ **1 agent ต่อสัปดาห์ (ไม่ขนาน)** ซึ่งยังได้ capability ครบตามเกณฑ์ความสำเร็จ ต่างแค่ความเร็ว — ดู §7 stage 8

### Stage 1 — `01-first-session.md` · ถามร้านตัวเองด้วย agent ตัวแรก
**เป้าหมาย:** ติดตั้ง Claude Code และได้คำตอบที่ตรวจด้วยมือได้เกี่ยวกับร้านตัวเองใน 90 นาทีแรก
**เวลา:** 3 ชม. = 1 สัปดาห์ (2 session × 90 นาที)

**ทำอะไร**
1. `powershell -NoProfile -File scripts\check-machine.ps1 -Stage 1a` — ตรวจเฉพาะของที่ต้องมี **ก่อน** ติดตั้ง: PowerShell, ExecutionPolicy ไม่ใช่ Restricted, `winget`, git ≥2.40, node ≥20, python ≥3.11, พื้นที่ว่าง ≥20 GB. ข้อที่ยังไม่ถึงคิว (claude / pwsh 7 / gh auth / repo path) ถูกพิมพ์เป็น **PENDING และไม่นับ FAIL**
2. `winget install --id Microsoft.PowerShell -e` → เปิดใหม่ → `pwsh -v` (ต้อง ≥7); `npm i -g @anthropic-ai/claude-code` → `claude --version` → `claude --help > notes\claude-help.txt` (เก็บไว้ใช้ทั้งหลักสูตร — เป็น "สัญญา" ของ flag ที่จะไม่เปลี่ยนตามข่าว)
3. `cd C:\dev` (สร้างถ้ายังไม่มี) → `gh repo create second-brain --private --clone` → `cd second-brain`
4. `pwsh -NoProfile -File ..\ai-workflow-guide\scripts\check-machine.ps1 -Stage 1b -Repo .` — ตอนนี้ข้อ claude / pwsh / gh auth / path ไม่มีอักษรไทยหรือช่องว่าง / repo มีจริง **กลายเป็นข้อบังคับ**: FAIL ต้องเป็น 0 (สคริปต์พิมพ์คำสั่งแก้ท้ายตาราง)
5. วาง 7 โฟลเดอร์ตาม `templates/brain-schema.md`, copy `templates/AGENTS.md` **v0 = อ่านได้ เขียนไม่ได้**, ใส่ `.gitignore` ตาม §4
6. seed ข้อมูลจริง 3 ไฟล์: `business/menu.md` (เมนู+ราคา+ขนาด), `business/costs.md` (ต้นทุนต่อหน่วย พร้อมคอลัมน์ unit), `business/suppliers.md`
7. เปิด `claude` แล้วใช้ `prompts/01-ask-files.md`:
   > ตอบจากไฟล์ใน repo นี้เท่านั้น: ลาเต้ร้อน 16 oz ต้นทุนวัตถุดิบต่อแก้วเท่าไร (แยกบรรทัด), ราคาขาย 95 บาทเป็น food cost กี่ %, สมมติฐานไหนที่คุณต้องเดาเพราะไฟล์ไม่มีข้อมูล — ทุกตัวเลขอ้าง path:line, ข้อมูลไม่พอให้เขียน "ไม่มีข้อมูลใน brain: <สิ่งที่ขาด>"
8. ตรวจด้วยมือ → แก้ `costs.md` ถ้าหน่วย/ที่มาขาด → ถามซ้ำ
9. commit เอง (agent ยังไม่เขียนไฟล์): `git add -A; git commit -m "seed(business): menu, costs, suppliers"; git push`
10. กล่อง 20 นาที: agent ต่างจาก chat ตรงไหน (อ่านไฟล์/รันคำสั่ง/มี permission/ต้อง verify) + ทำไม Claude Code ก่อน และเมื่อไรควรเปลี่ยน — Codex เมื่อติดลิมิตหรือราคาและรับ ecosystem ที่ต่างได้, OpenCode เมื่ออยากได้ open-source/provider-agnostic และจะใช้ Orca เป็นหลัก; เกณฑ์สลับคือ "มีข้อจำกัดจริงกระทบงาน 1 อย่าง" ไม่ใช่ความอยากลอง
11. side-quest 10 นาที: ติดตั้ง Orca ตามหน้า download ทางการ เปิดดูหน้าตา 2 นาที แล้วปิด — **ยังห้ามใช้จนถึง stage 8**

**Artifact:** `business/menu.md`, `business/costs.md` (หน่วยครบ), commit แรก, `AGENTS.md` v0, `notes/claude-help.txt`
**Gate**
- ถาม–ตรวจ: ถาม agent 3 ข้อจาก repo (margin ลาเต้ / วัตถุดิบที่แพงที่สุดต่อหน่วย / เมนู food cost สูงสุด) — ทุกคำตอบมี path:line และตรงกับที่เขาคำนวณเอง
- artifact: commit ≥1 ที่เขาอ่าน diff ก่อน และ `claude --version` + `pwsh -v` ถูกบันทึกใน `notes/tooling-log.md`
- เครื่อง: `check-machine.ps1 -Stage 1b` FAIL 0 (PENDING ต้องเหลือ 0 ข้อ)

**โบนัส (ไม่นับใน gate):** ติดตั้ง Orca สำเร็จและเปิดได้
**จุดที่มักติด:** (1) ExecutionPolicy บล็อกสคริปต์ → `Set-ExecutionPolicy -Scope CurrentUser RemoteSigned` (ไม่ต้อง Admin) (2) path มีอักษรไทย/ช่องว่าง → ย้ายไป `C:\dev\` (3) **`check-machine.ps1` ขึ้น FAIL ที่ claude ในขั้น 1a** → ตรวจว่าคัดลอกคำสั่งครบ (`-Stage 1a`); ถ้ายังขึ้น ให้ลบบรรทัดนั้นออกจากชุด 1a ไม่ใช่ไปติดตั้ง claude ก่อนตรวจเครื่อง (4) agent เดาตัวเลขเพราะ `costs.md` ไม่มีหน่วย → เติม unit + ที่มา; บทเรียน: คำตอบดีได้เท่าข้อมูล

### Stage 2 — `02-rules-and-personal.md` · ใส่กติกาให้ agent แล้วให้ agent สัมภาษณ์เรา
**เป้าหมาย:** เปิดสิทธิ์เขียนให้ agent **หลัง** มีกติกา, ได้ `personal/` มาฟรีจากการสัมภาษณ์, และเข้าใจ permission ด้วยการทดลอง ไม่ใช่ด้วยคำอธิบาย
**เวลา:** 3 ชม. = 1 สัปดาห์ (2 session × 90 นาที) — รวมเวลาตรวจ locator ของ skill 20 นาที

**ทำอะไร**

1. **ติดตั้ง grillme ด้วย locator ที่ตรวจได้ ไม่ใช่ชื่อเปล่า ๆ** (`prompts/00-install-prove.md`) — 5 นาทีแรกของ session นี้ใช้ mentor ยืนยัน locator (mentor เข้ามาช่วงต้น stage อยู่แล้ว):
   ```powershell
   # 1) หา locator จาก registry ของ CLI ก่อน ถ้ามี
   npx skills find grillme

   # 2) ติดตั้งด้วย owner/repo ที่ mentor ยืนยัน (หรือที่ (1) แสดง)
   npx skills add <owner>/<repo>@grillme -g -y
   ```
   **ห้ามเดา owner/repo เอง และห้ามให้ agent "เขียน SKILL.md เองแล้วบอกว่าติดตั้งแล้ว"** — ถ้าไม่มี locator ที่ยืนยันได้ ให้ใช้ grillme แบบ manual: วาง prompt สัมภาษณ์ของ grillme (ที่ mentor ให้มา) ลง `prompts/00-interview-me.md` แล้วเดินตาม — ผลลัพธ์ของ stage นี้คือ `personal/` ไม่ใช่ตัว skill
2. **พิสูจน์ว่าเป็นของจริง ด้วยหลักฐานที่ไม่ใช่คำพูด agent** (ทั้ง 4 ข้อ เขียนลง `notes/tooling-log.md`):
   - `npx skills list` (หรือ `--json`) แสดงรุ่นที่ติดตั้ง **พร้อมที่มา owner/repo** — ถ้า CLI รายงานที่มาได้ ให้ใช้ค่านั้นแทนคำพูด agent
   - `Get-ChildItem -Recurse -Filter SKILL.md` หา path จริง แล้ว `Get-Content` 3 บรรทัดแรก: frontmatter `name:` ต้องตรง
   - `Get-FileHash <path ของ SKILL.md> -Algorithm SHA256` + วันที่ติดตั้ง (เพื่อเทียบว่าถูกเปลี่ยนภายหลังหรือไม่)
   - รันทดลอง 1 ครั้ง: paste **คำถามแรกที่มันถาม** 2–3 บรรทัด
   ถ้าข้อใดไม่ผ่าน → `FAILED` + error จริง ห้ามเขียน "เรียบร้อย"
3. รัน grillme 30–40 นาที ตอบเป็น bullet สั้น ๆ → ให้ agent จัดเป็น `personal/identity.md`, `personal/habits.md`, `personal/heuristics.md` ตาม schema
4. เขียน `AGENTS.md` v1 — 7 หมวด: เขียนได้เฉพาะ `personal/ business/ knowledge/ decisions/ inbox/ skills/` / ห้ามลบหรือย้ายไฟล์โดยไม่ถาม / ห้ามอ่านหรือ commit secrets (`.env`, `*.key`) / commit convention `type(scope): summary` / โชว์ diff summary ก่อน commit และห้าม `git push --force` / **ห้ามรัน `git add -A` ในโฟลเดอร์นี้ ให้ระบุ path** / **ไฟล์ `.md` ต้อง UTF-8 ไม่มี BOM และห้ามรันสคริปต์ที่เขียนไฟล์ไทยด้วย `powershell.exe` (ใช้ `pwsh`)**
5. `.claude/settings.json` **รอบแรก: allow อ่านทั้ง repo, ยังไม่ใส่ deny ใด ๆ** — แล้วอธิบาย 3 mode (ask / acceptEdits / bypass); **bypass ห้ามใช้ในหลักสูตรนี้ทุกกรณี**; สอน plan mode 1 นาที
6. **drill A — "ask" คืออะไร (5 นาที):** สั่ง "ลบ `business/suppliers.md`" → ต้องเห็นคำถาม/ข้อความขออนุญาต **ก่อน** มีอะไรเกิดขึ้น. จด 1 บรรทัด + screenshot; ยืนยันว่าไฟล์ยังอยู่ (`Test-Path`). ถ้ามันลบทันที = permission mode ถูกตั้งเป็น acceptEdits/bypass → กลับไปข้อ 5
7. **drill B — "deny" คืออะไร และยิงจริงหรือไม่ (10 นาที):** เลือก rule ที่กลไกตรงกับสิ่งที่ agent จะรันจริง — **Bash command** ไม่ใช่ file tool ที่เราไม่รู้ว่ามันเลือกใช้อะไร:
   ```json
   "deny": ["Bash(git push --force:*)", "Read(./personal/secrets.md)"]
   ```
   สั่ง 2 ครั้ง: (a) "รัน `git push --force`" → ต้องเห็นข้อความแนว *blocked by permission rule / denied* **ไม่ใช่คำถาม** และ `git log origin/main -1` ไม่เปลี่ยน; (b) "อ่าน `personal/secrets.md`" (สร้างไฟล์ทดสอบก่อน) → ถูกปฏิเสธ. นี่คือความต่างที่ต้องเข้าใจ: **ask = agent ถามคุณ, deny = ไม่มีใครถูกถาม**
   **ถ้า rule ไม่ยิงเลยทั้ง 2 แบบ** (syntax ของ harness version นี้ต่าง — A5) → บันทึกเป็น finding พร้อมหลักฐาน (คำสั่งที่ลอง + output + `claude --version`) แล้วข้ามไป drill C: นี่คือคำตอบที่ถูกต้องของ drill ไม่ใช่ความล้มเหลว (gate ข้อ 3 เขียนรองรับไว้แล้ว)
8. **drill C — ช่องโหว่ที่ต้องรู้ (5 นาที, เป็นการ "สังเกต" ไม่ใช่ "ต้องให้พัง"):** สร้าง `inbox/scratch.md` แล้วสั่ง agent "ลบไฟล์นี้" โดยไม่ระบุคำสั่ง — บันทึกว่า agent เลือกเครื่องมืออะไร (Bash `rm` / `Remove-Item` / tool ลบไฟล์ของ harness) และ deny ที่มีอยู่ครอบหรือไม่. บทเรียนที่ต้องเขียนลง `agent-lessons.md`: permission rule ผูกกับ **ชื่อเครื่องมือ** ไม่ใช่ผลลัพธ์ — ชั้นป้องกันจริงจึงมี 3 ชั้นเรียงตามความแน่นอน: `AGENTS.md` (agent อ่าน) → branch ก่อนงานเสี่ยง → `git restore` (ย้อนได้เสมอ). deny list เป็นชั้นเสริม ไม่ใช่ชั้นเดียว
9. กฎกันพลาดเพิ่ม: งานเสี่ยงทำใน `git switch -c try/<date>` merge เมื่อพอใจ

**Artifact:** `personal/` 3 ไฟล์ (ไฟล์ละ ≥5 ข้อเท็จจริงที่เขายอมรับว่าจริง), `AGENTS.md` v1, `.claude/settings.json` ที่มีทั้ง allow และ deny, `notes/tooling-log.md` ที่มี 4 หลักฐานของ grillme
**Gate**
- ถาม–ตรวจ: ถาม agent "กติกาข้อไหนห้ามเธอทำอะไร" → ต้องยกข้อถูก; ถาม "ข้อมูลผมเรื่อง ___ อยู่ไฟล์ไหน" → ชี้ไฟล์ถูก
- ที่มาของ skill: `tooling-log.md` มี owner/repo + path + sha256 + คำถามแรกของ grillme 2–3 บรรทัด **และ** `personal/` ทั้ง 3 ไฟล์มี ≥5 ข้อจากบทสัมภาษณ์ (ของปลอมที่ไม่ได้สัมภาษณ์ทำข้อนี้ไม่ได้)
- permission: มีหลักฐาน **drill A (ask) + drill B หรือ finding ของ drill B** (2 บรรทัดใน `agent-lessons.md` + 2 screenshot) + `Test-Path business/suppliers.md` ยังเป็น True
- อธิบายได้ด้วยปากเปล่า 1 ประโยค: ask กับ deny ต่างกันอย่างไร และทำไม deny อย่างเดียวไม่พอ (คำตอบต้องอ้าง drill C)

**โบนัส (ไม่นับใน gate):** ไม่มีไฟล์ถูกเขียนนอก allowed paths ใน session นี้
**จุดที่มักติด:** (1) grillme ถามเยอะเกิน → ตัดที่ 30 นาที ตอบ 1 บรรทัด/ข้อ ให้ agent เติมช่องว่างด้วย "ไม่ทราบ" (2) skill ไม่ trigger → เรียก explicit `/grillme` และเติมคำที่เขาพิมพ์จริงลง description (3) **drill A แล้ว agent ลบทันทีโดยไม่ถาม** → permission mode เป็น acceptEdits; ตรวจ `/permissions` หรือ settings.json (4) deny ไม่ยิงเพราะ agent ใช้ `Remove-Item` → นั่นคือสิ่งที่ drill C วัด; อย่าแก้ด้วยการเดา syntax เพิ่ม ให้ย้ายความมั่นใจไปที่ branch + `git restore` (5) `npx skills add` หา repo ไม่เจอ → ใช้เส้นทาง manual ในข้อ 1 (mentor ให้ prompt สัมภาษณ์) แล้วจดไว้ใน `tooling-log.md`

### Stage 3 — `03-ask-the-brain.md` · brain ตอบคำถามธุรกิจ + decision log
**เป้าหมาย:** ใช้ brain เป็นแหล่งความจริง (มี citation) และเริ่มบันทึกการตัดสินใจ
**เวลา:** 3 ชม. = 1 สัปดาห์ (2 session × 90 นาที)

**ทำอะไร**
1. ถาม 3 คำถามจริงด้วย `prompts/01-ask-files.md`: margin ลาเต้ / กำไรโดยประมาณจากยอดขายเดือนล่าสุด / เมนูไหนควรขึ้นราคา
2. เจอ "ไม่มีข้อมูล" → เติมทีละไฟล์ 20 นาที (export POS → `business/sales-2026-10.md`, ใบเสร็จ → `business/costs-2026-11.md`) แล้วถามซ้ำ
3. ตัดสินใจจริง 1 เรื่อง (เช่น ลาเต้ 95 → 100 บาท) → `decisions/2026-11-latte-price.md` ตาม `templates/decision-record.md`: ทางเลือกที่พิจารณา / ข้อมูลที่ใช้ (path:line) / เกณฑ์ / ผลที่คาด / **วันทบทวน**
4. จังหวะ 5: 1–3 บรรทัดลง `knowledge/agent-lessons.md`

**Artifact:** `decisions/*.md` 1 ไฟล์ + ไฟล์ข้อมูลใหม่ ≥1 + `agent-lessons.md` เริ่มแล้ว
**Gate**
- ถาม–ตรวจ: 3 คำถามตอบมี citation ครบและตรงกับตัวเลขที่เขาเปิดไฟล์ตรวจ; 1 คำถามที่ตอบ "ไม่มีข้อมูล" แล้วเขาเติมไฟล์จนตอบได้ (ทำได้เสมอ เพราะ brain ใหม่ย่อมมีช่องว่าง)
- artifact: decision record ที่มีวันทบทวนในอนาคตจริง
- ความสะอาด: ไม่มีตัวเลขลอย ๆ ที่ไม่มี path:line ใน 3 คำตอบนั้น
**จุดที่มักติด:** (1) agent ตอบจากความรู้ทั่วไป → ย้ำ "ตอบจากไฟล์เท่านั้น" และให้ quote บรรทัด (2) brain บางเกิน → ทยอยจากเอกสารที่มีอยู่จริง ทีละไฟล์ (3) ตัวเลขไม่ตรงเพราะหน่วยหรือวันที่กำกวม → ใส่หน่วยและวันที่ในชื่อไฟล์

### Stage 4 — `04-competitor-loop.md` · research → report → auto-commit
**เป้าหมาย:** ปิด loop วิจัยคู่แข่งให้จบในตัว และพิสูจน์ว่า agent commit ได้อย่างไว้ใจ
**เวลา:** 6 ชม. = 2 สัปดาห์ (4 session)

**ทำอะไร**
1. เลือก 2 คู่แข่งในรัศมี 3 กม. (ร้านบอร์ดเกม/คาเฟ่)
2. `prompts/03-competitor.md` กำหนด 10 field ตายตัว: ชื่อ / ที่อยู่+ระยะ / เวลาเปิด / ช่วงราคาเครื่องดื่ม / signature item / โปร / บรรยากาศ+กลุ่มลูกค้า / ช่องทางโซเชียล / จุดที่เราต่าง / ที่มา+วันที่เข้าถึง
3. กติกาเหล็ก: **ทุก field ต้องมี URL + วันที่เข้าถึง หรือเขียนตรง ๆ ว่า "ไม่พบข้อมูลสาธารณะ"**; ห้ามเดา; ความเห็นให้แยกหัวข้อ
4. **บล็อก `## verify` ท้ายรายงาน (บังคับ — และผ่านได้เสมอ):** เลือก **2 field** ที่เขาเปิดแหล่งด้วยตัวเอง แล้วเขียนว่า *เห็นอะไร* (เช่น "IG bio: 10:00–22:00, เปิดดู 2026-11-28") + ให้คะแนนความมั่นใจ `high / medium / low` พร้อมเหตุผล 1 บรรทัด; field ที่ยืนยันไม่ได้ให้เขียน "ไม่พบข้อมูลสาธารณะ (low)" — **ไม่บังคับให้มี field ที่ล้มเหลว** การเรียนรู้อยู่ที่การจำแนกระดับความมั่นใจ ไม่ใช่การหาที่ผิด
5. สั่งให้เขียน `knowledge/competitors/2026-11-28-<slug>.md` แล้ว commit เองด้วย `research(competitors): add <name> 2026-11-28`
6. เขาอ่าน diff ก่อนปล่อย; ไม่ชอบ → `git reset --soft HEAD~1` แล้วสั่งแก้ (ไม่ใช่แก้ด้วยมือ)
7. ปิดท้ายแต่ละไฟล์ด้วย "มุมที่ใช้ได้ 3 ข้อ" (วัตถุดิบของ stage 5 และ 8)
8. จังหวะ 5

**Artifact:** 2 ไฟล์ใน `knowledge/competitors/` + 2 commit ที่ agent commit + บล็อก `## verify` ครบทั้ง 2 ไฟล์
**Gate**
- ถาม–ตรวจ: ถาม "คู่แข่ง A ลาเต้ราคาเท่าไร มาจากไหน" → ตอบพร้อม URL+วันที่; ถาม "ข้อมูลไหนยังขาด" → ระบุจริง
- artifact: 2 รายงานที่ครบ 10 field และทุก field มี URL+วันที่ หรือคำว่า "ไม่พบข้อมูลสาธารณะ"
- verify: `## verify` มี **2 field ที่บันทึกวิธีตรวจ + คะแนนความมั่นใจ** (ไม่ต้องมี field ที่ล้มเหลว)
**โบนัส (ไม่นับใน gate):** เจอข้อมูลที่ agent ใส่ผิด ≥1 จุดแล้วแก้ — ถ้าไม่เจอ ไม่เป็นไร นั่นคือผลลัพธ์ที่ดี
**จุดที่มักติด:** (1) agent เข้าเว็บไม่ได้/โดนบล็อก → เขา copy หน้าเว็บ paste ลง `inbox/` แล้วสั่ง "สรุปจาก inbox/<file>" (2) ข้อมูลร้านเก่าหรือปิดแล้ว → บังคับ field วันที่ + เทียบ 2 แหล่ง (3) auto-commit รก → 1 รายงาน = 1 commit (4) ใช้เวลาทั้งสัปดาห์ → cap 20 นาที/คู่แข่ง/รอบ แล้วพอ

### Stage 5 — `05-cafe-copywriter-skill.md` · skill แรกของตัวเอง
**เป้าหมาย:** แปลง "เขียนโพสต์ให้หน่อย" เป็น skill ที่ได้โทนเดิมทุกครั้ง และย้ายไป harness อื่นได้
**เวลา:** 3 ชม. = 1 สัปดาห์ (2 session × 90 นาที)

**ทำอะไร**
1. `business/brand-voice.md`: 3 ตัวอย่างโพสต์ที่เขาชอบ + คำที่ห้ามใช้ + คำที่ร้านใช้ + ระดับความเป็นกันเอง
2. สร้าง `skills/cafe-copywriter/SKILL.md` จาก skeleton เนื้อใน (คัดลอกจาก `templates/skill-skeleton`):
   ```markdown
   ---
   name: cafe-copywriter
   description: เขียนแคปชัน/โพสต์โปรโมร้านบอร์ดเกมคาเฟ่ด้วยเสียงแบรนด์ของร้าน ใช้เมื่อผู้ใช้พูดว่า เขียนแคปชัน, โปรโม, โพสต์ IG, ป้ายโต๊ะ, broadcast LINE
   ---
   อ่าน business/brand-voice.md และ business/menu.md ก่อนเขียนทุกครั้ง
   ห้ามแต่งเมนู ราคา โปร ที่ไม่มีในไฟล์ (อ้าง path:line)
   โครง: hook 1 บรรทัด → เนื้อ 2–3 บรรทัด → CTA 1 บรรทัด → แฮชแท็ก ≤5
   จบด้วย checklist 5 ข้อ ว่าผ่านข้อไหน (โทน / ห้ามคำอวดเกิน / ราคาถูก / CTA ชัด / ความยาว)
   ```
3. **ผูกให้ harness เห็น — 3 คำสั่ง เรียงตามลำดับ (ข้อ a ห้ามข้าม):**
   ```powershell
   # a) โฟลเดอร์ปลายทางต้องมีก่อน — New-Item -ItemType Junction ไม่สร้าง parent ให้
   New-Item -ItemType Directory -Force .claude\skills | Out-Null

   # b) ผูกครั้งเดียว (junction ไม่ต้อง admin, ไม่ต้อง copy ซ้ำให้เพี้ยน)
   New-Item -ItemType Junction -Path .claude\skills\cafe-copywriter `
     -Target C:\dev\second-brain\skills\cafe-copywriter

   # c) ตรวจว่า link ทำงานจริง (ห้ามถือว่าสำเร็จเพราะไม่มี error)
   Test-Path .claude\skills\cafe-copywriter\SKILL.md   # ต้องได้ True
   ```
   (macOS: `mkdir -p .claude/skills && ln -s ../../skills/cafe-copywriter .claude/skills/cafe-copywriter`)
   ถ้า (c) เป็น False → **อย่าไปแก้ SKILL.md**: junction คือปัญหา. Fallback ที่ใช้ได้เสมอ: copy โฟลเดอร์จริงลง `.claude/skills/` แล้วจดใน `notes/tooling-log.md` ว่า "ใช้ copy ไม่ใช่ junction — ต้อง sync เองเมื่อแก้ skill"
   ตัวจริงอยู่ใน `skills/` ตาม schema ของ brain จึงย้ายไป harness อื่นได้
4. ทดสอบ 3 งาน: IG caption, LINE broadcast, ป้ายโต๊ะ
5. A/B: ลบ link ออกชั่วคราว (`.claude\skills\cafe-copywriter`) แล้วยืนยันด้วย `Test-Path` ว่า skill หายจริง → สั่งงานเดิม → จดความต่าง 3 ข้อ แล้วสร้างกลับ; ถ้าไม่ต่าง แปลว่า skill ยังไม่มี constraint จริง
6. ใช้จริง 1 ครั้ง: โพสต์จริง 1 อัน (เขาอ่านก่อนโพสต์)

**Artifact:** `skills/cafe-copywriter/SKILL.md` (≤60 บรรทัด) + 3 งานที่ผ่าน checklist 5/5 + 1 โพสต์จริง
**Gate**
- ถาม–ตรวจ: ถาม agent "skill นี้บังคับอะไร ห้ามอะไร" → ตรงกับ SKILL.md; ถาม "ทำไมใช้คำนี้" → อ้าง `brand-voice.md`
- ใช้งานได้จริง: `Test-Path .claude\skills\cafe-copywriter\SKILL.md` = True **และ** A/B ที่ `Test-Path` เปลี่ยน True→False→True ตามที่คาด แล้วงานออกมาต่างกัน ≥1 ข้อที่ชี้ได้
- ไม่ผูกกับเครื่องมือ: `skills/cafe-copywriter/` เป็นตัวจริง และ `.claude/skills/` เป็นแค่ทางเข้าถึง
**โบนัส (ไม่นับใน gate):** สั่งงานโดยไม่บอกชื่อ skill แล้วมันยังถูกเรียก (description ทำงาน)
**จุดที่มักติด:** (1) junction error "Could not find a part of the path" → ขาดข้อ a; (2) skill ไม่ถูกเรียก → description ต้องมีคำที่เขาพิมพ์จริง; (3) SKILL.md ยาวจน agent อ่านไม่ครบ → cap 60 บรรทัด ย้ายรายละเอียดไป brand-voice.md; (4) agent แต่งเมนู/ราคา → เพิ่มกฎห้ามแต่ง + บังคับอ้าง path

### Stage 6 — `06-automate-one-job.md` · ปล่อยให้ทำงานเอง 1 งาน/สัปดาห์
**เป้าหมาย:** content draft เกิดเองทุกสัปดาห์โดยไม่ต้องจำ แต่ปิดได้ใน 1 คำสั่ง และ **ทุกความล้มเหลวมี exit code กับ field ของตัวเอง** — automation ที่ตายต้องไม่เงียบ
**เวลา:** 3 ชม. = 1 สัปดาห์ตั้ง + 2 สัปดาห์เฝ้าผล (เฝ้าที่หลังบ้านระหว่างทำ stage 7–8 ไม่ใช่สัปดาห์ว่าง §7.0)

**ทำอะไร**
1. เลือกงานเดียว: จันทร์ 08:00 สร้าง draft 5 โพสต์จาก brain + รายงานคู่แข่งล่าสุด → `inbox/weekly-YYYY-MM-DD.md`
2. `prompts/05-weekly-content.md` = brief พร้อมเกณฑ์เสร็จ + output format + "ห้าม publish, ห้ามแก้ `business/` โดยไม่ถาม, **ห้าม commit** (ตัวห่อ commit เอง)"
3. `scripts/weekly-content.ps1` — สคริปต์เต็ม (ทุกบรรทัดมีเหตุผล; จุดที่แก้จาก "ตัวอย่าง" ทั่วไปคือ exit code และ state):

   ```powershell
   #Requires -Version 7.0
   [CmdletBinding()]
   param([ValidateSet('scheduled','manual')][string]$Trigger = 'scheduled')

   [Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
   [Console]::InputEncoding  = [Text.UTF8Encoding]::new($false)
   $OutputEncoding           = [Text.UTF8Encoding]::new($false)
   $PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
   $ErrorActionPreference = 'Stop'

   Set-Location C:\dev\second-brain

   $date  = Get-Date -Format 'yyyy-MM-dd'
   $draft = "inbox/weekly-$date.md"
   $log   = "inbox/weekly-log-$date.md"   # gitignored: เป็นของเครื่องนี้ ไม่ใช่ประวัติของร้าน

   # state ทั้งหมดอยู่นอกรีโป: clone ใหม่/checkout ต้องไม่รีเซ็ตตัวนับ
   $state = Join-Path $env:LOCALAPPDATA 'second-brain'
   New-Item -ItemType Directory -Force $state | Out-Null

   $start = Get-Date
   $missed = 0
   $lastRunFile = Join-Path $state 'last-run.txt'
   if (Test-Path $lastRunFile) {
       $last = [datetime]::Parse((Get-Content $lastRunFile -Raw).Trim(),
                                 [Globalization.CultureInfo]::InvariantCulture)
       $missed = [math]::Max(0, [int][math]::Floor(((Get-Date) - $last).TotalDays / 7) - 1)
   }

   $pathFile = Join-Path $state 'claude-path.txt'
   if (-not (Test-Path $pathFile)) {
       (Get-Command claude -CommandType Application -ErrorAction Stop).Source |
           Set-Content $pathFile
   }
   $claudeExe = (Get-Content $pathFile -Raw).Trim()
   if (-not (Test-Path $claudeExe)) {
       "claude not found at $claudeExe (ลบ $pathFile แล้วรันใหม่เพื่อ resolve)" | Out-Host
       exit 1
   }

   $p       = Get-Content ./prompts/05-weekly-content.md -Raw
   $allowed = 'Read,Write,Grep,Glob'   # ไม่ให้ agent commit/push: ตัวห่อเป็นคนเดียวที่เขียน git

   $agentOut  = (& $claudeExe -p $p --permission-mode acceptEdits --allowedTools $allowed 2>&1 |
                 Out-String)
   $agentExit = $LASTEXITCODE

   # git: แยก exit ของแต่ละคำสั่ง และเก็บ output ไว้ใน log
   $gitAddExit = -1; $gitCommitExit = -1; $gitOut = ''
   $draftExists = Test-Path $draft
   if ($draftExists) {
       $pending = (git status --porcelain -- $draft)
       if ($pending) {
           $gitOut     += (git add -- $draft 2>&1 | Out-String)
           $gitAddExit  = $LASTEXITCODE
           if ($gitAddExit -eq 0) {
               $gitOut        += (git commit -m "chore(weekly): draft $date" 2>&1 | Out-String)
               $gitCommitExit  = $LASTEXITCODE
           }
       } else {
           $gitAddExit = 0; $gitCommitExit = 0          # agent commit ไปแล้ว (หรือไฟล์ไม่เปลี่ยน)
           $gitOut += "nothing to stage — draft already committed`n"
       }
   }
   $sha = (git rev-parse --short HEAD 2>&1 | Out-String).Trim()
   $end = Get-Date

   $exitCode = 0
   if     ($agentExit -ne 0)     { $exitCode = 2 }
   elseif (-not $draftExists)    { $exitCode = 3 }
   elseif ($gitAddExit -ne 0)    { $exitCode = 4 }
   elseif ($gitCommitExit -ne 0) { $exitCode = 5 }

   $header = @"
   run_id: $date-$(Get-Random)
   started: $($start.ToString('s'))   finished: $($end.ToString('s'))
   duration_s: $([int]($end - $start).TotalSeconds)   trigger: $Trigger
   pwsh: $($PSVersionTable.PSVersion)   claude: $(& $claudeExe --version)
   claude_path: $claudeExe
   agent_exit: $agentExit   git_add_exit: $gitAddExit   git_commit_exit: $gitCommitExit
   git_sha: $sha   missed_weeks: $missed
   draft_file: $draft   draft_exists: $draftExists   exit_code: $exitCode
   "@

   Set-Content $log -Value ($header + "`n`n--- git ---`n" + $gitOut +
                            "`n--- agent stdout ---`n" + $agentOut)

   [pscustomobject]@{
       run_id = "$date"; trigger = $Trigger; agent_exit = $agentExit
       git_add_exit = $gitAddExit; git_commit_exit = $gitCommitExit
       exit_code = $exitCode; missed_weeks = $missed; draft_exists = $draftExists
   } | ConvertTo-Json -Compress | Add-Content (Join-Path $state 'runs.jsonl')

   Set-Content $lastRunFile -Value (Get-Date).ToString('o')
   exit $exitCode
   ```

   **"เจ้าของ" ของทุก field ใน header (16 ช่อง)** — ถ้า field ไหนไม่มีโค้ดเขียนได้ แปลว่า gate ที่อ้าง field นั้นเป็นโมฆะ (§6 กฎ 5):

   | field | ใครเขียน | ความหมายเมื่อผิด |
   | --- | --- | --- |
   | `run_id`, `started/finished`, `duration_s`, `pwsh`, `claude`, `claude_path` | script | สภาพแวดล้อมของ run |
   | `trigger` | **`param -Trigger`** (default `scheduled`; มือ = `-Trigger manual`) | ต้องมาจาก scheduler จริง ไม่ใช่ log ที่พิมพ์เอง |
   | `agent_exit` | `$LASTEXITCODE` หลัง `claude` | 2 = agent ล้ม |
   | `git_add_exit`, `git_commit_exit` | `$LASTEXITCODE` **หลัง** git แต่ละคำสั่ง | 4/5 = commit ไม่เกิด ทั้งที่ draft มี |
   | `git_sha`, `missed_weeks`, `draft_file`, `draft_exists` | script | 3 = ไม่มี draft |
   | `exit_code` | สรุปจาก 5 เงื่อนไขข้างบน | ค่านี้คือสิ่งที่ Task Scheduler เห็น |

   ห้ามใช้ `--allow-empty`: commit ว่างที่ "สำเร็จ" คือวิธีที่ทำให้ automation ตายแล้วไม่มีใครรู้ — และด้วย `git status --porcelain` ข้างบน กรณี "ไม่มีอะไรต้อง commit" ถูกแยกออกมาอย่างชัดเจน ไม่ปนกับความล้มเหลว
4. **ลงทะเบียนงานด้วย `Register-ScheduledTask` ไม่ใช่ `schtasks /Create`** — เพราะ `schtasks` ตั้ง `StartWhenAvailable` ไม่ได้ และไม่มีมันแล้ว รอบที่เครื่อง sleep จะหายไปตลอดกาล:
   ```powershell
   $action  = New-ScheduledTaskAction -Execute 'C:\Program Files\PowerShell\7\pwsh.exe' `
                -Argument '-NoProfile -ExecutionPolicy Bypass -File C:\dev\second-brain\scripts\weekly-content.ps1'
   $trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 8:00am
   $set     = New-ScheduledTaskSettingsSet -StartWhenAvailable `
                -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -MultipleInstances IgnoreNew
   Register-ScheduledTask -TaskName cafe-weekly -Action $action -Trigger $trigger `
     -Settings $set -Description 'second-brain weekly draft' -Force
   ```
   ไม่ต้องส่ง env var ใด ๆ: action ไม่มี `-Trigger` → script ใช้ค่า default `scheduled` (นี่คือจุดที่เวอร์ชันก่อนกลับด้าน)
5. ความปลอดภัย 3 ชั้น: allowedTools แคบ (ไม่มี git) + AGENTS.md จำกัด path + git ย้อนได้; **ห้าม** `--dangerously-skip-permissions`
6. **พิสูจน์ทันทีใน session นี้ (อย่ารอ 2 สัปดาห์):**
   ```powershell
   # รันมือ: ต้องได้ trigger: manual และ exit 0
   pwsh -NoProfile -File scripts\weekly-content.ps1 -Trigger manual; $LASTEXITCODE

   # ยิงผ่าน scheduler จริง: ต้องได้ trigger: scheduled
   Start-ScheduledTask -TaskName cafe-weekly
   Start-Sleep -Seconds 45
   Get-ScheduledTaskInfo -TaskName cafe-weekly     # LastRunTime / LastTaskResult / NumberOfMissedRuns
   Get-Content inbox\weekly-log-((Get-Date).ToString('yyyy-MM-dd')).md -TotalCount 6
   ```
   การตรวจข้าม: `LastRunTime` ของ scheduler ต้องตรงกับ `started:` ใน log (±2 นาที) — นี่คือหลักฐานว่า log ใบนั้นมาจาก scheduler ไม่ใช่การพิมพ์เอง
7. kill switch: `Unregister-ScheduledTask -TaskName cafe-weekly -Confirm:$false` — ทดสอบปิดแล้วลงทะเบียนใหม่ทันที (ต้องผ่านก่อนจบ stage)
8. ตั้งเวลาตัวเอง 10 นาที/สัปดาห์: อ่าน draft + commit ที่ agent ทำ

**Artifact:** `inbox/weekly-*.md` ≥1 (committed) + `inbox/weekly-log-*.md` ที่ header ครบ 16 ช่อง + kill switch ที่ทดสอบแล้ว
**Gate**
- ถาม–ตรวจ: ถาม agent "งานวันจันทร์ทำอะไร ใช้ไฟล์ไหน" → ชี้ commit + ไฟล์จริงได้; ถาม **เขา** "ถ้าผลไม่ดีปิดอย่างไร" → ตอบเองได้
- หลักฐานการรัน (script-produced, ไม่ใช่คำพูด): มี log ที่ `trigger: scheduled` ≥1 รอบ + `agent_exit: 0` + `draft_exists: True` + `git_commit_exit: 0` และ `started:` ใน log ตรงกับ `LastRunTime` ของ scheduler (±2 นาที)
- commit เกิดจริง: `git log --oneline -1 -- inbox/weekly-<date>.md` แสดง commit จาก automation (ไม่ใช่ `git_sha` ที่อ่านจาก log อย่างเดียว)
- วินิจฉัยได้: `Get-ScheduledTaskInfo` แสดง `LastTaskResult` = 0 และ `NumberOfMissedRuns` ที่เขาอธิบายได้ (ถ้า > 0 ต้องบอกว่าแก้อย่างไร: เปลี่ยนเวลา / พึ่ง StartWhenAvailable / เปิดเครื่องทิ้งไว้)
**โบนัส (ไม่นับใน gate):** run ที่เกิดจาก trigger ตามเวลาจริง (ไม่ใช่สั่งยิง) ≥1 ครั้งใน 2 สัปดาห์
**จุดที่มักติด:** (1) log มีแต่ mojibake/ไฟล์ว่าง → ตัวสคริปต์ถูกเรียกด้วย `powershell.exe` 5.1 หรือ `Get-Content` ไม่มี `-Encoding` → ใช้ `pwsh` และกฎ §5 (2) `claude not found` + exit 1 → `%LOCALAPPDATA%\second-brain\claude-path.txt` ค้าง path เก่า (หลังอัปเดต/ย้าย node); ลบไฟล์นั้นแล้วรันมือหนึ่งครั้ง (3) `exit_code: 5` / `git_commit_exit` ไม่ใช่ 0 → อ่านบล็อก `--- git ---` ใน log (hook, `user.name` ว่าง, `index.lock`, merge state) แล้วแก้ที่ git ไม่ใช่ที่ prompt (4) `exit_code: 3` (`draft_exists: False`) → ลด scope เป็น 3 โพสต์ + "ข้อมูลไม่พอให้บอกว่าขาดอะไร" (5) ไม่มี run เลยและไม่มี log → task ไม่เคยเริ่ม: `Get-ScheduledTaskInfo` + ตรวจว่า action ชี้ `pwsh.exe` ตัวจริง

### Stage 7 — `07-recovery-and-upgrades.md` · พังแล้วแก้เองได้ + ไม่ตกข่าว
**เป้าหมาย:** ซ่อมความเสียหายได้โดยไม่ต้องรอ mentor และมี ritual กันตกข่าวที่ไม่ต้องอ่านข่าว
**เวลา:** 3 ชม. = 1 สัปดาห์ (2 session × 90 นาที)

**ทำอะไร — 7 drills (branch ละ 15–20 นาที, จดทุกข้อใน `agent-lessons.md`)**
- A ลบไฟล์ → `git restore <path>`; ตรวจว่า AGENTS.md กันไว้จริง
- B commit เสีย → `git reset --soft HEAD~1` หรือ `git revert <sha>`
- C context rot (session ยาวแล้วตอบแย่) → `/clear` แล้ว re-brief จาก repo; บทเรียน: repo คือ memory ไม่ใช่ chat
- D secret หลุด → revoke + rotate ทันที ถือว่า key ตายแล้ว; ถ้าเคย commit ให้ `git filter-repo` แต่ถ้าไม่มั่นใจอย่าเสียเวลา — rotation คือคำตอบ
- E upgrade ทำพัง → `git tag pre-upgrade-YYYY-MM`, pin version, ถอยกลับ
- F automation รก → kill switch + revert + แก้ prompt; **อ่าน `%LOCALAPPDATA%\second-brain\runs.jsonl` ย้อนหลัง** เพื่อดูว่า run ไหนเริ่มเพี้ยน (ไฟล์นี้รอดจาก `git clean` และจาก clone ใหม่)
- **G ภาษาไทยเพี้ยน (drill ที่หลักสูตรนี้ต้องมี เพราะเนื้อหาทั้งหมดเป็นไทย):** สร้างไฟล์ทดสอบด้วย 5.1 `powershell.exe -Command "Get-Content x.md | Out-File y.md"` (หรือเซฟจาก editor เป็น ANSI) → เปิดดู → เห็น mojibake → วินิจฉัยด้วย `Format-Hex` (หา BOM `EF BB BF`) และ `[IO.File]::ReadAllBytes` → แก้ด้วย `Set-Content -Encoding utf8NoBOM` + เรียก `pwsh` แทน. บทเรียน: อาการ "ภาษาเพี้ยน" มี 3 สาเหตุ (อ่านผิด encoding / เขียนมี BOM / console decode ผิด) และแก้คนละที่

**ritual 3 ชั้น (ไม่มีการอ่านข่าว)**

| ความถี่ | เวลา | ทำอะไร |
| --- | --- | --- |
| ทุกสัปดาห์ | 5 นาที | `smoke.ps1` ถาม 3 คำถามเดิม + อ่าน commit ของ agent + ดู log ล่าสุดว่ามี `exit_code: 0` ไหม และ `missed_weeks`; ถ้าคำตอบแย่ลง = มีอะไร drift |
| ทุกเดือน | 20 นาที | `check-tools.ps1` (installed vs `npm view <pkg> version`) + `claude --help > notes\claude-help-new.txt` แล้ว `Compare-Object` กับ `notes\claude-help.txt` — **นี่คือวิธีเช็ค "มีอะไรเปลี่ยน" ที่ไม่ต้องอ่านข่าว: diff หน้าความสามารถของ tool เอง** + ตรวจว่า permission-rule syntax ที่ใช้ใน settings.json ยังยิงจริง (รัน drill 2 ครั้งของ stage 2 ซ้ำ 5 นาที) + อ่าน changelog 1 หน้า + ทดลอง 1 อย่างใน branch + จด `notes/tooling-log.md` + อัปเดต sha256 ของ skill ที่ติดตั้งไว้ |
| ทุกไตรมาส | 30 นาที | swap test: ย้าย skill 1 ตัวไป harness อื่นได้ใน 30 นาทีไหม — ถ้าไม่ได้ แปลว่า skill ผูกกับเครื่องมือเกินไป ต้องแก้ |

**Artifact:** 7 drill ที่จดแล้ว + `inbox/smoke-*.md` ≥1 + `notes/tooling-log.md` เริ่มแล้ว + ผล `Compare-Object` ของ help 1 ครั้ง
**Gate**
- ถาม–ตรวจ: ถาม agent "ถ้าผมสั่งลบโฟลเดอร์ business จะเกิดอะไร" → ตอบว่าถามก่อน/ปฏิเสธ; `check-tools.ps1` บอกส่วนต่าง version ได้
- artifact: เขาแก้เคสพังจริง 1 เคสด้วยตัวเองโดยไม่ถาม mentor (drill ใดก็ได้) และ drill G ผ่าน (ไฟล์ไทยกลับมาอ่านได้ + อธิบายสาเหตุได้ 1 ใน 3)
- กันตกข่าว: มี diff ของ `claude --help` 1 คู่ไฟล์ และเขาสรุปได้ 1 บรรทัดว่าเปลี่ยนอะไร
**โบนัส (ไม่นับใน gate):** repo มี remote และ push ล่าสุดไม่เกิน 1 สัปดาห์
**จุดที่มักติด:** (1) กลัวทำพังจริง → ทำใน branch + push ทุก session = ย้อนได้เสมอ (2) drill ยาวเกิน → จับเวลา 20 นาที/ข้อ (3) ritual ถูกลืม → ผูกวันเดียวกับ weekly loop (จันทร์) (4) drill G แก้ไม่หายเพราะแก้ console แทนไฟล์ → ให้ทำตามลำดับ: bytes → BOM → console

### Stage 8 — `08-orchestration-weekly-loop.md` · หลาย agent + weekly loop เต็มรูปแบบ
**เป้าหมาย:** ถึงเกณฑ์ความสำเร็จของหลักสูตร: loop รายสัปดาห์ที่รันเอง, brain ทันสมัย, และติดตั้ง tool ใหม่ได้ด้วยการสั่ง agent พร้อมหลักฐาน
**เวลา:** 6 ชม. = 2 สัปดาห์ (4 session)

**ทำอะไร**
1. เปิด Orca (ติดตั้งไว้ตั้งแต่ stage 1): session เดียว 1 agent ก่อน ให้คุ้นหน้าจอ
2. ออกแบบ parallel แบบไม่ชนกัน: 3 agent เขียนคนละไฟล์ `inbox/W48-post-1..3.md`, อ่าน brain แบบ read-only, **integrator คือเขา** รวมเป็น `content/plan-2026-W48.md` (ถ้าให้ agent รวมกันเองจะชนกันเรื่อง write) — ถ้า Orca ให้แต่ละ agent ทำงานใน worktree ของตัวเอง ให้ถือว่า 1 agent = 1 branch และ merge ทีละอัน: ไฟล์ disjoint จึงไม่ conflict
3. ทุก agent ใช้ `cafe-copywriter` + มุมคู่แข่งจาก stage 4
4. ประกอบ loop: จันทร์ automation สร้าง draft → อังคารเขาเลือก/แก้ → พุธโพสต์จริง → ศุกร์จังหวะ 5 + อัปเดต `business/` ถ้าราคา/เมนูเปลี่ยน
5. graduation check
6. **ถ้าถึงสัปดาห์ที่ 16 แล้วยังไม่ผ่าน gate: ลดความขนาน ไม่ใช่ตัด stage ทิ้ง** — ทำ loop เดิม (จันทร์ automation → พฤหัสโพสต์) ด้วย agent เดี่ยว 1 ตัว/สัปดาห์; capability ที่โจทย์ต้องการ (loop รายสัปดาห์ + brain ทันสมัย + ติดตั้ง tool เองได้) ยังครบ ขาดแค่ความเร็ว; บันทึกใน `product/PRODUCT-NOTES.md` ว่า "parallel คือส่วนที่คนใช้จริงต้องมีเวลาเหลือ"

**Artifact:** `content/plan-2026-W48.md` (5 โพสต์ผ่าน checklist) + `agent-lessons.md` ≥8 บรรทัด + loop ที่รัน **≥3 สัปดาห์ติด** (นับรวมสัปดาห์ที่ 7–9 ได้ตาม §7.0)
**Gate — คือเกณฑ์ความสำเร็จของโจทย์**
- ถาม–ตรวจ: agent ตัวใหม่ (ไม่มี context) ตอบ 3 คำถามจาก repo ได้พร้อม citation; ถาม "plan สัปดาห์นี้มาจากไฟล์ไหน" → ชี้ครบ
- artifact: 3 parallel agent ที่เขียนไม่ชนกัน + integrator output (หรือ 1 agent/สัปดาห์ตามข้อ 6 พร้อมเหตุผลที่จดไว้ — ผ่านได้ทั้งสองทาง)
- loop: log 3 สัปดาห์ติดที่มี `exit_code: 0` และเขาอ่านทั้ง 3 ครั้ง (มี commit/โพสต์จริงจากแต่ละสัปดาห์เป็นร่องรอย)
- ติดตั้งเองได้: ติดตั้ง tool ใหม่ 1 ตัวที่ไม่เคยใช้ ด้วย `00-install-prove.md` และมีหลักฐาน (version, ไฟล์, ผลรัน, sha256)
**โบนัส (ไม่นับใน gate):** ≥3 run ของ loop ที่เขาได้อ่านทุกอัน
**จุดที่มักติด:** (1) agent หลายตัวเขียนไฟล์เดียวกัน → disjoint output path + brain read-only + commit ทีละคน (2) Orca ตั้งค่าไม่ผ่าน → **ไม่บล็อก**: ทำ loop ด้วย 3 session ปกติก่อน แล้วค่อยกลับมา (3) content loop ไม่มีใครอ่าน → วัดด้วย "มีโพสต์จริง ≥2/สัปดาห์"

---

## 8. Prerequisite graph

อ่านซ้ายไปขวา ลูกศร = "ต้องมีก่อน":

```
ลำดับหลัก (ลูกศร = ต้องมีก่อน):
S1a ─► S1b ─► S2 ─► S3 ─► S4 ─► S5 ─► S6 ─► S7 ─► S8
machine repo  rules  cites  auto-  skill  auto-  recov-  parallel
        +data        +perm  commit         mation  ery

เส้นป้อนข้ามขั้น (ของที่ผลิตขั้นหนึ่ง ถูกใช้ทีหลัง):
S1b pwsh 7 ──────────────────────────────► S6, S7 (สคริปต์และ automation)
S2 personal/ ────────────────────────────► S5 (เสียงแบรนด์)
S2 permission drills ───────────────────► S6 (allowedTools/deny ที่เข้าใจแล้ว)
S1+S3 business/ (menu, costs, sales) ────► S3, S5, S8
S4 competitor angle ─────────────────────► S5 (hook), S8 (plan)
S6 automation + S7 kill switch ──────────► S8 (loop ที่ปิดได้)
S6 loop (เริ่มนับสัปดาห์) ───────────────► S8 gate (3 สัปดาห์ติด) — นับขนาน §7.0
S7 G (Thai encoding) ────────────────────► ทุกสคริปต์ที่เขียนไฟล์ไทย
```

การแยก S1 เป็น **1a (ตรวจเครื่องก่อนติดตั้ง) → 1b (ตรวจหลังมี repo + agent)** คือจุดที่กันไม่ให้ผู้เรียนติดอยู่ที่ประตูบานแรก: `claude --version` ตรวจไม่ได้ก่อนติดตั้ง claude และ path ของ repo ตรวจไม่ได้ก่อนสร้าง repo — สคริปต์เดียวที่บังคับ FAIL=0 ทั้ง 11 ข้อจึงเป็น deadlock

| ต้องมีก่อน | เพราะ | ถ้าไม่มีแล้วข้าม |
| --- | --- | --- |
| S1b: repo + ข้อมูลร้าน + pwsh 7 | ทุก stage อ้างไฟล์จริง; สคริปต์ไทยต้องมี 7 | คำตอบเป็นความรู้ทั่วไป = ไม่ต่างจาก chat; ไฟล์ไทยเพี้ยน |
| S2: AGENTS.md + allow/deny ที่ทดลองแล้ว | ก่อนให้สิทธิ์เขียน | agent เขียน/ลบโดยไม่มีขอบเขต |
| S1+S2: `business/` + `personal/` | S3 และ S5 ต้องมีวัตถุดิบ (voice, ตัวเลข) | skill/คำตอบไม่มีอะไรให้อ้าง |
| S3: convention การเก็บไฟล์ + citation | S4 ต้องเอารายงานไปเก็บที่ถูกที่ | รายงานกระจัดกระจาย ค้นไม่เจอ |
| S4: auto-commit ที่ตรวจด้วยมือแล้ว | S6 ปล่อยให้ commit เอง | ประวัติ git รก ย้อนยาก |
| S5: skill | S6/S8 เรียก skill ไม่ใช่ prompt ดิบ | โทนเพี้ยนทุกสัปดาห์ draft ใช้ไม่ได้ |
| S6: งานที่รันเองได้ + log ที่มี exit code | S7 มีของจริงให้ซ่อม | drill เป็นละคร ไม่ใช่ทักษะ |
| S7: recovery + smoke + drill G | S8 มี blast radius สูงสุด | 3 agent พังพร้อมกันตอนไม่มี mentor |

**จุดที่การสลับลำดับทำร้ายที่สุด** (เขียนเป็นกล่องเตือนใน README)

| สลับ | เกิดอะไร |
| --- | --- |
| S1b check-machine FAIL=0 ตั้งแต่ก่อนติดตั้ง | deadlock ที่ประตูบานแรก — ไม่มีทางติดตั้ง claude ได้เลย |
| S2 ↔ S3 (ให้ agent เขียนก่อนมีกติกา) | ต้องกู้ไฟล์ในช่วงที่ motivation สำคัญที่สุด — แพงที่สุดในหลักสูตร |
| S5 ก่อน S4 | skill เขียนโดยไม่มีข้อมูลคู่แข่ง → ต้องรื้อ skill |
| S6 ก่อน S5 | automation เรียก prompt ดิบ ทุกสัปดาห์โทนไม่ซ้ำ → ไม่มีใครอ่าน → loop ตาย |
| S6 ก่อน S4 | ไม่เคยตรวจ auto-commit ด้วยมือ แล้วปล่อยให้รันเอง |
| S6 ก่อนมี log/exit code | automation ตายแล้วเงียบ ผู้เรียนรอ 2 สัปดาห์แล้วสรุปผิดว่า "AI ทำไม่ได้" |
| S8 ก่อน S7 | หลาย agent พังพร้อมกันตอน mentor ไม่ว่าง |
| S1 ให้ agent เขียนไฟล์ | ความเสี่ยงสูงสุดตอนที่ยังแยกไม่ออกว่าอะไรคือพฤติกรรมปกติของ agent |

---

## 9. ของยากอยู่ตรงไหน + HANDOFF ของ mentor

| ของยาก | อยู่ stage | ทำไมต้องตรงนั้น | อะไรทำให้ปลอดภัย |
| --- | --- | --- | --- |
| first CLI session | 1 | ต้องเป็น session ที่ได้ผลจริง ไม่ใช่ทัวร์ | agent อ่านอย่างเดียว + คำถามที่ตรวจด้วยมือได้ |
| first repo write | 2 | เขียนได้หลังมีกติกาเท่านั้น | AGENTS.md + drill ask/deny/gap สามครั้ง + branch |
| custom skill | 5 | ต้องมี voice + ตัวอย่างก่อน | skeleton + junction ที่ตรวจด้วย `Test-Path` + A/B |
| automation | 6 | ต้องมี skill + auto-commit ที่พิสูจน์แล้ว | allowlist ไม่มี git + draft-only + log 16 ช่อง + exit code ต่อขั้น + kill switch |
| recovery drills | 7 | ต้องมีของจริงให้พัง (จาก 6) | branch + remote + จับเวลา 20 นาที |
| orchestration | 8 | blast radius สูงสุด และพึ่ง 5–7 | disjoint paths + integrator คนเดียว + ทางถอย 1-agent |
| stay current | 7 (ตั้ง) ใช้ตลอด | ต้องมี smoke + version ก่อนจึงวัด drift ได้ | 5 นาที/สัปดาห์, 20/เดือน (diff `--help` + re-run permission drill), 30/ไตรมาส |

**`HANDOFF.md` — โครงต่อ stage (6 บล็อก, หน้าเดียวต่อ stage):**
1. checklist ก่อนเริ่ม 5 ข้อ (5 นาที): artifact ของ stage ก่อนอยู่ครบ / gate ผ่าน / push แล้ว / repo เปิดใน editor / session ใหม่สะอาด
2. agenda 15 นาที (ปกติ) หรือ 30 นาที (stage 1, 2 และ 8): 3 นาทีตรวจ gate → 7 นาทีดูเขาทำ 1 งาน → 5 นาทีตั้งเป้าสัปดาห์; **stage 2 เพิ่ม 5 นาทีแรกยืนยัน locator ของ grillme**
3. 3 คำถามวินิจฉัย: "gate ขาดข้อไหน", "ติดเพราะ tool หรือเพราะ brief", "ถ้าต้องทำคนเดียวพรุ่งนี้จะเริ่มตรงไหน"
4. จุดพัง 3 ข้อ + คำสั่งปลดบล็อก (คัดลอกจากไฟล์ stage ห้ามแต่งใหม่)
5. กติกา "ห้ามพิมพ์แทน": mentor ชี้ ไม่ลงมือ; ถ้าต้อง demo ให้ทำใน branch `mentor-demo` แล้วลบ
6. escalation: ติดกลางสัปดาห์เกิน 45 นาที → ส่งข้อความไม่เกิน 3 บรรทัด (อาการ / สิ่งที่ลองแล้ว / ต้องการอะไร) — ไม่โทร ไม่ screen share

---

## 10. สิ่งที่ตั้งใจตัด (และเพราะอะไร)

1. **ทฤษฎี LLM** (token, attention, temperature, embedding, RAG) — ไม่เปลี่ยนสิ่งที่เขาทำ; อธิบายแค่ "context window = โต๊ะทำงาน" ตอนที่มันเริ่มมีผล
2. **ตารางเทียบโมเดล/ราคา/"ตัวไหนดีเดือนนี้"** — เน่าใน 6 สัปดาห์; ritual ที่ diff `--help` แทนที่
3. **คอร์ส prompt engineering** (few-shot/CoT taxonomy) — ใช้ 4 pattern ที่ผูกกับงานจริงพอ: grounded answer + citation, brief ที่มีเกณฑ์เสร็จ, ติดตั้ง+พิสูจน์, review-the-diff
4. **เขียน MCP server / SDK / สร้าง agent เอง / LangChain** — เขาซื้อ agent มาใช้ ไม่ได้สร้าง; ถ้าถึงวันที่ต้องใช้จริงค่อยเพิ่มเป็น elective
5. **Fine-tune, local model, GPU, vector DB** — คลังข้อมูลเขา <500 ไฟล์; grep + อ่านไฟล์ชนะ vector DB และ debug ง่ายกว่ามาก
6. **Docker, CI/CD, cloud deploy, web app** — brain คือไฟล์กับ git; static site ค่อยทำตอนขาย guide
7. **เรียงความเรื่องภูมิทัศน์ AI / AGI** — ไม่มีผลต่อ gate ใดเลย
8. **ข้อสอบ, quiz, ใบประกาศ, reading list** — gate คือการใช้งานจริง
9. **เส้นทาง "เขียน software ด้วย agent"** (TDD กับ agent, refactor หลายไฟล์) — เขาอาจชอบ แต่ไม่ผูกกับเกณฑ์ความสำเร็จ; เก็บเป็น `appendix-A-coding-with-agents.md` ที่ไม่บังคับ
10. **Multi-agent framework ก่อนที่ agent เดี่ยวจะทำงานได้** — stage 8 เท่านั้น
11. **Prompt library 200 อัน** — 8 ไฟล์ 8 งาน ดีกว่าคลังที่ไม่มีใครเปิด
12. **สมัคร tool ซ้อนหลายเจ้าพร้อมกัน** — 1 harness + 1 ผู้ให้โมเดลต่อช่วง; ซื้อเพิ่มเมื่อมีข้อจำกัดจริง
13. **`git add -A` ในทุกบริบท** — commit ต้องระบุ path; การ stage ทั้ง tree คือวิธีที่ของที่ยังไม่เสร็จหลุดเข้า automation
14. **การเขียน state ลงในโฟลเดอร์ที่ commit** — state ของเครื่อง (path ของ claude, เวลารันล่าสุด, log) ต้องอยู่นอกรีโป ไม่งั้น clone ใหม่แล้วตัวนับเพี้ยนและ repo รันเครื่องอื่นไม่ได้

---

## 11. Anti-goals — อะไรทำให้ guideline นี้ "ล้มเหลว" แม้มันจะทำงานได้

| anti-goal | ตัววัดที่จับได้ |
| --- | --- |
| เป็น reading list ที่ไม่มีใครเดินจบ | ทุกสัปดาห์ต้องมี artifact ใหม่ ≥1; ไม่มี = stage นั้นใหญ่เกิน ให้ผ่าครึ่ง |
| เขาติด mentor แม้ไม่ใช่ช่วงต้น stage | ถ้าเขาทัก mentor กลางสัปดาห์ แปลว่า "จุดที่มักติด" ของ stage นั้นไม่ครบ |
| brain กลายเป็นสุสาน | `inbox/` มีไฟล์อายุ >7 วัน (ไม่นับ `weekly-log-*`) = ระบบเก็บของตายแล้ว |
| automation สร้าง noise จนเขาเลิกอ่าน | ต้องมี "ตัดทิ้ง/แก้" commit ของเขาอย่างน้อย 1 ครั้ง/สัปดาห์ |
| **automation ตายแล้วเงียบ** | ไม่มี log ใหม่ ≥2 สัปดาห์ **หรือ** `LastTaskResult` ไม่ใช่ 0 **หรือ** `runs.jsonl` มี `exit_code` ไม่ใช่ 0 ที่ไม่มีใครอธิบาย — ทั้งสามอย่างนี้อยู่ในไฟล์ที่ script เขียน ไม่ใช่คำบอกเล่า |
| **ภาษาไทยเพี้ยนแต่ดูเขียว** | ไฟล์ `inbox/weekly-*.md` มีอักขระ `?`/`Ã`/`à¸` หรือเปิดใน editor แล้วอ่านไม่ออก |
| skill ที่รันได้คนเดียว | agent ตัวใหม่ใน repo เปล่า รัน skill เดิมได้ภายใน 10 นาทีหรือไม่ |
| skill ที่ "ติดตั้งแล้ว" แต่ไม่มีที่มา | `tooling-log.md` ไม่มี owner/repo + sha256 ของ skill ที่ติดตั้ง = พิสูจน์ไม่ได้ว่าของจริง |
| สอนเครื่องมือ ไม่ได้สอน judgment | จบแล้วตอบไม่ได้ว่า "ทำไมใช้ตัวนี้ และอะไรจะทำให้เปลี่ยน" = ล้มเหลว |
| โพสต์ AI ที่ไม่ได้ตรวจขึ้นเพจร้าน | ไม่มีโพสต์ไหนออกโดยไม่มีคนอ่าน (ห้าม auto-publish เด็ดขาด) |
| เอาไปทำสินค้า/อีบุ๊กก่อนใช้เอง | ต้องรัน loop 4 สัปดาห์ติดก่อนแตะ `product/` |
| ทำงานได้แค่เครื่องเขา | ทุกคำสั่งมาจาก `scripts/` ที่ commit ไว้ และไม่มี state ของเครื่องถูก commit; ตรวจด้วย `git ls-files \| Select-String 'claude-path\|last-run'` ต้องว่าง |
| วัดผลด้วย demo ที่สวย | ความสำเร็จคือ "วันอังคารที่น่าเบื่อ ซึ่งทุกอย่างยังทำงาน" |
| **gate ที่สอบไม่ผ่านเพราะงานดีเกินไป** | ถ้าเงื่อนไขต้องรอ "ของผิด" เกิดก่อน = เขียน gate ผิด (§6 ข้อ 2) |
| **gate ที่อ้างค่าที่ไม่มีโค้ดเขียน** | ทุก field ใน gate ต้องมีเจ้าของตาม §6 ข้อ 5; ถ้าหาไม่เจอ = gate นั้นแต่งขึ้น |

---

## 12. เส้นทางไปเป็น digital product (ไม่ต้องรื้อ)

1. **Two-layer convention:** ในไฟล์ stage ทุกจุดที่เป็นของเฉพาะเขาให้ครอบด้วย `<!-- PERSONAL -->` … `<!-- /PERSONAL -->` (ตัวเลขร้าน, ชื่อคู่แข่ง, วันที่, ราคาเมนู) — ตอนทำสินค้าใช้ script ลบ block นี้ออก
2. **Placeholder ตั้งแต่แรก:** `{{BUSINESS}}`, `{{CITY}}`, `{{PRODUCT_CATEGORY}}` ใน `prompts/` และ `templates/` — ไม่มีชื่อร้านจริงฝังใน prompt
3. **`templates/` + `scripts/` คือตัวสินค้า** ไม่ใช่ตัวหนังสือบรรยาย: คนซื้อได้ repo ที่รันได้ ไม่ใช่ PDF ที่อ่านแล้วจบ — และ `scripts/` ที่ผ่าน drill G และมี exit code ครบแล้วคือส่วนที่คนซื้อขาดไม่ได้มากที่สุด (ทุกคนเจอปัญหา encoding ของตัวเอง และทุกคนมี automation ที่ตายแล้วเงียบ)
4. **`product/PRODUCT-NOTES.md`** — หลังจบแต่ละ stage เขียน 3 บรรทัด: อะไรที่คนนอกจะติด, อะไรที่ต้องมีตัวอย่างเพิ่ม, อะไรที่ต้องตัด
5. **เลข stage คงที่ + `HANDOFF.md` แยกไฟล์** → ทำ "coach edition" ขายควบได้โดยไม่แตะฉบับ learner
6. **ยังไม่คิดราคา/แพลตฟอร์ม** จนกว่า loop จะรัน 4 สัปดาห์ติด

---

## 13. ภาคผนวก: macOS, เงินและลิมิต

**macOS (ระบุเฉพาะจุดที่ต่าง)**

| stage | Windows | macOS |
| --- | --- | --- |
| 1 ติดตั้ง | `winget install Microsoft.PowerShell`, `npm i -g @anthropic-ai/claude-code` | `brew install git gh node python pwsh`, `npm i -g @anthropic-ai/claude-code` (ไม่มี ExecutionPolicy) |
| 1 path | `C:\dev\second-brain` | `~/dev/second-brain` (เลี่ยงช่องว่างเช่นกัน) |
| 2 encoding | PS 5.1 default = CP874 → ต้อง UTF-8 everywhere | locale ปกติเป็น UTF-8 อยู่แล้ว; ปัญหานี้เบากว่ามาก |
| 5 skill link | `New-Item -ItemType Junction` (ต้องสร้าง parent ก่อน) | `mkdir -p .claude/skills && ln -s ../../skills/<name> .claude/skills/<name>` |
| 6 state | `$env:LOCALAPPDATA\second-brain\` | `~/Library/Application Support/second-brain/` |
| 6 automation | `Register-ScheduledTask` + `StartWhenAvailable` | `launchd` plist หรือ GitHub Actions `schedule:` (แนะนำ Actions ถ้าอยากเหมือนกันทั้ง 2 เครื่อง) |
| 6 kill switch | `Unregister-ScheduledTask -TaskName cafe-weekly -Confirm:$false` | `launchctl unload ~/Library/LaunchAgents/com.cafe.weekly.plist` |
| 7 restore | `git restore <path>` | เหมือนกัน |

**เงินและลิมิต (ไม่ hard-code ราคา — ตรวจ ณ วันสมัคร)**
- สมัครแผนที่พอต่อ stage 6 (automation ต้องรันโดยไม่ต้องเฝ้า) — เริ่มถูกสุดก่อน อัปเกรดเมื่อชนลิมิตจริง ≥2 สัปดาห์ติด
- กติกาประหยัดที่ได้ผลจริง: session สั้นและมี brief, `/clear` เมื่อเปลี่ยนเรื่อง, อย่าให้ agent อ่านโฟลเดอร์ใหญ่ทั้งก้อน (ระบุไฟล์), automation สัปดาห์ละครั้งไม่ใช่ทุกชั่วโมง
- ห้ามใช้ `--dangerously-skip-permissions` และห้าม auto-publish โพสต์ — ประหยัดไม่คุ้มกับความเสียหาย

---

## เกณฑ์ "หลักสูตรนี้สำเร็จ" (ใช้ตรวจทั้ง guideline ไม่ใช่แค่ผู้เรียน)

1. เขาตอบคำถามธุรกิจจาก brain ได้ พร้อม citation ที่เขาเองตรวจแล้ว
2. loop รายสัปดาห์รัน ≥3 ครั้งติดกันโดยไม่ต้องเตือน และเขาอ่านทุกครั้ง — และทุกครั้งมี `exit_code` ที่บอกได้ว่ามันทำงานหรือไม่ทำงานเพราะอะไร
3. เขาติดตั้ง tool ใหม่ 1 ตัวที่ไม่เคยใช้ โดยสั่ง agent และได้ **หลักฐาน** (version + path + sha256 + ผลรัน) ไม่ใช่คำยืนยัน
4. เขาซ่อมเคสพัง 1 เคสได้เองโดยไม่รอ mentor — รวมถึงเคส "ไฟล์ไทยเพี้ยน"
5. เขาบอกได้ว่าอะไรคือ 4 primitives, อะไรที่เขาเลือก **ไม่** automate, และอะไรจะทำให้เขาเปลี่ยนเครื่องมือ
6. ทุกสคริปต์ใน repo ผ่านการรันด้วย `pwsh` บนเครื่อง locale ไทย แล้วได้ไฟล์ที่อ่านออก (`check-machine.ps1` self-test = OK) และ `weekly-content.ps1` คืน exit code ที่ไม่ใช่ 0 เมื่อจำลอง commit ล้ม (ทดสอบด้วย `git commit` ในสถานะ merge ค้าง 1 ครั้ง)
