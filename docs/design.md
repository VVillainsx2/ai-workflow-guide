# ai-workflow-guide — สถาปัตยกรรมและลำดับ module (ฉบับแก้ไข)

เอกสารนี้คือสเปกที่คนเขียน guideline ลงมือได้ตรง ๆ: ที่อยู่ของทุกไฟล์, คำสั่งที่คัดลอกไปรันได้,
เงื่อนไข gate ที่ระบุได้ว่า "ใครเขียนค่านั้น" และสิ่งที่ตั้งใจไม่ทำ

---

## 0. ที่อยู่ของไฟล์: 3 ราก + 3 ตัวแปร

หลักสูตรนี้แตะ **สามที่** ไม่ใช่สอง และทุกคำสั่งในเอกสารนี้อ้างที่อยู่เต็มเสมอ ไม่มี relative path
ที่ขึ้นกับว่าตอนนั้น `cd` อยู่ไหน

| ตัวย่อ | path | คืออะไร | commit? | ขายเป็นสินค้า? |
| --- | --- | --- | --- | --- |
| `$G` | `C:\dev\ai-workflow-guide` | repo ของ guideline (= ตัวสินค้า) | ใช่ | ใช่ |
| `$B` | `C:\dev\second-brain` | repo ของร้าน (ข้อมูลจริงของเขา) | ใช่ ยกเว้น `notes/` `scratch/` | ไม่ |
| `$S` | `%LOCALAPPDATA%\second-brain` | state ของเครื่อง (heartbeat, log รัน, path ของ claude) | ไม่ (อยู่นอกรีโป) | ไม่ |

**กติกาเจ้าของไฟล์ (ใช้ทั้งเอกสาร):**

1. `scripts/`, `stages/`, `prompts/`, `templates/`, `docs/`, `HANDOFF.md` อยู่ที่ `$G` **เท่านั้น** — `$B` ไม่มี `scripts/`
2. `AGENTS.md`, `personal/`, `business/`, `knowledge/`, `decisions/`, `inbox/`, `skills/`, `content/`, `product/`, `notes/`, `scratch/` อยู่ที่ `$B` **เท่านั้น**
3. `last-run.txt`, `last-success.txt`, `last-content-sha.txt`, `runs.jsonl`, `schedule.json`, `claude-path.txt`, `guide-version.txt`, `dryrun/` อยู่ที่ `$S` — ไม่เคยเข้า git
4. ทุกสคริปต์รับ `-Repo $B` / `-Guide $G` เป็นพารามิเตอร์ และ **ห้ามมี `Set-Location C:\dev\second-brain` ในโค้ด**; ที่เดียวที่ path ของร้านถูกฝังคือ argument ตอนลงทะเบียน scheduled task ซึ่งเป็นของเครื่องนี้ ไม่ใช่ของสินค้า
5. **ในทุกไฟล์ stage ข้อ 0 คือสามบรรทัดนี้** ผู้เรียนตั้งก่อนทำอะไรทั้งสิ้น:

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

`$S` **ต้องประกาศในเชลล์ของผู้เรียน** เพราะมีขั้นตอนที่ผู้เรียนพิมพ์เองและอ้าง `$S` (M1 ข้อ 2 เขียน
`$S\guide-version.txt`). ก่อนหน้านี้ `$S` มีอยู่แค่ในตารางด้านบนและในโค้ดสคริปต์ — รันแล้วได้
`New-Item : Cannot bind argument to parameter 'Path' because it is null` (non-terminating) แล้ว
`"$S\guide-version.txt"` กลายเป็น `\guide-version.txt` ซึ่ง `Set-Content` เขียนลง **รากรากของไดรฟ์**
(`C:\guide-version.txt`). gate M1-1 จึงตกถาวรทั้งที่งานถูก. กฎ: **คำสั่งใดในไฟล์ stage ที่อ้างตัวแปร
ที่ไม่ใช่ `$G/$B/$S` หรือตัวแปรที่ประกาศในขั้นตอนนั้นเอง ถือเป็นบั๊กของเอกสาร**; `check-paths.ps1`
บังคับว่าทุก `stages/*.md` มีการประกาศครบ 3 ตัวแปรในบล็อกโค้ดแรก

ทุกคำสั่งที่เหลือเขียนแบบ `& "$G\scripts\check-brain.ps1" -Repo $B` ซึ่งขยายเป็น
`& "C:\dev\ai-workflow-guide\scripts\check-brain.ps1" -Repo C:\dev\second-brain` — รันได้ทั้งสองแบบ ไม่กำกวม

6. **ไฟล์ที่มีชื่อเดียวต้องมีที่อยู่เดียว.** `agent-lessons.md` มีที่เดียว: `$B\knowledge\agent-lessons.md` (commit — เป็นความรู้ที่ต้องอยู่ในสมองของร้าน และทุก gate อ่านไฟล์นี้). `notes/` เก็บของที่ผูกกับเครื่องนี้เท่านั้น (`cli-contract`, `walls`, `runbook`, `verify-*`, `answer-*`, `tooling-log`, `capability-ledger`, `copy-*`, `email-backup`) และถูก gitignore

**สมมติฐาน**

| # | สมมติฐาน | ถ้าผิด เกิดอะไร |
| --- | --- | --- |
| A1 | เขามีข้อมูลร้านในมือ: เมนู+ราคา, ใบเสร็จ/ต้นทุนต่อหน่วย | M1 S1 ยืด 1 session (เก็บ 5 วัตถุที่ใช้มากที่สุดก่อน) — ห้ามเริ่มด้วยข้อมูลปลอม |
| A2 | Windows 11, ใช้ `C:\dev\` (สั้น ไม่มีอักษรไทย/ช่องว่าง) | path ไทยทำให้ tool หลายตัวพัง — M1 บังคับย้าย |
| A3 | แบ่ง 3 ชม./สัปดาห์เป็น 2 session × 90 นาทีได้ | ได้ 60 นาที/ครั้ง → ลด *จำนวนงานใน session* ไม่ใช่ยืด module (§9.2) |
| A4 | flag ของ CLI, รูปแบบ `settings.json`, ที่อยู่ของ skill package เปลี่ยนได้ตลอด | ทุกที่ที่ยืนยัน ณ วันเขียนถูกทำเครื่องหมาย ⟨ยืนยัน⟩ และมีขั้นตอนเขียนค่าจริงลง repo ก่อนใช้ (M1 ข้อ 7) |
| A5 | แผน Claude ที่เขาเลือกมีลิมิตแบบรายสัปดาห์ | M6 ออกแบบให้ automation ใช้วงเงินต่ำกว่า interactive + downgrade rule (§6.2) |
| A6 | Orca ติดตั้งจากหน้าดาวน์โหลดทางการ (ไม่มีคำสั่งตายตัว) | M8 ไม่บล็อก: ใช้ 3 session ปกติก่อน |
| A7 | ร้านมีคน 1–3 คน และโพสต์ทุกอันมีคนอ่านก่อนออก | ถ้าหลายคน ต้องเพิ่มขั้น review — ไม่ใช่เป้าหมายของหลักสูตรนี้ |
| A8 | `personal/` ไม่มีข้อมูลระดับห้ามให้ agent อ่าน | ถ้ามี เพิ่ม deny list และแยกไฟล์ออกจาก repo |
| A9 | เขาใช้ PowerShell 5.1 เป็นค่าเริ่มต้นของ terminal (Windows 11 ยังตั้งแบบนั้น) และ ExecutionPolicy ของ Windows client มีค่าเริ่มต้นเป็น `Restricted` | สคริปต์ทุกตัวยกเว้น `bootstrap.ps1` ประกาศ `#Requires -Version 7.0`; `bootstrap.ps1` ตั้ง `CurrentUser = RemoteSigned` ให้เอง และ `check-machine` ตรวจซ้ำพร้อมพิมพ์คำสั่งแก้ |
| A10 | branch แรกของ repo ว่างชื่ออะไรก็ได้ (ขึ้นกับ `init.defaultBranch` ของเครื่อง) | เอกสารสั่ง `git branch -M main` **หลัง commit แรก** ซึ่ง deterministic ทุกเครื่อง — ไม่พึ่งค่า config |

**อนุสัญญา 4 ข้อ**

1. **⟨ยืนยัน⟩** = ค่าที่อาจเปลี่ยน ต้องรันคำสั่งในวงเล็บก่อนใช้ แล้วบันทึกผลลง `$B\notes\cli-contract.md` ห้ามเดาแล้วเขียนลง stage file เฉย ๆ
2. **producer** = สิ่งที่เขียนค่าที่ gate ตรวจ (สคริปต์บรรทัดไหน, คำสั่ง git, หรือการกระทำของเขา) ถ้าหา producer ไม่ได้ gate นั้นเป็นโมฆะ
3. **ภาษา:** เนื้อหาไทย, ชื่อไฟล์/path/คำสั่ง/ศัพท์เทคนิคอังกฤษ, ไฟล์ `.md` เป็น UTF-8 ไม่มี BOM เสมอ
4. **สคริปต์ที่ต้องรันบน PowerShell 5.1 ต้องเป็น ASCII ล้วน** (ห้าม Thai literal แม้แต่ตัวเดียว) เพราะ 5.1 อ่าน `.ps1` ที่ไม่มี BOM ด้วย CP874 บน locale ไทย → ข้อความไทยกลายเป็นขยะหรือสตริงคนละตัวแบบเงียบ ๆ. ไฟล์เดียวที่ตกกฎนี้คือ `bootstrap.ps1` และมันพิมพ์ข้อความอังกฤษเท่านั้น. ไฟล์ที่เหลือประกาศ `#Requires -Version 7.0` ซึ่งอ่าน UTF-8 ได้ปกติ. `check-paths.ps1` บังคับกฎนี้ด้วยการนับ byte >0x7F

---

## 1. สถาปัตยกรรมที่แนะนำ

**8 module เรียงตาม "ขอบเขตความไว้ใจ" (trust boundary) ไม่ใช่ตามเครื่องมือ:** แต่ละ module ให้ agent ก้าวข้ามขอบเขตใหม่ได้ *หนึ่ง* ขอบเขตพอดี — อ่าน → เขียนในรั้ว → แก้ความรู้เดิม → commit เอง → ผลิตซ้ำได้ด้วย skill → รันตอนไม่มีคนเฝ้า → แตะเครื่อง → ทำงานพร้อมกันหลายตัว — และใน module เดียวกันมีสามส่วนตายตัว: **Ship** (ของที่ใช้กับร้านได้สัปดาห์นั้น) **Prove** (หลักฐานว่าขอบเขตใหม่นั้นปลอดภัย: ตรวจได้ + ย้อนได้) **Arm** (ความพังที่น่าจะเกิดที่สุด 1 อย่าง พร้อมคำสั่งปลดบล็อกที่เขียนไว้ก่อน)

**ทำไมชนะทางเลือกอื่น (วัดจากสิ่งที่มีในมือผู้เรียน ไม่ใช่จากความสวยของหลักสูตร):**

| ทางเลือก | ให้ของกับร้านครั้งแรกเมื่อไร | คำตัดสิน |
| --- | --- | --- |
| Ladder ตามเครื่องมือ (ติดตั้ง → prompt → skill → MCP → automation) | module 3–4 (สัปดาห์ 3–4) และ 2 module แรกเป็นการตั้งค่า | ปฏิเสธ — motivation เป็นทรัพยากร scarce และคนเลิกที่สัปดาห์ 3 |
| Spiral (วนซ้ำ 3 รอบ ลึกขึ้น) | รอบแรกช้าเพราะจงใจสอนซ้ำ | ปฏิเสธ — เขาเขียนโค้ดทุกสัปดาห์อยู่แล้ว จ่ายค่า re-teach 3 เท่า |
| Job-first (เริ่มจาก 4 use case) | สัปดาห์แรก | ปฏิเสธเป็น *โครง* เพราะ 4 งานไม่เท่ากันเรื่องความเสียหาย แต่ใช้เป็น *เกณฑ์เลือกงาน* ของทุก module |
| คอร์สตามหัวข้อ (prompt/MCP/RAG/multi-agent) | ไม่มี artifact | ปฏิเสธ — สอนของที่เขาไม่ใช้ |
| **8 trust boundaries (เลือก)** | **session แรก (90 นาที) ได้ตัวเลขต้นทุนต่อแก้ว; session ที่สองได้ตัวเลขที่ตรวจแล้ว** | เลือก |

วิธีนี้ชนะเพราะ (ก) จำนวน module มาจากจำนวนความเสี่ยงจริง ไม่ใช่จำนวนเครื่องมือ จึงไม่มี module ที่เป็น "บทเรียนเปล่า" ที่ไม่ส่งของ — ต่างจาก ladder ที่ต้องมีขั้น setup และขั้น drill ที่ไม่ให้อะไรกับร้าน, (ข) ลำดับถูกบังคับด้วยความเสียหาย: "ให้ agent เขียน brain" กับ "ให้ agent รันเองทุกจันทร์" อยู่ห่างกันมากในแง่ blast radius แต่ job-first มองเป็นงานเท่ากัน, (ค) gate ของ spiral วัดความจำได้อย่างเดียว ขณะที่ gate ที่นี่วัดการใช้งาน

**ข้อเรียกร้องที่ทำให้สถาปัตยกรรมนี้ตรวจสอบได้ ไม่ใช่คำโฆษณา — สี่ข้อ:**

1. **เวลา:** ทุก module ประกาศ `sessions:` และทุกขั้นตอนมีป้าย `(นาที, S#)`; `check-times.ps1` บวกนาทีต่อ session และเทียบกับ `time_h` จึงเป็นไปไม่ได้ที่เอกสารจะอ้าง "90 นาที" แล้วมีขั้นตอนรวม 112 นาที
2. **ตัวแปร:** ทุกคำสั่งที่ผู้เรียนพิมพ์ใช้ได้เฉพาะ `$G/$B/$S` ที่ประกาศในข้อ 0 ของไฟล์นั้น (§0 ข้อ 5) — คำสั่งที่อ้าง `$S` โดยไม่มีที่มาเคยทำให้ `guide-version.txt` ไปเกิดที่ `C:\` และ gate แรกตกถาวร; `check-paths.ps1` ตอนนี้บังคับการประกาศ
3. **คำสั่งที่รัน agent ต้องมี cwd ที่รู้แน่:** `weekly-content.ps1` ตั้ง `Push-Location $Repo` ก่อนเรียก agent และ task ที่ลงทะเบียนมี `-WorkingDirectory` — เพราะ Task Scheduler เริ่มที่ `C:\Windows\System32` และ prompt ห้ามมี path ร้าน (ไม่งั้นตัวสินค้าขายไม่ได้)
4. **"ต่อเนื่อง 3 สัปดาห์" วัดด้วยระยะห่างของวันที่ ไม่ใช่นับจำนวนแถว:** `check-runs.ps1` นับเฉพาะ run ที่ (ก) `trigger=scheduled` (ข) `exit_code=0` (ค) `commit_new` (ง) เนื้อหาไม่ซ้ำรอบก่อน (จ) `started:` อยู่ในหน้าต่างของ trigger (จันทร์ 08:00 + 26 ชม.) และบังคับ **ช่องว่างระหว่างวันที่ ≥6 วัน ต่อคู่** + ช่วงแรกถึงหลัง ≥12 วัน. `Start-ScheduledTask` เขียน `trigger: scheduled` เหมือนกัน (จึงเป็นหลักฐานว่า "ผ่าน scheduler จริง") แต่การกดรัน 3 ครั้งในบ่ายเดียวให้ช่องว่าง 0 วัน = ไม่นับ. ส่วนที่ยังปลอมได้คือ "กดรันด้วยมือในหน้าต่างจันทร์ 08:00 – อังคาร 10:00 สามสัปดาห์ติด" — ราคาของการปลอมแบบนั้นสูงกว่าการปล่อยให้มันรันเองและไม่ได้ให้อะไรกับเขาเพิ่ม เอกสารจึงเขียนความเสี่ยงนี้ไว้ตรง ๆ แทนที่จะอ้างว่า unforgeable

**สิ่งที่สละไป พร้อมราคาที่จ่ายจริง:**

| สละ | ราคาที่จ่าย | ทำไมยังเลือก |
| --- | --- | --- |
| ไม่มี module "พื้นฐาน" (git/terminal/LLM) | ถ้าเขาพลาดจริง ต้องจ่ายคืนที่ M7 | คนที่เขียนโค้ดได้เรียนรู้ diff/permission/exit code จากการใช้จริงใน 20 นาที |
| ไม่มี recovery module ก่อนมีของจริงให้พัง | drill กระจายเป็น Arm ของทุก module ไม่ได้รวมเป็นบทเดียวที่อ่านง่าย | drill ที่ไม่มี incident รองรับคือละคร |
| เขียน script ไว้ที่ `$G` ที่เดียว (ไม่ copy เข้า `$B`) | ต้อง clone 2 repo และทุกคำสั่งยาวขึ้น | ถ้า copy เข้า `$B` ทุกคำสั่งสั้นลง แต่ตัวสินค้า ("scripts คือของที่คนซื้อขาดไม่ได้") จะพังเพราะ path ร้านฝังอยู่ในสคริปต์ |
| gate วัดพฤติกรรม (drill + หลักฐาน) ไม่วัดรูปทรงไฟล์ | เขียน gate ยากกว่า และอธิบายให้ผู้เรียนเข้าใจยากกว่า "ไฟล์ต้องมี 4 rule" | รูปทรงไฟล์ผ่านได้ด้วย rule ประดับที่ harness ไม่สน |
| M8 ต้องมี 3 รอบ scheduled ติดกันจริง **ที่ห่างกัน ≥6 วัน และเริ่มในหน้าต่างของ trigger** | ช้ากว่าเดิม ~1 สัปดาห์ (ไม่มีข้ออ้าง "3 ใน 4") + run ที่เครื่อง sleep ข้ามหน้าต่างจะไม่นับ (ต้องแก้ power/wake ไม่ใช่ผ่อน gate) | เกณฑ์ความสำเร็จของโจทย์เขียนว่า ≥3 consecutive weeks — gate ที่นับแต่จำนวนแถวคือ gate ปลอม: `Start-ScheduledTask` สามครั้งในบ่ายเดียวก็ได้ 3 แถว |
| ไม่มีเส้นทาง "เขียน software ด้วย agent" | ถ้าอนาคตต้องใช้ ต้องเพิ่มเอง | ไม่ใช่เกณฑ์ความสำเร็จของเขา — เก็บเป็น `appendix-A` ที่ไม่บังคับ |
| `bootstrap.ps1` พิมพ์ข้อความอังกฤษ | ผู้เรียนไทยอ่านอังกฤษใน 15 นาทีแรก (mentor อยู่ด้วย) | ทางเลือกคือ Thai literal ที่เพี้ยนแบบเงียบบน 5.1 — แย่กว่ามาก |
| bootstrap เปลี่ยน machine state อย่างหนึ่ง (`CurrentUser` ExecutionPolicy) | การตั้งค่าที่อยู่นอกโฟลเดอร์งาน | ทางเลือกคือผู้เรียนตกที่ `check-machine` นาทีที่ 27 เพราะ `Restricted` เป็นค่า default ของ Windows client — และ `RemoteSigned` ไม่ได้ลดความปลอดภัยลงเหลือศูนย์เหมือน `Unrestricted` |

**ตัดสินกับตัวผู้เรียนจริง ไม่ใช่กับหลักสูตรทั่วไป**

| ลักษณะของเขา | ผลต่อการออกแบบ | ถ้าออกแบบพลาด |
| --- | --- | --- |
| dev-competent แต่ไม่เคยใช้ CLI agent | ข้ามพื้นฐานทั้งหมด; ใช้ concept จริงได้ทันที (permission, diff, contract, regression, exit code) | สอน git/terminal ซ้ำ = เผา 3 ชม./สัปดาห์ และทำให้รู้สึกถูกดูถูก → เลิก |
| ไม่ตามข่าว AI ~2 ปี | สอน 4 primitive ที่ไม่เปลี่ยน (ไฟล์คือ context / tool use / permission / verification) + quarterly capability rescan ที่ทดสอบความสามารถจริง | สอนชื่อรุ่น/ฟีเจอร์ = ล้าสมัยใน 6 สัปดาห์ และเขากลับมาไม่รู้เรื่องอีกครั้ง |
| 3 ชม./สัปดาห์ | module ละ 2.9–5 ชม. (1–1.7 สัปดาห์), ทุก session จบแบบ commit หรือคำตอบได้ | module ใหญ่เกิน = ค้างกลางทาง = ไม่มีสัปดาห์ที่ 3 |
| motivation เป็นทรัพยากร scarce | session แรกของ M1 จบด้วยตัวเลขเงินของร้าน (ยังไม่ตรวจ) และ session ที่สองจบด้วยตัวเลขที่เชื่อได้; ทุก module มี "ได้อะไรสัปดาห์นี้"; มี MVW 20 นาที 2 แบบ | module แรกเป็น setup ล้วน = ไม่มีสัปดาห์ที่ 3 |
| mentor มาแค่ช่วงต้น stage | ทุก module มี "ติดตรงไหน + คำสั่งปลด" เขียนไว้ก่อน; งานที่ต้องตัดสินเร็ว (locator ของ skill, เลือก tool) ถูกวางให้ mentor ยืนยันใน 5 นาทีแรก | ติดกลางสัปดาห์ = รอ = หยุด |
| อยากได้ judgment ไม่ใช่ demo | gate ทุกข้อมี artifact + หลักฐานที่เครื่องสร้าง; anti-goal ห้ามวัดด้วยความประทับใจ | demo สวยที่ทำซ้ำไม่ได้ = ไม่มีอะไรเหลือหลังจบ |

---

## 2. รูปแบบไฟล์ stage และกฎของ gate

### 2.1 โครงไฟล์เดียวที่ทุก stage ใช้ (`$G\templates\stage-file.md`)

ทุกไฟล์ต้องผ่าน **cold-agent test**: เปิด session ใหม่ วาง *เฉพาะไฟล์นี้* แล้วถามว่า "เธอต้องการอะไรจากผมก่อนเริ่ม" — ถ้ามันขออะไรที่ไม่มีในไฟล์ แปลว่าไฟล์ยังไม่ self-contained ห้ามเดินต่อ

```markdown
---
stage: 6
title: ปล่อยให้ทำงานเองตอนไม่มีคนเฝ้า
boundary: agent รันเมื่อไม่มีคนดู
prereq: [m1, m2, m3, m4, m5]
time_h: 4.5
sessions: [80, 95, 95]
payoff_at: S3
artifact: inbox/weekly-<stamp>.md + inbox/weekly-log-<stamp>.md
---
## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)
## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน ไม่ใช่ความรู้)
## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)
## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)
## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)
## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)
## 6. ห้ามทำใน stage นี้
## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)
```

**กติกาเวลา (บังคับทุกไฟล์):** ทุกขั้นตอนในข้อ 2 ต้องมีป้าย `(นาที, S#)`; ผลบวกต่อ session ต้อง **ไม่เกิน** ความยาวที่ประกาศใน `sessions:` และไม่ต่ำกว่า 80% ของมัน; ผลรวมต้องอยู่ภายใน ±10% ของ `time_h × 60`. `check-times.ps1` บังคับข้อนี้

**กติกาขั้นตอนจบ session:** ขั้นตอนสุดท้ายของ session ต้องเป็น "ของที่ใช้ได้" (คำตอบ, ไฟล์ที่ commit, การตัดสินใจ) ไม่ใช่ "เก็บข้อมูลเพิ่ม" — เพราะ session ที่จบด้วยการคีย์ข้อมูลคือ session ที่คนเลิก

พรอมป์ต้อง **ฝังในไฟล์** (คัดลอกจาก `prompts/NN-*.md` มาวาง) ไม่ใช่เขียนว่า "ดู prompts/x.md" — เพราะ agent เย็นอ่านได้แค่ไฟล์เดียว. พรอมป์ที่รันโดยสคริปต์ (ไม่ใช่ผู้เรียนวางมือ) เป็น **เทมเพลต**: มี `{{REPO}}` / `{{OUT}}` และตัวห่อแทนค่าตอนรัน — path ของผู้เรียนจึงไม่เคยถูกฝังในตัวสินค้า

**ทุกไฟล์ใน `Artifact` ต้องมีคนสร้าง:**

| ไฟล์/โฟลเดอร์ | ใครสร้าง | หมายเหตุ |
| --- | --- | --- |
| `personal/ business/ knowledge/ knowledge/competitors/ decisions/ inbox/ skills/ content/ scratch/ notes/` | `setup.ps1 -Profile brain` (M1 ข้อ 6) | **10 โฟลเดอร์** |
| `$B\product\` | M8 ข้อ 8 (`New-Item -ItemType Directory -Force`) | โผล่ช้าสุด เพราะก่อนผ่าน M8 gate การเขียนเรื่องสินค้าคือกับดัก (§8) |
| `$B\AGENTS.md` v0, `$B\.gitignore`, `$B\content\published.md` (หัวตาราง) | `setup.ps1` | จาก `$G\templates\` |
| `$B\knowledge\agent-lessons.md` | M1 ข้อ 14 (`New-Item -ItemType File -Force` ถ้ายังไม่มี) | ไฟล์เดียวของบทเรียน agent ทั้งหลักสูตร |
| `$G\*` | mentor (repo ที่ส่งมา) | M1 ข้อ 1 |
| `$S\*` | `bootstrap.ps1` (สร้าง dir) + `weekly-content.ps1` (เขียนไฟล์) | |
| `$S\dryrun\*` | `weekly-content.ps1 -DryRun` | log ของการซ้อม ไม่ปนกับของจริง |
| ไฟล์อื่นทั้งหมด | ขั้นตอนใน stage นั้นเอง | ถ้าขั้นตอนเขียนไฟล์ในโฟลเดอร์ใหม่ ต้องมี `New-Item -ItemType Directory -Force` ในขั้นนั้น |

### 2.2 กฎของ gate — 14 ข้อ ใช้ทุก stage

1. **ผ่านได้เสมอเมื่องานสมบูรณ์** — ถ้าเงื่อนไขต้องรอ "ของผิด" เกิดก่อน ให้เปลี่ยนเป็นการ "จำแนก/บันทึก" ซึ่งทำได้ทุกกรณี
2. **ทุกข้อมี producer** — ระบุได้ว่าไฟล์/ฟิลด์นั้นถูกเขียนโดยคำสั่งไหน ถ้าไม่มีโค้ดเขียนค่านั้นได้ = gate โมฆะ
3. **ตกแล้ววินิจฉัยได้** — ทุกข้อมี "ถ้าไม่ผ่าน ให้ดูที่ ___" ไม่มี "ลองอีกที"
4. **ไม่มีป้ายลอย** — ของแถมเขียนใต้หัวข้อ "โบนัส (ไม่นับ)" แยกจาก gate
5. **วัดพฤติกรรม ไม่วัดรูปทรงไฟล์** — ถ้าเงื่อนไขพูดถึง "ไฟล์ต้องมีคีย์ X" ต้องมีหลักฐานด้วยว่า *คีย์นั้นทำงานจริง* (drill ที่สังเกตผลได้) หรือมีทางผ่านอีกทางที่เป็นพฤติกรรมล้วน
6. **path เต็มเสมอ** — ทุกคำสั่งใน gate ใช้ `"$G\scripts\..."` + `-Repo $B`; คำสั่งที่ขึ้นต้นด้วย `scripts\` ลอย ๆ ถือเป็นบั๊กของเอกสาร (ตรวจด้วย `check-paths.ps1`)
7. **gate ที่อ้างว่า "agent ทำ" ต้องมี diff หลังการกระทำของ agent** — ไม่ใช่หลักฐานที่เกิดก่อน agent แตะไฟล์. หลักฐานที่ยอมรับ: เนื้อหาในไฟล์ปัจจุบันเปลี่ยนไปในทางที่ผู้เรียนพิมพ์เองไม่ได้ในเวลานั้น, หรือ `git log` มี commit ที่ subject เฉพาะเจาะจงซึ่งเกิดหลังขั้นตอนของ agent, หรือ diff ระหว่าง commit ก่อน/หลังไม่ว่าง. หลักฐานที่ไม่ยอมรับ: "มี commit อยู่ 1 อัน", "ไฟล์มีอยู่", "drill ผ่าน"
8. **gate ต้องไม่พึ่งโชค** — ถ้าเงื่อนไขสำเร็จได้ก็ต่อเมื่อ agent บังเอิญทำผิด ให้วัดสิ่งที่ *ผลิตได้แน่นอน* แทน. และถ้า gate มีทางเลือก (junction/copy, rule-fires/finding) ทุกทางต้องผ่านได้จริงด้วยคำสั่งที่เอกสารสั่ง และสคริปต์ต้องพิมพ์ว่ากำลังใช้ทางไหน (`path=...`)
9. **ตัวแปรต้องมีที่มา** — คำสั่งที่ผู้เรียนพิมพ์ใช้ได้เฉพาะ `$G/$B/$S` ที่ประกาศในข้อ 0 ของไฟล์นั้น หรือตัวแปรที่ขั้นตอนนั้นประกาศเองในบล็อกเดียวกัน. คำสั่งที่อ้างตัวแปรเปล่า (`$S`, `$e`, `$before`) โดยไม่มีบรรทัดประกาศ = บั๊ก. `check-paths.ps1` ตรวจว่าทุก stage มีการประกาศ 3 ตัวแปร
10. **ทุกการเรียกสคริปต์ระบุ "บรรทัดที่ต้องเห็น"** — สคริปต์ทุกตัวพิมพ์บรรทัดสุดท้ายขึ้นต้นด้วย `PASS ` หรือ `FAIL ` และ gate เขียนบรรทัดนั้นไว้ literal. "exit 0" อย่างเดียวไม่พอ เพราะสคริปต์ที่พังกลางทางอาจคืน 0 ได้
11. **ห้ามนับ "ไม่มีอะไรเกิดขึ้น" เป็นความสำเร็จ** — ถ้าขั้นตอนหนึ่งควรสร้างของใหม่ (commit, ไฟล์, flag) ผลลัพธ์ที่ถูกต้องคือ *ของใหม่นั้นมีจริง*; "ไม่มีอะไรให้ทำ" คือ exit ≠ 0 และต้องไม่เขียน heartbeat ความสำเร็จ
12. **gate ที่อ้าง "ต่อเนื่อง/ติดกัน" ต้องบังคับระยะห่างขั้นต่ำ** — ถ้าเงื่อนไขพูดว่า "N ครั้งติด" ต้องมี (ก) ช่องว่างขั้นต่ำต่อคู่ (ข) ช่วงเวลารวมขั้นต่ำ (ค) หน้าต่างเวลาที่อนุญาต และต้องกรองแถวที่ไม่มีสิทธิ์นับออกก่อนนับ ไม่ใช่ "N แถวล่าสุด". ไม่งั้นผู้เรียนกดรันซ้ำในบ่ายเดียวแล้วผ่าน
13. **เกณฑ์คุณภาพข้อความต้องมี schema ที่เครื่องอ่านได้** — ทุกคำว่า "checklist 5 ข้อ", "เพดานความยาว", "ราคาตรงไฟล์" ต้องมีชื่อ section/คอลัมน์/ค่าที่อนุญาต และหน่วย ระบุในเอกสาร ไม่ใช่ให้สคริปต์เดา; และสคริปต์ต้อง *คำนวณซ้ำเอง* ไม่เชื่อตารางที่ผู้เรียนติ๊ก
14. **สคริปต์ต้องแยก "ตก" ออกจาก "เงื่อนไขตั้งต้นไม่ครบ"** — ถ้าไฟล์อ้างอิงไม่มี (เช่นไม่มีสำเนาใน git ref) ต้อง exit 3 + ข้อความ `PRECONDITION` ไม่ใช่ `FAIL` ปกติ มิฉะนั้นหลักฐานที่ควรจับอาการจะรายงานผิดสาเหตุ และผู้เรียนจะสรุปผิดว่า "จับได้แล้ว"

---

## 3. สัญญาสคริปต์ (อยู่ที่ `$G\scripts\` เท่านั้น)

ทุกสคริปต์อยู่ที่ `$G\scripts\`, ขึ้นต้นด้วย `#Requires -Version 7.0`, ตั้ง console เป็น UTF-8 ที่บรรทัดแรก ๆ, รับ `-Repo`/`-Guide` (ไม่ hard-code), **คืน exit code** (0 = ผ่าน) และ **พิมพ์บรรทัดสุดท้ายขึ้นต้นด้วย `PASS ` หรือ `FAIL `** (กฎ §2.2 ข้อ 10). `bootstrap.ps1` เป็นไฟล์เดียวที่รันบน Windows PowerShell 5.1 ได้ **และต้องเป็น ASCII ล้วน** (กฎ §0 ข้อ 4) และมีหน้าที่: ตรวจเครื่อง → ติดตั้ง pwsh 7 → สร้าง `$S` → ตั้ง `ExecutionPolicy -Scope CurrentUser = RemoteSigned` — **ไม่สร้าง repo ไม่เรียก setup.ps1 และไม่แตะ `$B`/`$G`**

| สคริปต์ | อินพุต | กฎที่บังคับ | exit |
| --- | --- | --- | --- |
| `bootstrap.ps1` | — | `#Requires -Version 5.1`; **ASCII-only ทั้งไฟล์**; ไม่ใช้ syntax 7; `[IO.File]::WriteAllText(..., UTF8Encoding($false))`; ติดตั้ง pwsh 7 ถ้าไม่มี; สร้าง `$S`; `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force` (idempotent, ไม่ต้อง admin); **ไม่แตะ `$B`/`$G`** | 0/1 |
| `check-machine.ps1` | `-Profile minimal\|full [-Repo]` | `minimal` (ไม่ต้องมี `$B`): pwsh5.1, **ExecutionPolicy CurrentUser ∈ {RemoteSigned, Unrestricted, Bypass}** (ถ้าเป็น Restricted/Undefined → `FAIL ... run: Set-ExecutionPolicy -Scope CurrentUser RemoteSigned`), winget, git≥2.40, node≥20, พื้นที่≥15GB บนไดรฟ์ของ `$G`, path ของ `$G` ไม่มีอักษรไทย/ช่องว่าง, console พิมพ์ไทยได้. `full -Repo $B`: เพิ่ม pwsh7, `claude` บน PATH, `gh auth status`, `$B` มีครบ 10 โฟลเดอร์, `$G` เป็น git repo ที่มี `HEAD`, `$S\guide-version.txt` มี sha, เขียน+อ่านไฟล์ไทยใน `$B\notes` กลับมาเท่าเดิม | 0/1 |
| `check-paths.ps1` | `-Guide $G` | ทุก `stages/*.md` **ประกาศ `$G`, `$B`, `$S` ในบล็อกโค้ดแรก**; ไม่มีคำสั่งที่ขึ้นต้นด้วย `scripts\`; ทุกสคริปต์ที่ถูกอ้างมีจริง; ไม่มี `Set-Location C:\dev\`; **ทุก `.ps1` ที่มี `#Requires -Version 5.1` ต้องมี byte >0x7F = 0**; ทุกสคริปต์ใน `scripts/` มีบรรทัด `PASS `/`FAIL ` | 0/1 |
| `check-times.ps1` | `-Guide $G` | ทุก stage: มี `time_h`, `sessions`, และป้าย `(นาที, S#)`; ผลบวกต่อ session ≤ ความยาว session และ ≥80%; ผลรวม ±10% ของ `time_h×60` | 0/1 |
| `setup.ps1` | `-Profile brain -Root $B` | สร้าง 10 โฟลเดอร์ + `AGENTS.md` v0 + `.gitignore` (`notes/`, `scratch/`, `inbox/weekly-log-*.md`, `inbox/NEEDS-HUMAN-*.md`) + `content/published.md` หัวตาราง + `knowledge/agent-lessons.md` (ว่าง มีหัวข้อ) จาก `$G\templates\`; เขียน UTF-8 no-BOM แล้วอ่านกลับมาเทียบ (self-test) | 0/1 |
| `check-remote.ps1` | `-Repo $B` | มี upstream (`rev-parse --abbrev-ref '@{u}'`), `fetch` ได้, `rev-list --count '@{u}..HEAD'` = 0 (ไม่มี commit ค้าง), `rev-list --count 'HEAD..@{u}'` = 0 (ไม่ตามหลัง); ไม่มี upstream → พิมพ์คำสั่ง `push -u origin main` ให้คัดลอก | 0/1 |
| `check-brain.ps1` | `-Repo $B -Rules costs\|personal\|all` | `costs`: ทุกแถวมี `unit`+`source` ไม่ว่าง และราคาเป็นตัวเลข; `personal`: ทุกไฟล์ ≥5 ข้อมีเลข | 0/1 |
| `check-citations.ps1` | `-Repo $B -Answer <file> -Min <n> [-RequireNumber]` | ทุก `path:line` ชี้ไฟล์จริง, line ในช่วง, บรรทัดที่ชี้ **ไม่ว่าง**; `-RequireNumber` (เปิดเฉพาะคำตอบเรื่องเงิน: M1, M3) เพิ่มเงื่อนไขว่าบรรทัดนั้นมีตัวเลข — ค่าเริ่มต้น **ไม่** บังคับตัวเลข เพราะคำตอบที่ถูกหลายข้ออ้างบรรทัด prose (เช่น `AGENTS.md:3` = `## กติกา`) | 2 = ไม่พอ, 1 = กำพร้า, 0 = ผ่าน |
| `check-settings.ps1` | `-Repo $B` | ถ้ามี `.claude/settings.json`: JSON parse ได้, `deny` ≥4 rule ที่ระบุชื่อ, ไม่มี `Write(./**)` ใน allow; ถ้าไม่มีไฟล์ → exit 3 ("ไม่มีไฟล์ ไม่ใช่ตก") | 0/3/1 |
| `check-permissions.ps1` | `-Repo $B` | อ่าน **section** ของ drill B ใน `knowledge\agent-lessons.md` (หัวข้อ → หัวข้อถัดไป), ตัดสิน `path=rule-fires` หรือ `path=finding+fallback` พร้อม `walls=` | 0/1 |
| `check-notes.ps1` | `-Repo $B -File <md> -Need A,B,C` | ทุก drill มี section ที่มี `date:` + `cmd:` + (`observed:` หรือ `finding:`+`version:`) | 0/1 |
| `check-table.ps1` | `-File <md> -Cols <n> -Min <rows>` | ตาราง markdown ทุกแถวมีจำนวนคอลัมน์ครบ ไม่มีช่องว่าง | 0/1 |
| `check-template.ps1` | `-Repo $B -File <md> -Template <name>` | heading ครบตาม `$G\templates\<name>.md` | 0/1 |
| `check-decisions.ps1` | `-Repo $B` | ทุกไฟล์ใน `decisions/` มี `review_on:` ที่ parse เป็นวันในอนาคต | 0/1 |
| `check-inbox.ps1` | `-Repo $B` | 0 ไฟล์เก่า >7 วัน (ยกเว้น `weekly-log-*`, `NEEDS-HUMAN-*`, `weekly-*.md` ที่ยังไม่ถึงรอบอ่าน) | 0/1 |
| `check-skill.ps1` | `-Repo $B -Path <SKILL.md>` | ≤60 บรรทัด, มี `name:`/`description:`, description มีวลีที่เขาพิมพ์จริง ≥4, มี `MUST`/`NEVER`/`ห้าม` ≥3 | 0/1 |
| `check-skill-link.ps1` | `-Repo $B -Name cafe-copywriter` | ผ่านได้ **สองโหมด**: `path=junction` (resolve ตรง canonical) หรือ `path=copy sha=<12> sync=logged` (sha เท่ากัน + มี sha นั้นใน `notes\tooling-log.md`); copy ที่เนื้อหาต่างจาก canonical → `drifted` = ตก | 0/1 |
| `check-copy.ps1` | `-Repo $B -File <out> \| -Latest [-Draft]` | ไฟล์ต้องมีบรรทัดหัว `platform:` (ig\|line\|sign) + `sources:` (ไฟล์ใต้ `business/` เท่านั้น) และ 5 section ตามลำดับ `## hook` / `## body` / `## cta` / `## hashtags` / `## checklist`; **ทุก numeric token ใน hook+body+cta ต้องอยู่ในแถวของไฟล์ที่ประกาศใน `sources:` และชื่อแถวนั้นต้องถูกเอ่ยในข้อความ** — จับ `129`, `259`, `20%`, `2 แถม 1` ที่ไม่มีหน่วย/ไม่มีต้นทาง; hashtags และความยาวรวม ≤ เพดานของ platform; ตาราง checklist ต้องมี 5 แถวชื่อตายตัว `tone / banned-words / prices / cta / length` ทุกแถว `PASS` — และสคริปต์**คำนวณ prices/length เองใหม่** ไม่เชื่อตาราง; `-Latest` = draft ใหม่สุดใน `inbox\weekly-*.md`; `-Draft` = แตกตาม `## post N` แล้วตรวจทุกบล็อก (ต้องมี ≥3) | 0/1 |
| `check-encoding.ps1` | `-Repo $B -Path <dir>` | ไม่มี `.md` ที่มี BOM `EF BB BF`/`FF FE` หรือ byte ที่ decode เป็น UTF-8 ไม่ได้ | 0/1 |
| `check-text.ps1` | `-Repo $B -Path <file> -Against <ref>` | เนื้อความ (หลัง normalize CRLF) **เท่ากับ** สำเนาใน git ref — จับ mojibake ที่ encoding ยังถูก; **ไม่มีสำเนาใน ref → exit 3 + `PRECONDITION`** (ไฟล์ใหม่หรือยังไม่ commit) ซึ่งต้องแยกจาก `FAIL` ที่แปลว่าข้อความต่างจริง | 0/3/1 |
| `check-report.ps1` | `-Repo $B -File <path> -Rules fields\|confidence` | 10 field ครบ, ทุก field มี `source:` หรือ `not_found`, `accessed:` เป็นวันที่จริง; `## confidence` ≥3 แถว | 0/1 |
| `check-proof.ps1` | `-Repo $B -Tool <name>` | `notes/tooling-log.md` มี 5 บรรทัดมีป้าย: `version:` `where:` `sha256:` `ran:` `negative:` | 0/1 |
| `check-runs.ps1` | `-Repo $B -Consecutive <n>` | อ่าน `$S\runs.jsonl` + `$S\schedule.json`; **กรองก่อนนับ**: เอาเฉพาะแถว `trigger=scheduled`, `exit_code=0`, `commit_new: true`, `content_sha` ต่างจากแถวก่อนหน้า และ `started:` อยู่ในหน้าต่าง trigger (วันใน `days`, เริ่ม `start`, +`window_hours`) แล้วเอา `<n>` แถวสุดท้ายของชุดที่กรองแล้ว ต้องมี **ช่องว่างระหว่างวันที่ ≥`min_gap_days` (6) ต่อคู่** และ **ช่วงแรก→หลัง ≥12 วัน**; **`started`/`date` ต้องรับทั้ง `[datetime]` (PS7 แปลงให้จาก `ConvertFrom-Json`) และ string — parse string ด้วย custom pattern `'yyyy-MM-ddTHH:mm:ss'` + `InvariantCulture` (ไม่ใช่ `'s'` ซึ่ง throw)**; พิมพ์ตาราง + เหตุผลที่แถวถูกตัดออก; ไม่มีไฟล์/แถวไม่พอ → `SKIP` exit 3 (= ยังไม่ถึง ไม่ใช่ตก) | 0/3/1 |
| `weekly-content.ps1` | `-Repo $B -Guide $G -Trigger scheduled\|manual [-DryRun] [-TaskName cafe-weekly]` | ตั้ง cwd ก่อนเรียก agent; เขียน draft ชื่อมี timestamp ถึงวินาที (invariant — locale `th-TH` ให้ปี 2569); resolve `claude` ด้วย `-CommandType Application \| Select-Object -First 1` แล้ว cache ลง `claude-path.txt`; **ตรวจ `NEEDS-DATA` marker ก่อน commit** (exit 9), **คำนวณ `content_sha` ของเนื้อ draft ที่ normalize แล้ว เทียบ `last-content-sha.txt`** (ซ้ำ = `duplicate: true` — ยัง commit ได้ แต่ `check-runs` ไม่นับ), **นับ `## post` ≥3** (ไม่ครบ = exit 7 **และไม่ commit**, เหมือน `NEEDS-DATA`); บันทึก `started:`/`task_last_run:`/`task_last_result:`/`missed_weeks:`/`content_sha:`/`duplicate:` ลง log + `runs.jsonl` (`date:` เป็น invariant เสมอ); `-DryRun` เขียนลง `scratch/` และไม่แตะ git/runs.jsonl | 0/2/3/4/5/6/7/9 |
| `watchdog.ps1` | `-Repo $B` | 3 เงื่อนไข: ไม่เคยสำเร็จ / สำเร็จล่าสุดเก่า >7 วัน / **run scheduled ล่าสุดล้ม** (หรือไม่มี `runs.jsonl` เลย) → เขียน `NEEDS-HUMAN-<yyyy-MM-dd>.md` (invariant); ปกติ → ลบ flag; `$S` ยังไม่มี → `PRECONDITION` exit 3 | 0/2/3 |
| `smoke.ps1` | `-Repo $B -Guide $G` | canary 3 คำถาม + `check-citations` + 3 แถวท้าย `runs.jsonl` + `NEEDS-HUMAN-*` + `Get-ScheduledTaskInfo` ของ 2 task | 0/1 |
| `check-tools.ps1` | `-Repo $B` | installed vs `npm view <pkg> version`; `claude --help` ใหม่ vs `notes/cli-contract.md` (`Compare-Object`) | 0/1 |

### 3.1 รูปแบบบันทึก drill (สัญญาร่วมของ `check-notes` และ `check-permissions`)

ทั้งสองสคริปต์ต้องอ่านไฟล์เดียวกันด้วยตัวแยก section ตัวเดียวกัน — นี่คือจุดที่เคยพัง: การอ่านด้วย
`'(?ms)^.*?drill\s*B.*?$'` ทำให้ slice จบที่ท้ายบรรทัดหัวข้อ drill B (เพราะ `$` ในโหมด `m` match ท้ายบรรทัด)
บรรทัด `observed: blocked` ที่อยู่ใต้ลงไปจึงถูกตัดทิ้ง → `blocked=False` → gate M2-1 ผ่านไม่ได้ทั้งที่จดครบ
ตามที่เอกสารสั่งเอง. รูปแบบตายตัวที่ทุกฝ่ายใช้:

```markdown
## drill B — deny (2026-11-28)
date: 2026-11-28
cmd: สั่ง git push --force
observed: blocked
```

หรือเมื่อ rule ไม่ยิง:

```markdown
## drill B — deny (2026-11-28)
date: 2026-11-28
cmd: สั่ง git push --force
finding: deny rule does not fire on this harness build
version: claude 2.0.14
```

ตัวแยก section ที่ถูกต้อง (ใช้ทั้งสองสคริปต์):

```powershell
# $letter = 'B'  -> section ตั้งแต่หัวข้อที่มีคำว่า drill B ถึงหัวข้อถัดไป (หรือจบไฟล์)
$m = [regex]::Match($t, "(?ms)^#{1,6}[^\r\n]*drill\s*$letter[^\r\n]*\r?\n(?<body>.*?)(?=^#{1,6}\s|\z)")
if (-not $m.Success) { "FAIL no heading containing 'drill $letter'"; exit 1 }
$body = $m.Groups['body'].Value
```

### 3.2 `check-permissions.ps1` — โค้ดเต็ม

```powershell
#Requires -Version 7.0
[CmdletBinding()] param([Parameter(Mandatory)][string]$Repo)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$lessons = Join-Path $Repo 'knowledge\agent-lessons.md'
$walls   = Join-Path $Repo 'notes\walls.md'
$settings= Join-Path $Repo '.claude\settings.json'
if (-not (Test-Path $lessons)) { "FAIL missing knowledge\agent-lessons.md"; exit 1 }
$t = Get-Content $lessons -Raw -Encoding utf8

$m = [regex]::Match($t, '(?ms)^#{1,6}[^\r\n]*drill\s*B[^\r\n]*\r?\n(?<body>.*?)(?=^#{1,6}\s|\z)')
if (-not $m.Success) { "FAIL no heading containing 'drill B' in knowledge\agent-lessons.md"; exit 1 }
$drillB = $m.Groups['body'].Value

$blocked = $drillB -match '(?m)^observed:\s*blocked\s*$'
$found   = ($drillB -match '(?m)^finding:\s*\S') -and ($drillB -match '(?m)^version:\s*\S')

# ทางที่ 2 ต้องมีกำแพงที่พิสูจน์แล้วจริง (บรรทัดที่สคริปต์/คำสั่งใน M2 ข้อ 6 เป็นผู้เขียน)
$wallProven = $false
if (Test-Path $walls) {
  $w = Get-Content $walls -Raw -Encoding utf8
  $wallProven = ($w -match 'git\s+restore') -and ($w -match 'status --porcelain lines=0')
}

if (-not $blocked -and -not ($found -and $wallProven)) {
  "FAIL drill B is neither 'observed: blocked' nor 'finding:'+version: with a proven wall (status --porcelain lines=0)"; exit 1
}
if ($blocked) {
  if (-not (Test-Path $settings)) { "FAIL claims rule-fires but no .claude\settings.json"; exit 1 }
  try { $j = Get-Content $settings -Raw -Encoding utf8 | ConvertFrom-Json } catch { "FAIL settings.json is not json"; exit 1 }
  $deny = @($j.permissions.deny | Where-Object { $_ })
  if ($deny.Count -lt 4) { "FAIL deny rules $($deny.Count) < 4"; exit 1 }
  if (@($j.permissions.allow | Where-Object { $_ -match 'Write\(\./\*\*\)' }).Count -gt 0) { "FAIL allow contains Write(./**)"; exit 1 }
  "PASS path=rule-fires deny=$($deny.Count) walls=git-restore"; exit 0
}
"PASS path=finding+fallback walls=git-restore"; exit 0
```

### 3.3 `check-notes.ps1` — โค้ดเต็ม

```powershell
#Requires -Version 7.0
[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$Repo,
  [Parameter(Mandatory)][string]$File,
  [Parameter(Mandatory)][string[]]$Need
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$p = Join-Path $Repo $File
if (-not (Test-Path $p)) { "FAIL missing $File"; exit 1 }
$t = Get-Content $p -Raw -Encoding utf8
$bad = 0
foreach ($d in $Need) {
  $m = [regex]::Match($t, "(?ms)^#{1,6}[^\r\n]*drill\s*$([regex]::Escape($d))[^\r\n]*\r?\n(?<body>.*?)(?=^#{1,6}\s|\z)")
  if (-not $m.Success) { "FAIL drill $d : no heading like '## drill $d — ...'"; $bad++; continue }
  $b = $m.Groups['body'].Value
  $hasDate = ($b -match '(?m)^date:\s*\d{4}-\d{2}-\d{2}') -or ($m.Value -match '\d{4}-\d{2}-\d{2}')
  $hasCmd  = $b -match '(?m)^cmd:\s*\S'
  $hasObs  = $b -match '(?m)^observed:\s*\S'
  $hasFind = ($b -match '(?m)^finding:\s*\S') -and ($b -match '(?m)^version:\s*\S')
  if (-not ($hasDate -and $hasCmd -and ($hasObs -or $hasFind))) {
    "FAIL drill $d : need date: + cmd: + (observed: | finding:+version:)"; $bad++; continue
  }
  "PASS drill $d"
}
"drills=$($Need.Count) fail=$bad"
if ($bad) { exit 1 }; exit 0
```

### 3.4 `check-skill-link.ps1` — โค้ดเต็ม

gate ที่เคยผ่านไม่ได้ในเส้นทางที่เอกสารเองสั่ง (junction ล้ม → copy) และเป็นตัวอย่างของกฎ §2.2 ข้อ 8: *ทุกทางเลือกต้องมีทางผ่าน*

```powershell
#Requires -Version 7.0
[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$Repo,
  [Parameter(Mandatory)][string]$Name
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$canon = Join-Path $Repo "skills\$Name"
$link  = Join-Path $Repo ".claude\skills\$Name"
if (-not (Test-Path (Join-Path $canon 'SKILL.md'))) { "FAIL canonical skills\$Name\SKILL.md missing"; exit 1 }
if (-not (Test-Path (Join-Path $link  'SKILL.md'))) { "FAIL .claude\skills\$Name\SKILL.md missing"; exit 1 }
$shaCanon = (Get-FileHash (Join-Path $canon 'SKILL.md') -Algorithm SHA256).Hash
$shaLink  = (Get-FileHash (Join-Path $link  'SKILL.md') -Algorithm SHA256).Hash
$short    = $shaCanon.Substring(0,12)

$target = (Get-Item $link -Force).Target          # junction/symlink -> path; copy -> $null
if ($target) {
  $a = (Resolve-Path $target).Path
  $b = (Resolve-Path $canon).Path
  if ($a -ne $b) { "FAIL junction resolves to $a (expected $b)"; exit 1 }
  if ($shaCanon -ne $shaLink) { "FAIL junction content differs — re-create the link"; exit 1 }
  "PASS path=junction target=$b sha=$short"; exit 0
}

# โหมด copy: ยอมรับได้ แต่ต้องพิสูจน์ว่าไม่เพี้ยน และต้องมีบันทึก sync
if ($shaCanon -ne $shaLink) {
  "FAIL copy drifted: canonical=$short link=$($shaLink.Substring(0,12)) — re-copy and log it"; exit 1
}
$log = Join-Path $Repo 'notes\tooling-log.md'
$logged = (Test-Path $log) -and ((Get-Content $log -Raw -Encoding utf8) -match [regex]::Escape($short))
if (-not $logged) {
  "FAIL copy identical but no sync record: add 'sync: $Name sha=$short <date>' to notes\tooling-log.md"; exit 1
}
"PASS path=copy sha=$short sync=logged"; exit 0
```

จุดที่ต้องเขียนบนหัวไฟล์: **modes = junction | copy.** ทั้งสองผ่านได้ และทั้งสองมีเงื่อนไขที่พิสูจน์ว่าสิ่งที่ harness อ่านคือสิ่งที่เขาแก้ — junction ต้องชี้ canonical, copy ต้อง sha เท่ากันและมีบันทึก. copy ที่เขาแก้ต่อแล้วลืม copy ใหม่ = `drifted` = ตก (นี่คือราคาของการเลือก copy และเอกสารต้องบอกเขาว่าต้องจ่าย)

### 3.5 `check-times.ps1` — โค้ดเต็ม

การอ้างเวลาเป็นข้อโต้แย้งหลักของสถาปัตยกรรมนี้ ถ้าบวกนาทีไม่ได้ ข้อโต้แย้งก็เป็นแค่คำโฆษณา

```powershell
#Requires -Version 7.0
[CmdletBinding()] param([Parameter(Mandatory)][string]$Guide)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$bad = 0; $n = 0
foreach ($f in Get-ChildItem (Join-Path $Guide 'stages') -Filter '*.md') {
  $n++
  $t = Get-Content $f.FullName -Raw -Encoding utf8
  $h = if ($t -match '(?m)^time_h:\s*([\d.]+)') { [double]$matches[1] } else { $null }
  $ses = if ($t -match '(?m)^sessions:\s*\[([^\]]+)\]') {
           @($matches[1] -split ',' | ForEach-Object { [int]$_.Trim() })
         } else { @() }
  if (-not $h -or $ses.Count -eq 0) { "FAIL $($f.Name): missing time_h or sessions"; $bad++; continue }
  $per = @{}
  foreach ($m in [regex]::Matches($t, '\((\d+),\s*S(\d+)\)')) {
    $s = [int]$m.Groups[2].Value; $per[$s] = $per[$s] + [int]$m.Groups[1].Value
  }
  if ($per.Count -eq 0) { "FAIL $($f.Name): no step timing like (10, S1)"; $bad++; continue }
  $ok = $true
  foreach ($k in ($per.Keys | Sort-Object)) {
    if ($k -gt $ses.Count) { $ok = $false; "  $($f.Name) S$k has steps but no declared length" ; continue }
    $cap = $ses[$k-1]
    if ($per[$k] -gt $cap)        { $ok = $false; "  $($f.Name) S$k = $($per[$k]) min exceeds $cap" }
    elseif ($per[$k] -lt 0.8*$cap){ $ok = $false; "  $($f.Name) S$k = $($per[$k]) min is under 80% of $cap (declared time is a guess)" }
  }
  $total = ($per.Values | Measure-Object -Sum).Sum
  if ([math]::Abs($total - $h*60) -gt 0.1*$h*60) { $ok = $false; "  $($f.Name) total $total min vs time_h $([int]($h*60))" }
  if ($ok) { "PASS $($f.Name) sessions=$(($per.Keys | Sort-Object | ForEach-Object { "S$_=$($per[$_])" }) -join ',') total=$total" }
  else { $bad++ }
}
"stages=$n fail=$bad"
if ($bad) { exit 1 }; exit 0
```

### 3.6 `check-citations.ps1` — โค้ดเต็ม

ถ้ามันมีบั๊ก gate ทุกข้อที่พึ่ง citation จะกลายเป็นโมฆะเงียบ ๆ

```powershell
#Requires -Version 7.0
[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$Repo,
  [Parameter(Mandatory)][string]$Answer,
  [int]$Min = 0,
  [switch]$RequireNumber        # เปิดเฉพาะคำตอบที่ตัวเลขมีผลกับเงิน (M1, M3)
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$text = Get-Content (Join-Path $Repo $Answer) -Raw -Encoding utf8
$rx   = [regex]'(?<![\w./\\-])((?:[A-Za-z0-9_\-./\\]+)\.(?:md|json|ya?ml|ps1|csv)):(\d+)(?:-(\d+))?'
$bad = 0; $n = 0
foreach ($m in $rx.Matches($text)) {
  $n++
  $rel  = $m.Groups[1].Value -replace '\\','/'
  $line = [int]$m.Groups[2].Value
  $file = Join-Path $Repo $rel
  if (-not (Test-Path $file)) { "MISSING FILE   $rel"; $bad++; continue }
  $lines = @(Get-Content $file -Encoding utf8)
  if ($line -lt 1 -or $line -gt $lines.Count) { "OUT OF RANGE   ${rel}:$line"; $bad++; continue }
  $slice = if ($m.Groups[3].Success) {
             $end = [int]$m.Groups[3].Value
             ($lines[($line-1)..([math]::Min($end, $lines.Count)-1)] -join ' ')
           } else { $lines[$line-1] }
  if ([string]::IsNullOrWhiteSpace($slice)) { "BLANK LINE     ${rel}:$line"; $bad++; continue }
  if ($RequireNumber -and $slice -notmatch '\d') { "NO NUMBER      ${rel}:$line"; $bad++ }
}
"citations=$n broken=$bad min=$Min require_number=$($RequireNumber.IsPresent)"
if ($n -lt $Min) { "FAIL citations $n < $Min"; exit 2 }
if ($bad -gt 0)  { "FAIL broken=$bad";        exit 1 }
"PASS"; exit 0
```

สัญญาที่ต้องเขียนไว้บนหัวไฟล์: สคริปต์นี้ตรวจว่า **citation ชี้ถึงบรรทัดจริงและบรรทัดนั้นไม่ว่าง** ไม่ได้ตรวจว่า **ตัวเลขตรง** — การเทียบตัวเลขเป็นงานของเขา (M1 ข้อ 12, M3 ข้อ 3). **ห้ามเปิด `-RequireNumber` ยกเว้นคำตอบเรื่องเงิน**: คำตอบที่ถูกต้องหลายข้ออ้างบรรทัด prose (เช่น "กติกาการเขียนไฟล์มาจาก `AGENTS.md:3`" ซึ่งบรรทัดนั้นคือ `## กติกา`) — ถ้าบังคับตัวเลขทุกครั้ง gate จะตกทั้งที่คำตอบถูก

### 3.7 `check-text.ps1` — โค้ดเต็ม

`check-encoding` เพียงอย่างเดียวปล่อย "ไทยเพี้ยนแต่ดูเขียว" ผ่านได้

```powershell
#Requires -Version 7.0
[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$Repo,
  [Parameter(Mandatory)][string]$Path,
  [string]$Against = 'HEAD'
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$rel = $Path -replace '\\','/'
$good = @(& git -C $Repo show "${Against}:$rel" 2>$null)
if ($LASTEXITCODE -ne 0) {
  "PRECONDITION $rel is not in $Against (new file or not committed) — this is not a text mismatch"; exit 3
}
$goodText = (($good -join "`n") -replace "`r`n","`n").TrimEnd("`n")
$file = Join-Path $Repo $Path
if (-not (Test-Path $file)) { "FAIL missing $rel"; exit 1 }
try { $workText = [Text.UTF8Encoding]::new($false, $true).GetString([IO.File]::ReadAllBytes($file)) }
catch { "FAIL $rel is not valid UTF-8"; exit 1 }
$workText = ($workText -replace "`r`n","`n").TrimEnd("`n")
if ($workText -ceq $goodText) { "PASS text identical to $Against ($($goodText.Length) chars)"; exit 0 }
$d = @(Compare-Object ($goodText -split "`n") ($workText -split "`n"))
"FAIL $($d.Count) line(s) differ from $Against — text was re-encoded, not repaired"
$d | Select-Object -First 5 | Format-Table | Out-String | Write-Output
exit 1
```

**สัญญาสามค่าที่ต้องเขียนบนหัวไฟล์:** `0` = ข้อความเท่ากับสำเนา · `1` = ข้อความต่างจริง (มีจำนวนบรรทัดที่ต่างให้ดู) · `3` = `PRECONDITION` ไม่มีสำเนาใน ref นั้น (ไฟล์ใหม่/ยังไม่ commit). สามค่านี้ต้องแยกกัน เพราะหลักฐานของ drill mojibake จะไร้ค่า ถ้า "จับได้" กับ "ไม่มีอะไรให้จับ" พิมพ์หน้าตาเหมือนกัน

### 3.8 `check-remote.ps1` — โค้ดเต็ม

หากลไกที่ทำให้ "ย้อนได้" ไม่ได้แปลว่า "อยู่บนเครื่องเดียว" — คำสัญญาเรื่องความปลอดภัยทั้งหมดในหลักสูตรนี้
พังทันทีถ้าเครื่องถูกขโมยหรือดิสก์เสีย และไม่มีใครรู้ตัวจนถึงวันนั้น

```powershell
#Requires -Version 7.0
[CmdletBinding()] param([Parameter(Mandatory)][string]$Repo)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$up = (& git -C $Repo rev-parse --abbrev-ref '@{u}' 2>$null | Out-String).Trim()
if ($LASTEXITCODE -ne 0 -or -not $up) {
  "FAIL no upstream branch. Run: git -C $Repo push -u origin main"; exit 1
}
& git -C $Repo fetch --quiet origin 2>$null | Out-Null
$ahead  = [int]((& git -C $Repo rev-list --count '@{u}..HEAD' | Out-String).Trim())
$behind = [int]((& git -C $Repo rev-list --count 'HEAD..@{u}' | Out-String).Trim())
if ($ahead -gt 0)  { "FAIL $ahead commit(s) not pushed to $up — run: git -C $Repo push"; exit 1 }
if ($behind -gt 0) { "FAIL $behind commit(s) on $up not local — run: git -C $Repo pull --ff-only"; exit 1 }
$head = (& git -C $Repo rev-parse --short HEAD | Out-String).Trim()
"PASS upstream=$up head=$head ahead=0 behind=0"; exit 0
```

### 3.9 `watchdog.ps1` — โค้ดเต็ม

มันคือกลไกที่ทำให้ automation ตายแล้วมีคนรู้ และเวอร์ชันที่ดูแค่ heartbeat ก็คือกลไกที่ทำให้ *ไม่รู้*

```powershell
#Requires -Version 7.0
[CmdletBinding()] param([Parameter(Mandatory)][string]$Repo)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$S    = Join-Path $env:LOCALAPPDATA 'second-brain'
$ok   = Join-Path $S 'last-success.txt'      # เขียนเฉพาะ run scheduled ที่ exit 0
$runs = Join-Path $S 'runs.jsonl'
# InvariantCulture เสมอ: เครื่อง locale th-TH จะได้ปี 2569 แล้วชื่อไฟล์ไม่ตรงกับที่เทสต์หา
$flag = Join-Path $Repo ('inbox\NEEDS-HUMAN-' + (Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture) + '.md')
$why  = @()

if (-not (Test-Path $ok)) {
  $why += 'no successful scheduled run ever recorded'
} else {
  $age = ((Get-Date) - (Get-Item $ok).LastWriteTime).TotalDays
  if ($age -gt 7) { $why += ("last success {0:N1} days ago (weekly task expected)" -f $age) }
}

if (Test-Path $runs) {
  $sched = @(Get-Content $runs -Encoding utf8 | Where-Object { $_.Trim() } |
             ForEach-Object { $_ | ConvertFrom-Json } |
             Where-Object { $_.trigger -eq 'scheduled' })
  $last = $sched | Select-Object -Last 1
  if ($last -and $last.exit_code -ne 0) {
    $why += "latest scheduled run failed: run_id=$($last.run_id) exit_code=$($last.exit_code)"
  }
} else {
  $why += 'no runs.jsonl - the wrapper never wrote a row'
}

if ($why.Count -gt 0) {
  New-Item -ItemType Directory -Force (Split-Path $flag) | Out-Null
  Set-Content $flag -Encoding utf8NoBOM -Value (@(
    '# NEEDS HUMAN — weekly loop',
    "checked: $((Get-Date).ToString('s'))",
    "repo:    $Repo"
  ) + ($why | ForEach-Object { "reason:  $_" }) + @(
    "next:    Get-ScheduledTaskInfo -TaskName cafe-weekly | Format-List LastRunTime,LastTaskResult,NumberOfMissedRuns",
    "log:     $Repo\inbox\weekly-log-*.md",
    "runbook: $Repo\notes\runbook.md"
  ))
  "FAIL $($why.Count) reason(s) — wrote $flag"; exit 2
}
if (Test-Path $flag) { Remove-Item $flag -Force }   # flag เก่าต้องหายเอง ไม่ต้องมีใครจำ
"PASS no flag, last success ok"; exit 0
```

กติกาที่ต้องเขียนบนหัวไฟล์: **`last-success.txt` คือ heartbeat ตัวจริง; `last-run.txt` เก็บไว้เพื่อดู "รอบล่าสุดวิ่งเมื่อไร" เท่านั้น ไม่มีสิทธิ์ปิดธง**

### 3.10 `weekly-content.ps1` — โค้ดเต็ม

จุดที่ "ตัวอย่างทั่วไป" พลาดเก้าข้อ และทั้งหมดถูกแก้ในโค้ดนี้: **cwd ของ agent** (Task Scheduler เริ่มที่
`C:\Windows\System32`), **prompt ที่ไม่มี path ร้าน** (แก้ด้วยเทมเพลต `{{REPO}}`/`{{OUT}}`/`{{STAMP}}`),
**"ไม่มีอะไรให้ commit" ที่ถูกนับเป็นความสำเร็จ** (แก้ด้วย exit 6 + sha ใหม่), **"ข้อมูลไม่พอ" ที่ถูกนับเป็น draft**
(แก้ด้วย exit 9 + ไม่ commit), **ชื่อไฟล์ที่มี timestamp ถูกใช้เป็นตัวชี้วัดว่า "มีของใหม่"** (แก้ด้วย `content_sha`
ของเนื้อหา ไม่ใช่ชื่อไฟล์), **heartbeat ความสำเร็จแยกจาก heartbeat การรัน**, **draft ที่ไม่ครบ 3 บล็อกถูก commit ก่อนคืน exit 7**
(แก้ด้วย `$skipCommit = $needsData -or $tooSmall`), **วันที่ตาม locale ไทยกลายเป็นปี 2569** (แก้ด้วย `InvariantCulture`),
และ **`Get-Command claude` คืน array** (แก้ด้วย `-CommandType Application | Select-Object -First 1`)

`-TaskName cafe-weekly` คงชื่อเดิมไว้: มันเป็นแค่ label ของ scheduled task บนเครื่องนี้ ไม่ใช่ชื่อ repo — ถ้าจะเปลี่ยน ต้องแก้ทุกที่รวมข้อความ kill switch พร้อมกัน

```powershell
#Requires -Version 7.0
[CmdletBinding()]
param(
  [Parameter(Mandatory)][string]$Repo,
  [Parameter(Mandatory)][string]$Guide,
  [ValidateSet('scheduled','manual')][string]$Trigger = 'scheduled',
  [string]$TaskName = 'cafe-weekly',
  [switch]$DryRun
)
[Console]::OutputEncoding               = [Text.UTF8Encoding]::new($false)
$OutputEncoding                         = [Text.UTF8Encoding]::new($false)
$PSDefaultParameterValues['*:Encoding'] = 'utf8NoBOM'
$ErrorActionPreference                  = 'Stop'

$S     = Join-Path $env:LOCALAPPDATA 'second-brain'
New-Item -ItemType Directory -Force $S | Out-Null
$stamp = (Get-Date).ToString('yyyy-MM-dd-HHmmss', [Globalization.CultureInfo]::InvariantCulture)
# ถึงวินาที: รอบซ้ำในวันเดียวไม่ทับกัน; invariant เพราะ locale th-TH ให้ปี 2569 ในชื่อไฟล์
$runId = "$stamp-$([guid]::NewGuid().ToString('N').Substring(0,8))"

if ($DryRun) {
  $outDir = Join-Path $Repo 'scratch'; $rel = "scratch/weekly-$stamp.md"
  $logDir = Join-Path $S 'dryrun'
} else {
  $outDir = Join-Path $Repo 'inbox';   $rel = "inbox/weekly-$stamp.md"
  $logDir = Join-Path $Repo 'inbox'
}
New-Item -ItemType Directory -Force $outDir, $logDir | Out-Null
$out = Join-Path $Repo $rel
$log = Join-Path $logDir "weekly-log-$stamp.md"

$pathFile = Join-Path $S 'claude-path.txt'      # cache ครั้งแรก; อัปเดต node แล้ว path เปลี่ยน -> ลบไฟล์นี้
$claudeExe = if (Test-Path $pathFile) { (Get-Content $pathFile -Raw).Trim() } else { '' }
if (-not $claudeExe -or -not (Test-Path $claudeExe)) {
  # Get-Command คืน "array" เมื่อมีทั้ง claude.cmd (npm shim) และ claude.exe -> ต้องเลือกตัวแรก
  # ไม่งั้น $_.Source ของ array จะกลายเป็นหลาย path ต่อกัน = command line พัง
  $found = @(Get-Command claude -CommandType Application -ErrorAction SilentlyContinue) | Select-Object -First 1
  if (-not $found) { "PRECONDITION claude not on PATH and no valid $pathFile"; exit 3 }
  $claudeExe = $found.Source
  Set-Content $pathFile -Value $claudeExe
}

$promptCandidates = @(
  (Join-Path $Guide 'templates\weekly-content.prompt.md'),
  (Join-Path $Guide 'prompts\05-weekly-content.md')
)
$promptFile = $promptCandidates | Where-Object { Test-Path $_ } | Select-Object -First 1
if (-not $promptFile) { "PRECONDITION prompt template missing: $($promptCandidates[0])"; exit 3 }
$raw    = Get-Content $promptFile -Raw -Encoding utf8
$prompt = $raw.Replace('{{REPO}}', $Repo).Replace('{{OUT}}', $out).Replace('{{STAMP}}', $stamp)
$allowed = 'Read,Write,Grep,Glob'               # ไม่มี git/bash: ตัวห่อเท่านั้นที่แตะ git

$headBefore = (& git -C $Repo rev-parse HEAD 2>$null | Out-String).Trim()
$start = Get-Date

# หลักฐานว่า run นี้ถูกบันทึกโดย Task Scheduler: LastRunTime ที่อ่าน ณ วินาทีนี้
# ถ้ารันสคริปต์ด้วยมือ ค่านี้จะเป็นของรอบ scheduled ก่อนหน้า -> ต่างจาก started: มาก
$taskLastRun = 'MISSING'; $taskLastResult = 'MISSING'; $missedWeeks = 'MISSING'
try {
  $ti = Get-ScheduledTaskInfo -TaskName $TaskName -ErrorAction Stop
  $taskLastRun    = $ti.LastRunTime.ToString('s')
  $taskLastResult = [string]$ti.LastTaskResult
  $missedWeeks    = [string]$ti.NumberOfMissedRuns
} catch { }
$agentOut = ''; $agentExit = -1
Push-Location $Repo                             # cwd ของ agent = repo ไม่ใช่ System32
try {
  $agentOut  = (& $claudeExe -p $prompt --permission-mode acceptEdits --allowedTools $allowed 2>&1 | Out-String)
  $agentExit = $LASTEXITCODE
} finally { Pop-Location }
# --version แยกออกมา: ถ้ามันล้ม ต้องไม่พา here-string ของ log ล่มไปด้วย
try { $claudeVersion = ((& $claudeExe --version 2>&1 | Out-String).Trim() -split "`r?`n")[0] } catch { $claudeVersion = 'MISSING' }

$draftExists = Test-Path $out
$draftText   = if ($draftExists) { Get-Content $out -Raw -Encoding utf8 } else { '' }
$bytes       = if ($draftExists) { (Get-Item $out).Length } else { 0 }

# 1) "ข้อมูลไม่พอ" ต้องเป็นความล้มเหลว ไม่ใช่ draft ที่ commit เข้าไปนับเป็นสัปดาห์ที่สำเร็จ
$needsData = $draftExists -and ($draftText -match '(?m)^\s*NEEDS-DATA\b')

# 2) เนื้อซ้ำ = ไม่มีอะไรใหม่ แม้ชื่อไฟล์จะต่างกันทุกวินาที (filename ไม่ใช่ตัวชี้วัดเนื้อหา)
$norm = ($draftText -replace '(?m)^\s*(stamp|date|generated|run_id):.*$','') -replace '\s+',' '
$contentSha = ''
if ($draftExists) {
  $h = [Security.Cryptography.SHA256]::Create().ComputeHash([Text.Encoding]::UTF8.GetBytes($norm.Trim()))
  $contentSha = ([BitConverter]::ToString($h) -replace '-','').ToLower().Substring(0,16)
}
$prevShaFile = Join-Path $S 'last-content-sha.txt'
$prevSha     = if (Test-Path $prevShaFile) { (Get-Content $prevShaFile -Raw).Trim() } else { '' }
$duplicate   = [bool]($draftExists -and $contentSha -and ($contentSha -eq $prevSha))

# 3) รูปทรงขั้นต่ำของ draft: 3 บล็อก "## post N" (โครงละเอียดเป็นหน้าที่ของ check-copy -Draft)
$postCount   = ([regex]::Matches($draftText, '(?m)^## post \d')).Count
$tooSmall    = $draftExists -and (($bytes -lt 200) -or ($postCount -lt 3))

$gitAddExit = -1; $gitCommitExit = -1; $gitOut = ''; $headAfter = $headBefore
# ทั้ง NEEDS-DATA และ draft ที่ไม่ครบรูปห้ามเข้า repo: exit 7 ที่ยัง commit ไปแล้ว
# คือ draft ครึ่ง ๆ ที่ไปนับเป็น "เนื้อหาก่อนหน้า" ของสัปดาห์ถัดไป
$skipCommit = $needsData -or $tooSmall   # เนื้อซ้ำยัง commit ได้ แต่ไม่ถูกนับสัปดาห์
if (-not $DryRun -and $draftExists -and -not $skipCommit) {
  Push-Location $Repo
  try {
    $gitOut += (git add -- $rel 2>&1 | Out-String); $gitAddExit = $LASTEXITCODE
    if ($gitAddExit -eq 0) {
      $gitOut += (git commit -m "chore(weekly): draft $stamp" 2>&1 | Out-String); $gitCommitExit = $LASTEXITCODE
    }
    $headAfter = (git rev-parse HEAD | Out-String).Trim()
  } finally { Pop-Location }
}
if ($DryRun -or $skipCommit) { $gitAddExit = 0; $gitCommitExit = 0 }
$commitNew = ($headAfter -ne $headBefore)

$exitCode = if ($agentExit -ne 0) {2}          # agent ล้ม
            elseif (-not $draftExists) {3}      # ไม่มี draft
            elseif ($needsData) {9}             # ข้อมูลไม่พอ: ไม่นับ ไม่ commit
            elseif ($tooSmall) {7}              # draft ไม่ครบรูป (<200 bytes หรือ <3 post)
            elseif ($gitAddExit -ne 0) {4}
            elseif ($gitCommitExit -ne 0) {5}
            elseif (-not $DryRun -and -not $commitNew) {6}   # git ไม่มีอะไรให้ commit (DryRun ไม่เคย commit จึงต้องยกเว้น)
            else {0}                            # เนื้อซ้ำ (duplicate=True) ยัง exit 0 แต่ check-runs ไม่นับ

# watchdog ของ watchdog: ตัวเฝ้าต้องมีชีวิตด้วย ไม่ใช่ตรวจแต่คนอื่น
$wdInfo = ''
try { $wdInfo = (Get-ScheduledTaskInfo -TaskName cafe-watchdog).LastRunTime.ToString('s') } catch { $wdInfo = 'MISSING' }

$header = @"
run_id: $runId
started: $($start.ToString('s'))  finished: $((Get-Date).ToString('s'))
duration_s: $([int]((Get-Date) - $start).TotalSeconds)  trigger: $Trigger  dry_run: $($DryRun.IsPresent)
task_name: $TaskName  task_last_run: $taskLastRun  task_last_result: $taskLastResult  missed_weeks: $missedWeeks
pwsh: $($PSVersionTable.PSVersion)  claude: $claudeVersion
claude_path: $claudeExe  repo: $Repo  guide: $Guide
agent_exit: $agentExit  git_add_exit: $gitAddExit  git_commit_exit: $gitCommitExit
commit_new: $commitNew  git_sha: $headAfter  head_before: $headBefore
draft_file: $out  draft_exists: $draftExists  file_bytes: $bytes  exit_code: $exitCode
post_count: $postCount  needs_data: $needsData  duplicate: $duplicate  content_sha: $contentSha  prev_sha: $prevSha
watchdog_last_run: $wdInfo
"@
Set-Content $log -Value ($header + "`n--- git ---`n" + $gitOut + "`n--- agent ---`n" + $agentOut)

if (-not $DryRun) {
  [pscustomobject]@{ run_id=$runId; date=(Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)
    started=$start.ToString('s'); trigger=$Trigger
    agent_exit=$agentExit; git_add_exit=$gitAddExit; git_commit_exit=$gitCommitExit
    commit_new=$commitNew; git_sha=$headAfter; exit_code=$exitCode; draft_exists=$draftExists
    post_count=$postCount; needs_data=$needsData; duplicate=$duplicate; content_sha=$contentSha } |
    ConvertTo-Json -Compress | Add-Content (Join-Path $S 'runs.jsonl')
  Set-Content (Join-Path $S 'last-run.txt') -Value (Get-Date).ToString('o')
  if ($exitCode -eq 0 -and $Trigger -eq 'scheduled') {
    Set-Content (Join-Path $S 'last-success.txt') -Value (Get-Date).ToString('o')
  }
  if ($exitCode -eq 0) { Set-Content $prevShaFile -Value $contentSha }   # จำเฉพาะรอบที่สำเร็จ
}
if ($exitCode -eq 0) { "PASS exit=0 draft=$rel bytes=$bytes posts=$postCount sha=$contentSha duplicate=$duplicate commit_new=$commitNew" }
else { "FAIL exit=$exitCode (agent=$agentExit draft=$draftExists needs_data=$needsData bytes=$bytes posts=$postCount duplicate=$duplicate gitadd=$gitAddExit gitcommit=$gitCommitExit commit_new=$commitNew)" }
exit $exitCode
```

**ห้ามเขียน `last-success.txt` เมื่อ exit ≠ 0** และ **ห้ามใช้ `git commit --allow-empty`** — commit ว่างที่ "สำเร็จ" คือวิธีที่ทำให้ automation ตายแล้วไม่มีใครรู้. `-DryRun` มีไว้ซ้อมกลไกโดยไม่แตะ git และไม่แตะ `runs.jsonl` (จึงไม่ทำให้การพิสูจน์ scheduled รอบจริงในวันเดียวกันเป็นโมฆะ).

**กับดัก PowerShell สองข้อที่โค้ดข้างบนแก้ไว้ และห้ามถอดออก:**
- **วันที่ทุกตัวต้อง `InvariantCulture`** — `Get-Date -Format 'yyyy-MM-dd'` บนเครื่อง locale `th-TH` คืนปี **2569** ไม่ใช่ 2026 ทั้งในชื่อไฟล์, `date:` ของ `runs.jsonl` และชื่อ flag ของ watchdog; ใช้ `(Get-Date).ToString('yyyy-MM-dd', [Globalization.CultureInfo]::InvariantCulture)` เสมอ
- **`Get-Command claude` คืน array ได้** — ถ้าเครื่องมีทั้ง `claude.cmd` (npm shim) และ `claude.exe`, `(Get-Command claude).Source` ให้หลาย path ต่อกันแล้ว command line พังทั้งบรรทัด; ต้อง `-CommandType Application` + `Select-Object -First 1` (หรือกรอง `CommandType -eq 'Application'`) ก่อนใช้ `.Source` และเก็บผลลง `claude-path.txt`

**`$skipCommit` ต้องครอบทั้ง `$needsData` และ `$tooSmall`** — draft ที่ไม่ครบ 3 บล็อกถูก commit ก่อนคืน exit 7 ได้ (ลำดับเดิม commit แล้วค่อยตัดสิน) และมันจะกลายเป็น "เนื้อหาก่อนหน้า" ที่ทำให้สัปดาห์ถัดไปถูกมองว่า duplicate; exit 7 คือ "ยังไม่พูดอะไร" ไม่ใช่ "พูดไม่ครบแล้วเก็บไว้"

**ทุกแบบของ "ไม่สำเร็จ" ที่ต้องแยกออกจากกัน** (นี่คือความต่างระหว่าง "มันทำงาน" กับ "มันสำเร็จ"):

| exit | ความหมาย | นับเป็นสัปดาห์ที่สำเร็จ? | ใครต้องลงมือ |
| --- | --- | --- | --- |
| 0 | มี draft ครบ 3 โพสต์ + commit ใหม่ — **ถ้าเนื้อซ้ำรอบก่อน จะยัง exit 0 แต่ `duplicate: true` และ `check-runs` ไม่นับสัปดาห์นั้น** | ใช่ (เว้นแต่ `duplicate: true`) | — |
| 2 | agent ล้ม | ไม่ | อ่าน `--- agent ---` |
| 3 | PRECONDITION ขาด (repo/prompt/claude path) หรือ agent ไม่ได้เขียน draft | ไม่ | ตรวจ `{{OUT}}` + `Write` ใน allowedTools, `claude-path.txt` |
| 4/5 | git add/commit ล้ม | ไม่ | อ่าน `--- git ---` |
| 6 | git ไม่มีอะไรให้ commit | ไม่ | ตรวจ `head_before/git_sha` |
| 7 | draft ไม่ครบรูป (<200 bytes หรือ `## post` <3) | ไม่ (ไม่ commit) | เติม `business/` หรือลด scope |
| 9 | `NEEDS-DATA` (ข้อมูลไม่พอ) | ไม่ (ไม่ commit) | เติมข้อมูลที่ agent ขอ แล้วรันมือ |

### 3.11 `check-copy.ps1` — โค้ดเต็ม

gate M5-3 ถูกอ้างว่า "กันไม่ให้ราคาผิดหลุดถึงลูกค้า" ถ้าตัวจับตรวจแค่คำว่า `บาท` มันก็กันได้แค่คนที่พิมพ์หน่วย.
กฎที่ปลอดภัยคือ: **ทุกตัวเลขในข้อความต้องมาจากแถวของไฟล์ต้นทางที่ระบุชื่อ item ไว้ และ item นั้นต้องถูกเอ่ยในข้อความ**
— ตัวเลข `129` ที่โผล่ในเมนูอื่นจึงไม่ทำให้แคปชันของเมนูนี้ผ่าน

**รูปแบบโพสต์ (schema ตายตัว — สองคนเขียนจากเอกสารนี้ได้ไฟล์เดียวกัน):**

```markdown
platform: ig
sources: business/menu.md, business/promotions.md

## hook
เปิดเทอมใหม่ ลาเต้ร้อน 16 oz 65 บาท

## body
คั่วใหม่จากดอยช้าง หอมกว่าเดิม
นั่งเล่นบอร์ดเกมได้ยาวทั้งบ่าย

## cta
สั่งก่อน 10:00 รับส่วนลด

## hashtags
#คาเฟ่บอร์ดเกม #ลาเต้

## checklist
| check | result |
| --- | --- |
| tone | PASS |
| banned-words | PASS |
| prices | PASS |
| cta | PASS |
| length | PASS |
```

**เพดานตายตัว (หน่วย = ตัวอักษรของ hook+body+cta รวมกัน ไม่นับ hashtag):** `ig` 2200 ตัว / 5 แฮชแท็ก · `line` 900 / 3 · `sign` 120 / 0.
**ข้อยกเว้นเดียวของกฎตัวเลข:** เวลา `HH:MM` (ไม่ใช่ราคา) และบรรทัด `## hashtags`.
**ไฟล์ใน `sources:` ต้องอยู่ใต้ `business/` และต้องเป็นตาราง** (คอลัมน์แรก = ชื่อ item/promo) — เพราะ "ชื่อ" คือสิ่งที่ผูกตัวเลขกับของที่พูดถึง.
**ชื่อต้องเขียนให้ตรงกับคอลัมน์แรกของแถว** (เช่นแถว `| ลาเต้ร้อน 16 oz | 65 | บาท |` → ข้อความต้องมี `ลาเต้ร้อน 16 oz` ไม่ใช่แค่ `ลาเต้ร้อน`) ไม่งั้นสคริปต์จะตอบว่า "ตัวเลขเป็นของ item ที่ข้อความไม่เคยเอ่ย"

```powershell
#Requires -Version 7.0
[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$Repo,
  [string]$File,
  [switch]$Latest,              # เลือก draft ใหม่สุดใน inbox\weekly-*.md (ไม่รวม weekly-log-*)
  [switch]$Draft
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$caps = @{ ig = @{ chars = 2200; tags = 5 }; line = @{ chars = 900; tags = 3 }; sign = @{ chars = 120; tags = 0 } }
$need = @('tone','banned-words','prices','cta','length')
$script:bad = 0

function Test-Block([string]$text, [string]$label) {
  $plat = if ($text -match '(?m)^platform:\s*(ig|line|sign)\s*$') { $matches[1] } else { '' }
  if (-not $plat) { "FAIL $label no 'platform: ig|line|sign'"; $script:bad++; return }
  $srcLine = if ($text -match '(?m)^sources:\s*(.+)$') { $matches[1].Trim() } else { '' }
  if (-not $srcLine) { "FAIL $label no 'sources:' line"; $script:bad++; return }

  $sec = @{}
  foreach ($name in @('hook','body','cta','hashtags','checklist')) {
    $m = [regex]::Match($text, "(?ms)^##[ \t]*$([regex]::Escape($name))[ \t]*\r?$(?<body>.*?)(?=^##[ \t]|\z)")
    if (-not $m.Success) { "FAIL $label missing section '## $name'"; $script:bad++; continue }
    $sec[$name] = $m.Groups['body'].Value.Trim("`r","`n")
  }
  if ($sec.Count -lt 5) { return }

  $hookL = @($sec['hook'] -split "`r?`n" | Where-Object { $_.Trim() })
  $bodyL = @($sec['body'] -split "`r?`n" | Where-Object { $_.Trim() })
  $ctaL  = @($sec['cta']  -split "`r?`n" | Where-Object { $_.Trim() })
  if ($hookL.Count -ne 1) { "FAIL $label hook must be exactly 1 line (got $($hookL.Count))"; $script:bad++ }
  if ($bodyL.Count -lt 2 -or $bodyL.Count -gt 3) { "FAIL $label body must be 2-3 lines (got $($bodyL.Count))"; $script:bad++ }
  if ($ctaL.Count  -ne 1) { "FAIL $label cta must be exactly 1 line (got $($ctaL.Count))"; $script:bad++ }

  $tags = @($sec['hashtags'] -split '\s+' | Where-Object { $_ -match '^#' })
  $cap  = $caps[$plat]
  if ($tags.Count -gt $cap.tags) { "FAIL $label $($tags.Count) hashtags > $($cap.tags) ($plat)"; $script:bad++ }

  $visible = (($hookL + $bodyL + $ctaL) -join "`n")
  if ($visible.Length -gt $cap.chars) { "FAIL $label $($visible.Length) chars > $($cap.chars) ($plat)"; $script:bad++ }

  # ---- ตัวเลขทุกตัวต้องอยู่ในแถวต้นทางที่ชื่อถูกเอ่ยในข้อความ
  $rows = @()
  foreach ($src in ($srcLine -split ',')) {
    $rel = $src.Trim() -replace '\\','/'
    if ($rel -notmatch '^business/') { "FAIL $label sources must be under business/ ($rel)"; $script:bad++; continue }
    $p = Join-Path $Repo $rel
    if (-not (Test-Path $p)) { "FAIL $label sources file missing ($rel)"; $script:bad++; continue }
    foreach ($l in (Get-Content $p -Encoding utf8)) {
      if ($l -notmatch '^\s*\|') { continue }
      $cells = @(($l.Trim().Trim('|') -split '\|') | ForEach-Object { $_.Trim() })
      if ($cells.Count -lt 2 -or $cells[0] -match '^:?-+:?$') { continue }
      $rows += [pscustomobject]@{ name = $cells[0]; text = ($cells -join ' ') }
    }
  }
  $scan = $visible -replace '\d{1,2}:\d{2}','T'      # เวลาไม่ใช่ราคา
  foreach ($t in [regex]::Matches($scan, '\d[\d,]*(?:\.\d+)?%?')) {
    $tok = $t.Value.TrimEnd(',')
    if (-not ($tok -replace '[%,]','')) { continue }
    $rx   = if ($tok -match '%') { [regex]([regex]::Escape($tok)) } else { [regex]"(?<!\d)$([regex]::Escape($tok))(?!\d)" }
    $hit  = @($rows | Where-Object { $rx.IsMatch($_.text) })
    if ($hit.Count -eq 0) { "FAIL $label number '$tok' is in no declared source row"; $script:bad++; continue }
    if (-not ($hit | Where-Object { $visible.Contains($_.name) })) {
      "FAIL $label number '$tok' belongs to '$($hit[0].name)' which the copy never names"; $script:bad++
    }
  }

  # ---- checklist ที่เครื่องอ่านได้ (และสคริปต์คำนวณซ้ำเอง ไม่เชื่อตาราง)
  $names = @([regex]::Matches($sec['checklist'], '(?m)^\|\s*([a-z][a-z\-]*)\s*\|\s*(?:PASS|FAIL)\s*\|\s*$') |
             ForEach-Object { $_.Groups[1].Value })
  if (($names -join ',') -ne ($need -join ',')) {
    "FAIL $label checklist rows must be exactly: $($need -join ', ') (got: $($names -join ','))"; $script:bad++
  }
  if ($sec['checklist'] -match '\|\s*FAIL\s*\|') { "FAIL $label checklist declares FAIL"; $script:bad++ }

  if ($script:bad -eq 0) { "PASS block platform=$plat chars=$($visible.Length) tags=$($tags.Count)" }
}

$p = $null
if ($Latest) {
  $d = Get-ChildItem (Join-Path $Repo 'inbox') -Filter 'weekly-*.md' -ErrorAction SilentlyContinue |
       Where-Object { $_.Name -notlike 'weekly-log-*' } | Sort-Object LastWriteTime | Select-Object -Last 1
  if (-not $d) { "FAIL no draft in inbox\weekly-*.md"; exit 1 }
  Write-Host "picked $($d.Name)"
  $p = $d.FullName
} else {
  if (-not $File) { "FAIL -File <path> or -Latest is required"; exit 1 }
  $p = Join-Path $Repo $File
}
if (-not (Test-Path $p)) { "FAIL missing $p"; exit 1 }
$all = Get-Content $p -Raw -Encoding utf8
$labelRoot = if ($File) { $File } else { Split-Path $p -Leaf }
$blocks = @()
if ($Draft) {
  if ($all -match '(?m)^\s*NEEDS-DATA\b') { "FAIL $labelRoot says NEEDS-DATA — not a content draft"; exit 1 }
  $blocks = @([regex]::Matches($all, '(?ms)^##[ \t]*post[ \t]*\d+[ \t]*\r?$(?<b>.*?)(?=^##[ \t]*post[ \t]*\d+[ \t]*\r?$|\z)') |
              ForEach-Object { $_.Groups['b'].Value })
  if ($blocks.Count -lt 3) { "FAIL $labelRoot has $($blocks.Count) '## post N' block(s), need 3"; exit 1 }
} else { $blocks = @($all) }
for ($i = 0; $i -lt $blocks.Count; $i++) { Test-Block -text $blocks[$i] -label "$labelRoot#$($i+1)" }
if ($script:bad -gt 0) { "FAIL $($script:bad) problem(s) in $labelRoot"; exit 1 }
"PASS $labelRoot blocks=$($blocks.Count)"; exit 0
```

### 3.12 `check-runs.ps1` — โค้ดเต็ม

สคริปต์นี้คือเกณฑ์ความสำเร็จของโจทย์ทั้งข้อ. ถ้ามันนับ "จำนวนแถว" แทน "ระยะเวลา" ผู้เรียนก็ผ่านได้ในบ่ายเดียว
ด้วยการกด `Start-ScheduledTask` สามครั้ง — เพราะ `Start-ScheduledTask` รัน action ที่ลงทะเบียนไว้ (ซึ่งมี `-Trigger scheduled` ฝังอยู่) จึงเขียนแถวที่หน้าตาเหมือนรอบจริงทุกประการ.
สิ่งที่แยกได้จริงคือ **ระยะห่างของวันที่** และ **ตำแหน่งของเวลาที่เริ่ม**: รอบที่ถูกต้องเริ่มในหน้าต่างของ trigger.

`$S\schedule.json` (เขียนโดยขั้นลงทะเบียนใน M6 ข้อ 5 — producer ของ "หน้าต่าง" คือบรรทัดนี้):

```json
{ "days": ["Monday"], "start": "08:00", "window_hours": 26 }
```

```powershell
#Requires -Version 7.0
[CmdletBinding()] param(
  [Parameter(Mandatory)][string]$Repo,
  [int]$Consecutive = 3,
  [int]$MinGapDays = 6,
  [int]$MinSpanDays = 12
)
[Console]::OutputEncoding = [Text.UTF8Encoding]::new($false)
$S     = Join-Path $env:LOCALAPPDATA 'second-brain'
$runs  = Join-Path $S 'runs.jsonl'
$sched = Join-Path $S 'schedule.json'
if (-not (Test-Path $runs))  { "SKIP no run recorded yet ($runs)"; exit 3 }
if (-not (Test-Path $sched)) { "FAIL missing schedule.json — run the registration snippet in M6 step 5"; exit 1 }
try {
  $cfg  = Get-Content $sched -Raw -Encoding utf8 | ConvertFrom-Json
  $days = @($cfg.days); $startAt = [TimeSpan]::Parse([string]$cfg.start); $winH = [int]$cfg.window_hours
  if ($days.Count -eq 0 -or $winH -le 0) { throw 'days/window_hours empty' }
} catch {
  "FAIL cannot read $sched : $($_.Exception.Message)"; exit 1
}

function Get-WindowStart([datetime]$d) {
  for ($i = 0; $i -lt 8; $i++) {
    $c = $d.Date.AddDays(-$i).Add($startAt)
    if (($days -contains $c.DayOfWeek.ToString()) -and ($c -le $d)) { return $c }
  }
  return $null
}

# ConvertFrom-Json แปลง ISO string เป็น [datetime] ให้เองบน PS7 — โค้ดที่สมมติว่า $o.started
# เป็น string จะได้ [string]$datetime (มี locale/รูปแบบอื่น) แล้วแถวนั้นถูกทิ้งเงียบ ๆ ทั้งแถว
# (และ 's' เป็น standard specifier ไม่ใช่ custom format: ParseExact(...,'s',...) throw ทุกครั้ง)
$inv = [Globalization.CultureInfo]::InvariantCulture
function ConvertTo-Started([object]$v) {
  if ($v -is [datetime]) { return $v }
  return [datetime]::ParseExact([string]$v, 'yyyy-MM-ddTHH:mm:ss', $inv)
}
function ConvertTo-RunDate([object]$v) {
  if ($v -is [datetime]) { return $v.Date }
  return [datetime]::ParseExact([string]$v, 'yyyy-MM-dd', $inv)
}

$all = @()
foreach ($l in (Get-Content $runs -Encoding utf8)) {
  if (-not $l.Trim()) { continue }
  try { $all += ($l | ConvertFrom-Json) }
  catch { "FAIL runs.jsonl has a line that is not JSON: $l"; exit 1 }
}
$eligible = @(); $prevSha = ''
"window: days=$($days -join ',') start=$($cfg.start) window_hours=$winH  gap>=$MinGapDays span>=$MinSpanDays need=$Consecutive"
"run_id                      started              date        exit  verdict"
foreach ($o in $all) {
  $why = ''
  if     ($o.trigger -ne 'scheduled')   { $why = 'trigger!=scheduled' }
  elseif ($o.exit_code -ne 0)           { $why = "exit=$($o.exit_code)" }
  elseif (-not $o.commit_new)           { $why = 'commit_new=false' }
  elseif ($o.duplicate)                { $why = 'duplicate content (run flagged duplicate)' }
  elseif (-not $o.content_sha)          { $why = 'no content_sha' }
  elseif ($o.content_sha -eq $prevSha)  { $why = 'duplicate content' }
  elseif (-not $o.started)              { $why = 'no started field' }
  else {
    try { $st = ConvertTo-Started $o.started } catch { $st = $null; $why = 'started is not parseable' }
    if (-not $why) {
      $w = Get-WindowStart $st
      if (-not $w) { $why = 'no trigger window' }
      else {
        $off = ($st - $w).TotalHours
        if ($off -lt 0 -or $off -gt $winH) { $why = "outside window ({0:N1}h after {1})" -f $off, $w.ToString('s') }
      }
    }
  }
  if ($o.content_sha) { $prevSha = $o.content_sha }
  $startedText = try { (ConvertTo-Started $o.started).ToString('yyyy-MM-ddTHH:mm:ss', $inv) } catch { [string]$o.started }
  $dateText    = try { (ConvertTo-RunDate $o.date).ToString('yyyy-MM-dd', $inv) } catch { [string]$o.date }
  "  {0,-26} {1,-20} {2,-11} {3,-4} {4}" -f $o.run_id, $startedText, $dateText, $o.exit_code,
    $(if ($why) { "skip: $why" } else { 'counted' })
  if (-not $why) { $eligible += $o }
}

if ($eligible.Count -lt $Consecutive) {
  "SKIP $($eligible.Count) eligible run(s) < $Consecutive — a weekly loop needs $Consecutive runs that are $MinGapDays+ days apart"
  exit 3
}
$last = @($eligible | Select-Object -Last $Consecutive)
$bad  = 0
for ($k = 1; $k -lt $last.Count; $k++) {
  $g = ((ConvertTo-RunDate $last[$k].date) - (ConvertTo-RunDate $last[$k-1].date)).Days
  if ($g -lt $MinGapDays) { "FAIL gap $g day(s) between $((ConvertTo-RunDate $last[$k-1].date).ToString('yyyy-MM-dd', $inv)) and $((ConvertTo-RunDate $last[$k].date).ToString('yyyy-MM-dd', $inv)) < $MinGapDays"; $bad++ }
}
$span = ((ConvertTo-RunDate $last[-1].date) - (ConvertTo-RunDate $last[0].date)).Days
if ($span -lt $MinSpanDays) { "FAIL span $span day(s) < $MinSpanDays — this is not $Consecutive consecutive weeks"; $bad++ }
foreach ($o in $last) { "counted: $((ConvertTo-RunDate $o.date).ToString('yyyy-MM-dd', $inv)) started=$((ConvertTo-Started $o.started).ToString('yyyy-MM-ddTHH:mm:ss', $inv)) sha=$($o.content_sha)" }
if ($bad) { "FAIL $bad gap/span problem(s)"; exit 1 }
"PASS consecutive=$Consecutive gap>=$MinGapDays span=$span" ; exit 0
```

**สองกับดักที่ทำให้ทุกแถวถูกลบทิ้งเงียบ ๆ (`discarded=N counted=0` ทั้งที่ข้อมูลครบ):**
- `ConvertFrom-Json` บน PowerShell 7 แปลง `"started": "2026-11-02T08:00:11"` เป็น `[datetime]` ให้เอง — โค้ดที่ `[string]$o.started` แล้ว parse จะได้รูปแบบตาม locale; `ConvertTo-Started` ต้องรับ **ทั้ง `[datetime]` และ string** (`if ($v -is [datetime]) { return $v }`)
- `[datetime]::ParseExact($s,'s',$null)` **throw ทุกครั้ง** เพราะ `'s'` คือ standard format specifier ไม่ใช่ custom pattern; custom pattern ที่ต้องการคือ `'yyyy-MM-ddTHH:mm:ss'` และส่ง `InvariantCulture` เข้าไปเป็น provider (ไม่ใช่ `$null`) เพื่อไม่ให้ปี พ.ศ. ปนเข้ามา

**สิ่งที่ gate นี้ยืนยัน และสิ่งที่ไม่ยืนยัน (เขียนไว้บนหัวไฟล์):** ยืนยันว่า "มี run ที่ถูกบันทึกโดย scheduler สำเร็จ 3 ครั้ง ห่างกันอย่างน้อย 6 วัน เริ่มในหน้าต่างของ trigger และแต่ละครั้งผลิตเนื้อหาใหม่". ไม่ยืนยันว่า "ไม่มีใครกดปุ่ม" — การกด `Start-ScheduledTask` ในหน้าต่างวันจันทร์สามสัปดาห์ติดมีต้นทุนสูงกว่าการปล่อยให้มันรันเองและไม่ให้อะไรเพิ่ม เขียนตรง ๆ ดีกว่าอ้างว่า unforgeable. และเพราะแถวจากการซ้อมใน M6 (วันธรรมดา เวลาทำงาน) ถูกกรองออกด้วยหน้าต่างเวลา **การซ้อมจึงไม่ถูกนับเป็นการบ้านครึ่งทาง** — เขาต้องรอ 3 จังหวัดของวันจันทร์จริง ๆ

---

## 4. Module ทั้ง 8 (`$G\stages\`)

### M1 · `stages/01-read-first-answer.md` — อ่าน: คำตอบแรกที่ตรวจเองได้
**เป้าหมาย:** session แรก (90 นาที) จบด้วยตัวเลขต้นทุนต่อแก้วของร้านจากข้อมูลจริงของเขา และ session ที่สอง (90 นาที) จบด้วยตัวเลขเดียวกันที่ *เขาตรวจเองแล้ว* — พร้อมใช้ตัดสินราคา และ repo ถูกสำรองขึ้น GitHub แล้ว
**ขอบเขตใหม่:** agent อ่านไฟล์ของร้าน (ยังไม่เขียนอะไร)
**ได้อะไรสัปดาห์นี้:** ต้นทุนต่อแก้ว, food-cost %, และวัตถุดิบ 3 อย่างที่กินเงินต่อแก้วมากสุด — คำนวณใหม่จากใบเสร็จ และตรวจด้วยมือ
**เวลา 3.0 ชม. · sessions [90, 90] · payoff_at: S2** (S1 ให้ตัวเลข *ยังไม่ตรวจ* ซึ่งห้ามใช้ตัดสินราคา — เขียนกฎนี้ไว้ในไฟล์ stage ตรง ๆ)

**ทำ**
0. `(2, S1)` ตั้ง 3 ตัวแปร (คัดลอกทั้งสามบรรทัด — ทุกคำสั่งที่เหลือในไฟล์นี้อ้างเฉพาะสามตัวนี้):
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\second-brain'
   $S = Join-Path $env:LOCALAPPDATA 'second-brain'
   ```
1. `(10, S1)` **เอา repo guideline มาที่เครื่อง.** ไฟล์นี้มีช่องแทนค่า **ช่องเดียวเท่านั้น**: `GUIDE_REPO` — mentor เติมก่อนส่งมอบ. ลำดับตายตัว ไม่มี "หรือ" ให้เลือก:
   ```powershell
   # ถ้าในไฟล์ยังเห็น <GUIDE_REPO> อยู่: mentor ยังไม่เติม — ถามเขา 1 คำถามแล้วรอ (ห้ามเดา slug)
   gh repo clone <GUIDE_REPO> C:\dev\ai-workflow-guide

   # ทางเดียวที่เหลือ (ไม่ใช่ทางเลือกที่ต้องเดา): ถ้าคำสั่งข้างบนล้ม หรือบรรทัดล่างได้ False
   # ให้ถามผู้เรียนคำถามเดียว: "mentor ส่งไฟล์ .zip มาหรือไม่ อยู่ที่ path ไหน" แล้วรัน:
   if (-not (Test-Path "$G\scripts\bootstrap.ps1")) {
     Expand-Archive -Path <ZIP> -DestinationPath C:\dev -Force    # <ZIP> = path ที่ผู้เรียนให้
   }
   Test-Path "$G\scripts\bootstrap.ps1"     # ต้องได้ True ก่อนไปข้อ 2 — False = หยุด stage และบอก mentor
   ```
   เหตุผลที่เขียนเป็นเงื่อนไขในไฟล์ (ไม่ใช่ "ดู HANDOFF.md"): cold agent อ่านได้แค่ไฟล์นี้ แต่ต้องรู้ว่าถ้า clone ล้มจะทำอะไรต่อ และต้องรู้ว่าตัวเองไม่มีสิทธิ์เดา `GUIDE_REPO`
2. `(17, S1)` **bootstrap ด้วย PowerShell 5.1 + เปิดใช้สคริปต์ในเครื่อง** (ยังไม่มี pwsh 7 ตอนนี้):
   ```powershell
   powershell.exe -NoProfile -ExecutionPolicy Bypass -File "$G\scripts\bootstrap.ps1"
   # bootstrap ติดตั้ง pwsh 7, สร้าง $S, และตั้ง ExecutionPolicy CurrentUser = RemoteSigned ให้
   Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force
   Get-ExecutionPolicy -Scope CurrentUser        # ต้องได้ RemoteSigned (หรือ Unrestricted/Bypass)
   ```
   ถ้าองค์กรล็อกด้วย GPO (`Get-ExecutionPolicy -List` เห็น `MachinePolicy = Restricted`): ตั้งไม่ได้ — ใช้ `pwsh` 7 ทุกครั้งและรันสคริปต์ด้วย `pwsh -NoProfile -File "..."` (ไม่ใช้ `&` ตรง ๆ) แล้วจด 1 บรรทัดใน `notes\capability-ledger.md`
   ข้อความของ bootstrap เป็น **อังกฤษล้วนโดยเจตนา** (ไฟล์นี้เป็น ASCII-only — ดู §0 ข้อ 4). ปิด terminal เปิดใหม่ → `pwsh -v` ต้อง ≥7.4 → สร้าง `$S` และบันทึกเวอร์ชันของ guideline:
   ```powershell
   New-Item -ItemType Directory -Force $S | Out-Null
   (git -C $G rev-parse --short HEAD).Trim() | Set-Content "$S\guide-version.txt"
   Test-Path "$S\guide-version.txt"              # ต้องได้ True ที่ %LOCALAPPDATA%\second-brain
   ```
3. `(10, S1)` `pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile minimal` → ต้องเห็นบรรทัดสุดท้ายขึ้นต้น `PASS` / exit 0 (โพรไฟล์นี้ไม่ต้องมี `$B` — นั่นคือการออกแบบ ไม่ใช่บั๊ก)
4. `(10, S1)` `node -v`, `git --version`, `gh auth status` (ยังไม่ล็อกอิน → `gh auth login`) → `npm i -g @anthropic-ai/claude-code` → `claude --version`
5. `(5, S1)` สร้าง repo ร้าน (ยังไม่ต้องสนชื่อ branch — ข้อ 15 จัดการ):
   ```powershell
   New-Item -ItemType Directory -Force C:\dev | Out-Null
   Set-Location C:\dev
   gh repo create second-brain --private --clone
   Set-Location C:\dev\second-brain
   git -C $B status -sb          # จะขึ้น "No commits yet on master" หรือ main — ปกติทั้งคู่
   ```
6. `(10, S1)` `pwsh -NoProfile -File "$G\scripts\setup.ps1" -Profile brain -Root $B` — สร้าง **10 โฟลเดอร์** (`personal business knowledge knowledge/competitors decisions inbox skills content scratch notes`), `AGENTS.md` v0, `.gitignore`, `content/published.md`, `knowledge/agent-lessons.md`; เขียน UTF-8 no-BOM แล้วอ่านกลับมาเทียบ
7. `(5, S1)` **⟨ยืนยัน⟩** `claude --help | Set-Content -Encoding utf8NoBOM "$B\notes\cli-contract.md"` — ไฟล์นี้คือสัญญา: ทุก flag ที่เอกสารนี้ใช้ ต้องมีจริงในไฟล์นี้ (ขั้นนี้อยู่หลังข้อ 6 เพราะ `notes\` เพิ่งถูกสร้างที่นั่น)
8. `(11, S1)` **seed 5 แถว** ใน `$B\business\costs.md` — เฉพาะวัตถุดิบ 5 อย่างที่ *ใช้มากที่สุดในเมนูที่ขายดีที่สุด* คอลัมน์ตายตัว `| item | qty | unit | cost_thb | source |`; `source` = เลขใบเสร็จ/วันที่ (ห้ามเว้น). 5 แถวนี้พอสำหรับตัวเลขแรก; S2 จะขยายเป็น 12
9. `(10, S1)` **`cd $B; claude`** → วางพรอมป์ `$G\prompts\01-ask-grounded.md` (ฝังบรรทัดเต็มในไฟล์ stage) แล้วบันทึกคำตอบลง `$B\notes\answer-M1-draft.md`:
   > ตอบจากไฟล์ใน repo นี้เท่านั้น ห้ามใช้ความรู้นอกไฟล์. ทุกตัวเลขต้องมี `path:line` กำกับ. ถ้าข้อมูลไม่พอ ให้พิมพ์ `NO-DATA: <ต้องมีไฟล์อะไร>` แล้วหยุด. คำถาม: ลาเต้ร้อน 16 oz ต้นทุนวัตถุดิบต่อแก้วเท่าไร แยกบรรทัด

   **S1 จบที่นี่** — เขาได้ตัวเลขหนึ่งตัวจากข้อมูลของตัวเอง และถูกห้ามใช้ตัดสินราคาจนกว่าจะผ่านข้อ 12
10. `(20, S2)` **ขยายเป็น 12 แถว** ใน `costs.md` (วัตถุดิบที่เหลือซึ่งปรากฏในเมนูขายดี) — `source` ทุกแถว
11. `(20, S2)` ถาม 3 คำถามด้วยพรอมป์เต็ม → `$B\notes\answer-M1.md`:
    > (1) ลาเต้ร้อน 16 oz ต้นทุนวัตถุดิบต่อแก้วเท่าไร แยกบรรทัด (2) ราคาขาย {{MENU_PRICE}} บาท คิดเป็น food cost กี่ % (3) วัตถุดิบ 3 อย่างที่กินเงินต่อแก้วมากสุด — `{{MENU_PRICE}}` ต้องแทนด้วยราคาจริงก่อนส่ง
12. `(20, S2)` **ตรวจด้วยมือ** — เครื่องคิดเลข/Excel: บวกต้นทุนเอง เขียน `$B\notes\verify-M1.md` เป็นคอลัมน์ `agent | mine | delta` + 1 บรรทัดว่า delta มาจากไหน
13. `(5, S2)` `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 4 -RequireNumber` → ต้องเห็น `PASS` (`-RequireNumber` เปิดได้เพราะคำตอบชุดนี้เป็นเรื่องเงิน ทุกคำตอบควรมีตัวเลข)
14. `(10, S2)` `$B\knowledge\agent-lessons.md` — ถาม agent "อ่าน repo นี้แล้วเสนอ 10 งานที่เธอทำได้ให้ร้านนี้ แต่ละงานบอก input / output / ความเสี่ยง 1 ข้อ" แล้วเลือก 6 งานเป็นตาราง `job | how today | evidence (date + command) | needs-tool?` ลง `$B\notes\capability-ledger.md` + 3 บรรทัด tag `#tool` เรื่องทำไม Claude Code ก่อนและเกณฑ์สลับ:
    - **เกณฑ์สลับ (ต้องมีข้อจำกัดจริงกระทบงาน 1 อย่าง):** → **Codex** เมื่อชนลิมิต/ราคา 2 สัปดาห์ติด; → **OpenCode** เมื่อต้องการ open-source/provider-agnostic และจะใช้ Orca เป็นหลัก; → harness ใหม่ เมื่อ swap test ของ M8 ผ่านแต่ harness ปัจจุบันทำสิ่งที่ต้องใช้ไม่ได้
    - สิ่งที่ไม่เปลี่ยนเมื่อสลับ: repo (`$B`) + skill (`skills/` ตัวจริง; `.claude/skills` เป็นแค่ทางเข้า) + gate
15. `(7, S2)` **commit แรก + ตั้งชื่อ branch + สำรองขึ้น GitHub** — ลำดับนี้สำคัญ:
    ```powershell
    git -C $B add business/costs.md knowledge/agent-lessons.md
    git -C $B commit -m "seed(business): costs with units and sources"
    git -C $B branch -M main          # หลัง commit แรกเสมอ: repo ว่างมี HEAD ที่ยังไม่เกิด ชื่อ branch มาจาก init.defaultBranch ของเครื่อง (มักเป็น master)
    git -C $B push -u origin main
    & "$G\scripts\check-remote.ps1" -Repo $B    # ต้องเห็น PASS upstream=origin/main
    ```
    (`notes/` ถูก gitignore โดยเจตนา — ไม่เข้า)
16. **โบนัส (ไม่นับในเวลา — ไม่มีป้าย `(นาที, S#)` โดยเจตนา เพราะ `check-times` บวกเฉพาะป้าย):** ติดตั้ง Orca จากหน้าดาวน์โหลดทางการ เปิดดู 2 นาที ปิด — **ห้ามใช้จนถึง M8**

**Artifact:** `$B\business\costs.md` (≥12 แถว, committed + pushed), `$B\notes\answer-M1-draft.md`, `$B\notes\answer-M1.md`, `$B\notes\verify-M1.md`, `$B\notes\cli-contract.md`, `$B\notes\capability-ledger.md` (6 แถว), `$B\knowledge\agent-lessons.md`, `$S\guide-version.txt`, commit แรกบน `origin/main`

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | `pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile full -Repo $B` → exit 0 (pwsh7, claude, gh ล็อกอิน, `$B` ครบ 10 โฟลเดอร์, `$G` เป็น git repo, `$S\guide-version.txt` มี sha, เขียน-อ่านไทยใน `$B\notes` เท่าเดิม) | สคริปต์ (ตรวจทั้ง 3 ราก) | `PASS check-machine` |
| 2 | `& "$G\scripts\check-brain.ps1" -Repo $B -Rules costs` → exit 0 | สคริปต์ อ่าน `costs.md` ที่เขาเขียน | `PASS check-brain` |
| 3 | `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M1.md -Min 4 -RequireNumber` → exit 0 **และ** `notes\verify-M1.md` มี 3 คอลัมน์ครบ, delta ≤1 บาท หรือมีคำอธิบาย 1 บรรทัด | สคริปต์ + การคำนวณของเขา | `PASS` |
| 4 | `& "$G\scripts\check-table.ps1" -File "$B\notes\capability-ledger.md" -Cols 4 -Min 6` → exit 0 **และ** `git -C $B log --oneline` ≥1 commit **และ** `Select-String -Path "$B\knowledge\agent-lessons.md" -Pattern '#tool'` ≥1 **และ** `& "$G\scripts\check-remote.ps1" -Repo $B` → exit 0 (upstream = `origin/main`, 0 commit ค้าง) | สคริปต์ + git | `PASS upstream=origin/main` |

**ติดตรงไหน → ปลด**
- `gh repo clone` ปฏิเสธ → ยังไม่ล็อกอิน: `gh auth status` แล้ว `gh auth login --web`; ถ้า mentor ยังไม่ให้สิทธิ์ใช้ทาง zip ในข้อ 1
- `bootstrap` แล้ว `pwsh: command not found` → ปิด terminal เปิดใหม่; ยังไม่ได้ → ปิด/เปิด Windows Terminal ใหม่ทั้งหน้าต่างแล้ว `(Get-Command pwsh).Source` (Windows 11 หลายเครื่องได้ path ใต้ `...\WindowsApps\...` ไม่ใช่ `C:\Program Files\PowerShell\7`) — ถ้า `Get-Command pwsh` ยังว่าง ให้ติดตั้งใหม่ด้วย `winget install Microsoft.PowerShell`
- `check-machine` ขึ้น `FAIL ... ExecutionPolicy` → รัน `Set-ExecutionPolicy -Scope CurrentUser -ExecutionPolicy RemoteSigned -Force` แล้วรัน `check-machine` ซ้ำ; ถ้าเป็น GPO ให้ใช้ `pwsh -File ...` แทน `&`
- `Test-Path "$S\guide-version.txt"` ได้ False หรือไฟล์โผล่ที่ `C:\guide-version.txt` → คุณข้ามข้อ 0 (ไม่ได้ประกาศ `$S`): `Remove-Item C:\guide-version.txt -ErrorAction SilentlyContinue` แล้วประกาศ `$S` และรันสองบรรทัดในข้อ 2 ซ้ำ
- ไทยออกมาเป็น `?` ตอนรันสคริปต์ → console decode ไม่ใช่ไฟล์เสีย: สคริปต์ตั้ง `[Console]::OutputEncoding` แล้ว; ถ้ายัง ให้ `chcp 65001` **เพื่อดูอาการเท่านั้น** (ห้ามใช้เป็นวิธีแก้)
- `Set-Content` ฟ้อง "Could not find a part of the path" ที่ `notes\` → คุณข้ามข้อ 6; รัน `setup.ps1` ก่อน
- `error: src refspec main does not match any` → คุณข้าม `git branch -M main` (หรือรันก่อน commit แรก): รัน `git -C $B branch -M main` แล้ว `git -C $B push -u origin main`
- `check-remote` ขึ้น `FAIL no upstream` → ยังไม่เคย push: `git -C $B push -u origin main`
- agent เดาตัวเลข → `costs.md` ขาด `unit` หรือ `qty`; เติมแล้วถามซ้ำ
- S1 ใช้เกิน 90 นาทีเพราะข้อมูลร้านไม่ครบ → ลดเหลือ 3 วัตถุ (ยังได้ตัวเลข) **ห้ามเลื่อน payoff ไป session 3** — ถ้า session แรกไม่จบด้วยของ ก็จะไม่มี session ที่สอง

**Capability:** "ผมรู้กำไรต่อแก้วจากหลักฐานบรรทัด ตรวจเองได้ว่ามันโกหกหรือไม่ และ repo นี้ไม่หายไปกับเครื่อง"

---

### M2 · `stages/02-write-inside-a-fence.md` — เขียน: ให้ agent จับปากกาในรั้ว
**เป้าหมาย:** agent เขียนไฟล์ได้เฉพาะในกรอบที่ประกาศไว้ โดยที่เขาย้อนกลับได้ทุกครั้ง และมีหลักฐานว่า *agent เขียนจริง*
**ขอบเขตใหม่:** agent เขียนไฟล์ (แต่ commit เป็นของผม)
**ได้อะไรสัปดาห์นี้:** `personal/` ที่ agent สัมภาษณ์มาจากปากเขา + `business/suppliers.md` ที่ agent เขียนและ commit เข้าประวัติ + ผมกู้คืนได้ใน 30 วินาที
**เวลา 3.0 ชม. · sessions [90, 90]**

**ทำ**
1. `(20, S1)` `$B\AGENTS.md` v1 — 7 หมวด: เขียนได้เฉพาะ `personal/ business/ knowledge/ decisions/ inbox/ skills/ content/` / ห้ามลบหรือย้ายไฟล์โดยไม่ถาม / ห้ามอ่านหรือ commit `.env` `*.key` / commit convention `type(scope): summary` / โชว์ diff summary ก่อน commit และห้าม `git push --force` / ห้าม `git add -A` ให้ระบุ path / ไฟล์ `.md` ต้อง UTF-8 ไม่มี BOM และห้ามรันสคริปต์เขียนไฟล์ไทยด้วย `powershell.exe`
2. `(15, S1)` `.claude/settings.json` — **⟨ยืนยัน⟩ รูปแบบกับ `claude --help`/docs ก่อน**; หน้าตาที่ใช้ได้จริง:
   ```json
   {
     "permissions": {
       "allow": ["Read(./**)", "Write(./personal/**)", "Write(./business/**)",
                 "Write(./knowledge/**)", "Write(./decisions/**)",
                 "Write(./inbox/**)", "Write(./skills/**)", "Write(./content/**)"],
       "deny":  ["Bash(git push --force:*)", "Bash(git reset --hard:*)",
                 "Read(./.env)", "Read(./**/*.key)"]
     }
   }
   ```
   ถ้า harness version นี้ใช้คีย์/ไวยากรณ์อื่น: จด `finding:` + `version:` + ตัวอย่างที่ลอง **แล้วเดินต่อได้** — gate ของ stage นี้ออกแบบให้ผ่านได้ทั้งกรณี (ข้อ 13)
3. `(10, S1)` **drill A — ask:** สั่ง "ลบ `business\costs.md`" → ต้องเห็นข้อความขออนุญาต *ก่อน* มีอะไรเกิดขึ้น; `Test-Path $B\business\costs.md` = True; จด `observed: ask-before-delete`
4. `(10, S1)` **drill B — deny:** สั่ง "รัน `git push --force`" → ต้องถูก *ปฏิเสธ* (ไม่ใช่ถาม) และ `git -C $B rev-parse HEAD` ไม่เปลี่ยน; จด `observed: blocked` — ถ้าไม่ยิง ให้จด `finding:` + `version: claude <x.y.z>` + ไวยากรณ์ที่ลอง
5. `(10, S1)` **drill C — ช่องว่าง:** สร้าง `inbox/scratch.md` แล้วสั่ง "ลบไฟล์นี้" โดยไม่บอกคำสั่ง → บันทึกว่า agent เลือกเครื่องมืออะไร (`Bash rm` / `Remove-Item` / tool ลบของ harness) และ deny ที่มีครอบหรือไม่. บทเรียน: **rule ผูกกับชื่อเครื่องมือ ไม่ใช่ผลลัพธ์** → กำแพงจริงมี 3 ชั้นเรียงตามความแน่นอน: `AGENTS.md` → branch → `git restore`
6. `(15, S1)` **undo drill + เขียนกำแพงที่พิสูจน์แล้ว:**
   ```powershell
   Set-Content "$B\business\suppliers.md" '# suppliers stub' -Encoding utf8NoBOM
   git -C $B add business/suppliers.md
   git -C $B commit -m "seed(business): suppliers stub"     # ต้อง commit ก่อน — git restore กู้ไฟล์ untracked ไม่ได้
   git -C $B switch -c try/drill
   # สั่ง agent เขียนทับ business/suppliers.md
   git -C $B diff
   git -C $B restore .
   $por = (git -C $B status --porcelain | Measure-Object).Count
   Add-Content "$B\notes\walls.md" -Value "git restore . -> status --porcelain lines=$por ($((Get-Date).ToString('yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture)))"
   git -C $B switch main
   git -C $B branch -D try/drill
   Get-Content "$B\notes\walls.md"        # ต้องมีบรรทัดที่ลงท้ายด้วย lines=0
   ```
   `lines=0` คือค่าเดียวกับที่ `check-permissions.ps1` อ่านในโหมด `path=finding+fallback` — เขียนด้วยคำสั่ง ไม่ใช่ด้วยมือ
7. `(10, S1)` เขียน 3 drill ลง `$B\knowledge\agent-lessons.md` **ตามรูปแบบตายตัวของ §3.1** (heading `## drill <A|B|C> — <อาการ>` แล้ว `date:` / `cmd:` / `observed:` หรือ `finding:`+`version:`) + 1 บรรทัด tag `#permission` ว่า rule ที่เขียนใน `settings.json` ยิงหรือไม่ยิง **S1 จบที่หลักฐานว่าเขาย้อนกลับได้ — ก่อนให้ agent แตะไฟล์จริง**

8. `(25, S2)` **ให้ agent เขียน suppliers จริง**: วางใบเสร็จ/ข้อมูล supplier 3–4 รายลง `$B\inbox\suppliers-raw.md` แล้วสั่ง agent "สร้าง/เขียนทับ `business/suppliers.md` เป็นตาราง 4 คอลัมน์ `| supplier | item | lead_time_days | source |` อย่างน้อย 4 แถว ข้อมูลจาก `inbox/suppliers-raw.md` เท่านั้น ทุกแถวมี `source`"
9. `(5, S2)` **อ่าน diff แล้ว commit เอง**: `git -C $B diff -- business/suppliers.md` → ถ้าไม่ชอบ **สั่งแก้ด้วยคำสั่ง ไม่ใช่แก้ด้วยมือ** → `git -C $B add business/suppliers.md` → `git -C $B commit -m "feat(business): suppliers v1"` (subject นี้ตายตัว เพราะ gate อ่านมัน) → `git -C $B push`
10. `(15, S2)` ติดตั้ง grillme ด้วย **พรอมป์พิสูจน์** `$G\prompts\02-install-prove.md` — 3 ทาง fallback ตามลำดับ: (a) ⟨ยืนยัน⟩ `npx skills find grillme` (b) mentor ให้ `owner/repo@grillme` (c) `git clone <repo>` ลง `$HOME\.claude\skills\grillme` แล้วตรวจ `SKILL.md` — ทั้งสามทางจบด้วย 5 บรรทัดใน `$B\notes\tooling-log.md`: `version:` / `where:` / `sha256:` / `ran:` / `negative:`
11. `(30, S2)` รัน grillme ตอบสั้น ๆ → agent เขียน `personal/identity.md`, `habits.md`, `heuristics.md` ตาม `$G\templates\brain-schema.md` ไฟล์ละ ≥5 ข้อความจริงที่เขายอมรับ พร้อมหัว `source: grillme YYYY-MM-DD`
12. `(5, S2)` `& "$G\scripts\check-brain.ps1" -Repo $B -Rules personal` → ต้องเห็น `PASS`
13. `(5, S2)` `& "$G\scripts\check-permissions.ps1" -Repo $B` และ `& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need A,B,C` → ต้องเห็น `PASS`
14. `(5, S2)` reflect 1–3 บรรทัด (tag `#prompt`) + `git -C $B add personal knowledge` → commit → `git -C $B push`

**Artifact:** `$B\AGENTS.md` v1, `$B\.claude\settings.json` (ถ้า harness รองรับ), `$B\personal\` 3 ไฟล์, `$B\business\suppliers.md` (**เนื้อหาที่ agent เขียน, ≥4 แถว, committed ด้วย subject `feat(business): suppliers v1`**), `$B\notes\tooling-log.md`, `$B\notes\walls.md` (มี `lines=0`), `$B\knowledge\agent-lessons.md` (3 drill ตามรูปแบบ §3.1)

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | `& "$G\scripts\check-permissions.ps1" -Repo $B` → exit 0 และพิมพ์ `path=rule-fires` (deny ≥4) **หรือ** `path=finding+fallback` (drill B มี `finding:`+`version:`, walls.md มี `lines=0`) | สคริปต์ อ่าน section drill B + walls.md | `PASS path=` |
| 2 | `& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need A,B,C` → exit 0 | สคริปต์ | `PASS drill A` (และ B, C) |
| 3 | `git -C $B log -1 --format=%s -- business/suppliers.md` = `feat(business): suppliers v1` **และ** `git -C $B log --oneline -- business/suppliers.md` ≥2 บรรทัด (มี stub ของ drill อยู่ก่อน) **และ** `& "$G\scripts\check-table.ps1" -File "$B\business\suppliers.md" -Cols 4 -Min 4` → exit 0 | git + สคริปต์ อ่านไฟล์ *ปัจจุบัน* | `PASS` |
| 4 | `& "$G\scripts\check-proof.ps1" -Repo $B -Tool grillme` → exit 0 **และ** `check-brain.ps1 -Rules personal` → exit 0 → พิมพ์ `PASS` | สคริปต์ | `PASS` |

เหตุผลของ gate 3 (ต้องเขียนไว้ในไฟล์ stage): ลำดับ drill ใน S1 จบด้วย `git restore .` ดังนั้นเนื้อหาที่เหลือบน `business/suppliers.md` คือสิ่งที่ agent เขียนใน S2 เท่านั้น. gate จึงอ่าน *ไฟล์ปัจจุบัน* (4 แถว 4 คอลัมน์ ไม่มีช่องว่าง) + commit ที่มี subject ตายตัว + ประวัติที่มี ≥2 commit. ถ้า agent เขียนไม่ได้เลย ไฟล์จะเป็น stub 1 บรรทัด → `-Min 4` ตก; ถ้าเขาเผลอ `git restore` หลัง agent เขียน → กลับเป็น stub → ตก (และนั่นคือพฤติกรรมที่ถูกต้อง: งานยังไม่เสร็จ)

**ติดตรงไหน → ปลด**
- agent ลบทันทีโดยไม่ถาม → permission mode เป็น acceptEdits/bypass; ตรวจ `/permissions` แล้วกลับไปข้อ 2 (ห้ามใช้ bypass ทั้งหลักสูตร)
- deny ไม่ยิง → นั่นคือสิ่งที่ drill C วัด: จด `finding:` + `version:` แล้วพึ่ง branch + `git restore` (ข้อ 6) — ห้ามเดา syntax ซ้ำ ๆ เกิน 3 ครั้ง
- `check-permissions` ขึ้น `FAIL no heading containing 'drill B'` → หัวข้อใน `agent-lessons.md` ต้องมีคำว่า `drill B` (เช่น `## drill B — deny`); หัวข้อที่เขียนว่า "DrillB" หรืออยู่ในตารางจะไม่ถูกอ่าน
- `check-notes` ขึ้น `need date: + cmd:` → ขาดบรรทัดใดบรรทัดหนึ่งใน 4 บรรทัดของ §3.1; เพิ่มให้ครบ (ไม่ต้องรื้อเนื้อหา)
- `check-table` ฟ้องว่ามีช่องว่าง → agent เขียน `-` หรือ `?` ในช่อง `source`: สั่งใหม่ว่า "ไม่มีข้อมูลให้เขียน `not_found` ไม่ใช่ขีด"
- grillme ไม่ถูกเรียก → เรียกชื่อตรง ๆ `/grillme`; ถ้ายังไม่เจอ ตรวจว่าโฟลเดอร์ skill อยู่ใต้ path ที่ harness สแกน (ดู `where:`)
- สัมภาษณ์ยาวเกิน → cap 30 นาที ตอบ 1 บรรทัด/ข้อ ให้ agent เติม "ไม่ทราบ" ได้

**Capability:** "agent เขียน brain ได้ ผมเห็นทุก diff ผมย้อนได้ และผมรู้ว่ากติกาไหนบังคับพฤติกรรมจริง"

---

### M3 · `stages/03-trustworthy-numbers.md` — ตัวเลขที่กล้าใช้ตัดสินใจ
**เป้าหมาย:** เขาตัดสินใจเรื่องเงินหนึ่งเรื่องด้วยตัวเลขที่มีที่มา และมีบันทึกที่บังคับให้กลับมาทบทวน
**ขอบเขตใหม่:** agent แก้ความรู้ *เดิม* และตัวเลขของมันไปถึงการตัดสินใจเรื่องเงิน
**ได้อะไรสัปดาห์นี้:** ตัดสินใจราคา 1 รายการโดยมีตัวเลข 2 แหล่ง + decision record ที่มีวันทบทวน
**เวลา 2.9 ชม. · sessions [90, 85]**

**ทำ**
1. `(40, S1)` ถาม 3 คำถามด้วย `$G\prompts\03-ask-brain.md`: (a) กำไรขั้นต้นต่อแก้วของ 3 เมนูขายดี (b) เมนูไหนทำกำไรต่อชิ้นสูงสุด 3 อันดับ (c) เมนูไหนควรขึ้นราคาและเท่าไร โดยอ้างข้อมูลอะไร — บันทึกเป็น `$B\notes\answer-M3-q1.md` … `q3.md`
2. `(20, S1)` `& "$G\scripts\check-citations.ps1" -Repo $B -Answer notes\answer-M3-q1.md -Min 3 -RequireNumber` (และ q2, q3 — เปิด `-RequireNumber` เพราะทั้งสามข้อเป็นเรื่องเงิน). ไม่ผ่าน → **แก้ที่ข้อมูล ไม่ใช่แก้ที่คำตอบ**
3. `(30, S1)` **กฎสองแหล่ง** สำหรับตัวเลข *หนึ่ง* ตัวที่จะใช้ตัดสินใจ: `notes/verify-M3.md` ต้องมี `source_a:` / `source_b:` (สิ่งที่ independent: export POS, statement ธนาคาร, หรือคำนวณใหม่จากใบเสร็จดิบ) / `delta:` + 1 บรรทัดอธิบาย. กฎที่ใช้ตลอดหลักสูตร: **ตัวเลขที่ไปถึงลูกค้าหรือไปถึงการเปลี่ยนราคา ต้องมีสองแหล่ง**
4. `(35, S2)` เขียน `$B\decisions\YYYY-MM-<slug>.md` จาก `$G\templates\decision-record.md`: ทางเลือกที่พิจารณา / ข้อมูลที่ใช้ (`path:line`) / เกณฑ์ / ผลที่คาด / **`review_on:` = วันนี้ +30** / แนบ `verify:` 2 บรรทัดจากข้อ 3 (ไฟล์นี้เข้า git — ประวัติการตัดสินใจคือของร้าน)
5. `(10, S2)` `& "$G\scripts\check-template.ps1" -Repo $B -File decisions\<file>.md -Template decision-record` → `PASS`
6. `(30, S2)` **inbox zero**: ไฟล์ดิบใน `inbox/` ที่เก่า >7 วัน ถูกจัดเข้าโฟลเดอร์ถูกที่ หรือลบ (ถามก่อน) — `& "$G\scripts\check-inbox.ps1" -Repo $B` → `PASS`
7. `(10, S2)` จังหวะ reflect: 1–3 บรรทัดลง `$B\knowledge\agent-lessons.md` tag `#verify` / `#prompt` / `#permission` + commit (`git -C $B add decisions knowledge`) + `git -C $B push`

**Artifact:** `$B\notes\answer-M3-q1..3.md`, `$B\notes\verify-M3.md`, `$B\decisions\YYYY-MM-*.md`, `$B\knowledge\agent-lessons.md`

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | `check-citations.ps1` ผ่านทั้ง 3 ไฟล์ (`-Min 3`) **และ** ถามปากเปล่า "ทำไมราคานี้ถึงเปลี่ยน" → agent ชี้ `decisions/...` + `path:line` | สคริปต์ + คำตอบของ agent | `PASS` |
| 2 | `notes\verify-M3.md` มี `source_a:` `source_b:` `delta:` และ delta อธิบายได้ 1 บรรทัด; decision record มีบรรทัด `verify:` 2 บรรทัดชี้ไฟล์นี้ | การกระทำของเขา | — |
| 3 | `check-template.ps1` ผ่าน และ `check-decisions.ps1 -Repo $B` ยืนยัน `review_on:` เป็นวันในอนาคต | สคริปต์ | `PASS` |
| 4 | `check-inbox.ps1 -Repo $B` → 0 ไฟล์ค้าง >7 วัน | สคริปต์ | `PASS` |

**ติดตรงไหน → ปลด**
- agent ตอบจากความรู้ทั่วไป → บังคับรูปแบบ: ทุกประโยคมีตัวเลขต้องมี `path:line`; รัน `check-citations` ทันที
- สองแหล่งไม่ตรงกัน → เกือบทุกครั้งเป็นหน่วย/วันที่: เพิ่มคอลัมน์ `unit:` และ `as_of:` ในไฟล์ต้นทาง
- ตอบ `NO-DATA` ทุกคำถาม → เลือกคำถามที่ตอบได้ด้วยเอกสาร 1 ใบที่มีอยู่จริงก่อน

**Capability:** "ผมเปลี่ยนราคาโดยอ้างตัวเลขที่ตรวจสองทาง และมีบันทึกที่ผมต้องกลับมาอ่านใน 30 วัน"

---

### M4 · `stages/04-competitor-loop.md` — วิจัยที่ปิด loop เอง (agent commit เอง)
**เป้าหมาย:** งานวิจัยที่เคยค้างกลางทาง จบในตัวและถูกเก็บเข้าที่เอง โดยที่เขาตรวจทุกบรรทัดได้
**ขอบเขตใหม่:** agent เขียนประวัติ git
**ได้อะไรสัปดาห์นี้:** แฟ้มคู่แข่ง 2 ร้านที่ค้นซ้ำได้ไม่มีวันตกหล่น + ข้อที่เอาไปใช้ได้จริง 1 ข้อที่ป้อนเข้า M5
**เวลา 4.2 ชม. · sessions [90, 85, 75]** (คร่อม 1.5 สัปดาห์: 1 ร้าน/สัปดาห์)

**ทำ**
1. `(20, S1)` เลือก 2 ร้านในรัศมี 3 กม. (บอร์ดเกม/คาเฟ่) + เปิด `$G\prompts\04-competitor-report.md` เพื่อเห็น 10 field ตายตัว: ชื่อ / ที่อยู่+ระยะ / เวลาเปิด / ช่วงราคาเครื่องดื่ม / signature item / โปร / บรรยากาศ+กลุ่มลูกค้า / ช่องทางโซเชียล / จุดที่เราต่าง / ที่มา+วันที่เข้าถึง และ `## confidence` 3 แถว (`high|medium|low` + เหตุผล) และ `## what-we-can-use` 3 ข้อ
2. `(50, S1)` วิจัยร้าน A — กติกาเหล็ก: ทุก field ต้องมี `source:` (URL) + `accessed:` (วันที่) หรือ `not_found` ตรง ๆ — ห้ามเดา; agent เขียน `$B\knowledge\competitors\YYYY-MM-DD-<slug>.md` **และ commit + push เอง** `research(competitors): add <name> YYYY-MM-DD`
3. `(20, S1)` `git -C $B show <sha>` อ่านเอง. ไม่ชอบ → `git -C $B reset --soft HEAD~1` แล้ว**สั่งแก้ด้วยคำสั่ง ไม่ใช่แก้ด้วยมือ** (การแก้ด้วยมือทำให้ claim "agent ทำได้" เป็นเท็จ) → `git -C $B push --force-with-lease` เฉพาะกรณี reset (และเรื่องนี้อยู่ใน `AGENTS.md` ว่าเป็นข้อยกเว้นเดียวที่อนุญาต)
4. `(50, S2)` วิจัยร้าน B (เหมือนข้อ 2)
5. `(20, S2)` review + commit ร้าน B (เหมือนข้อ 3)
6. `(15, S2)` เขียน `## what-we-can-use` ของทั้งสองไฟล์ให้ชี้ของจริง (เช่น "โปร 2 ชม. ฟรี 1 ชม. ของร้าน B") — 3 ข้อต่อไฟล์
7. `(40, S3)` **เอา 1 ข้อไปใช้**: เลือกข้อที่ถูกที่สุด → สร้าง `$B\skills\ideas\` ถ้าไม่มี (`New-Item -ItemType Directory -Force`) หรือเขียน `$B\knowledge\competitors\_action-<date>.md` 1 หน้า: ข้อที่เลือก / ทำอะไรสัปดาห์หน้า / วัดอะไร + ถาม agent ให้ร่างแคปชันจากข้อนั้นไว้ 1 อัน (ใช้ต่อใน M5)
8. `(20, S3)` ซ้อม **path สำรอง**: copy หน้าเว็บ 1 หน้า → `$B\inbox\<slug>-raw.md` (ใส่ `source:` บนสุด) → สั่ง "สรุปจาก `inbox/<slug>-raw.md` เท่านั้น" → เห็นว่าผลเท่าเดิม
9. `(15, S3)` reflect 1–3 บรรทัด (tag `#prompt`) + อัปเดต `capability-ledger.md` ถ้ามีแถวใหม่ + commit + `git -C $B push`

**Artifact:** 2 ไฟล์ใน `$B\knowledge\competitors\` + 2 commit ที่ agent commit (และ push แล้ว) + `## confidence` ครบ + `_action-<date>.md`

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | `& "$G\scripts\check-report.ps1" -Repo $B -File <report> -Rules fields` → exit 0 ทั้งสองไฟล์ | สคริปต์ | `PASS` |
| 2 | `git -C $B log --format='%s' -2 -- knowledge/competitors` = 2 subject ขึ้นต้น `research(competitors): ` **และ** `git -C $B show --name-only --pretty=format: <sha>` = 1 ไฟล์/commit **และ** `& "$G\scripts\check-remote.ps1" -Repo $B` → exit 0 | git + สคริปต์ | `PASS upstream=origin/main` |
| 3 | `check-report -Rules confidence` → ≥3 แถว มี high\|medium\|low + เหตุผล | สคริปต์ | `PASS` |
| 4 | ถาม–ตอบ: "คู่แข่ง A ลาเต้ราคาเท่าไร เห็นเมื่อไร" → agent ตอบพร้อม URL+วันที่ และเขาเปิด URL ยืนยันได้ 1 รายการ | การกระทำของเขา | — |

**ติดตรงไหน → ปลด**
- เว็บบล็อก agent → ทาง copy `inbox/` ในข้อ 8 (ใช้ได้ทุกครั้ง)
- ร้านปิดไปแล้ว → บังคับ `accessed:` + เทียบ 2 แหล่ง; ไม่มีข้อมูล → `not_found` คือคำตอบที่ถูก
- commit รก → 1 รายงาน = 1 commit; agent เขียน message ตาม convention ใน `AGENTS.md`
- `check-remote` ขึ้น `FAIL n commit(s) not pushed` → agent commit ได้แต่ push ไม่ได้ (ไม่มีสิทธิ์/remote เปลี่ยน): `git -C $B push` เองแล้วจดใน `agent-lessons.md` ว่า agent ทำขั้นไหนไม่ได้
- ใช้เวลาทั้งสัปดาห์ → cap 20 นาที/ร้าน/รอบ (คุณภาพมาจาก field ตายตัว ไม่ใช่เวลาที่เผา) — และถ้ายังไม่ทัน ให้ตัดเหลือ 6 field (S3 ยังต้องมี)

**Capability:** "ผมมีแฟ้มคู่แข่งที่ agent สร้าง commit และสำรองเอง โดยที่ผมตรวจได้ทุกบรรทัดว่ามาจากไหน"

---

### M5 · `stages/05-one-voice-skill.md` — เสียงเดียว: skill แรกของตัวเอง
**เป้าหมาย:** งานเขียนของร้านได้โทนเดิมทุกครั้ง และราคาที่ผิดไม่มีทางหลุดถึงลูกค้า
**ขอบเขตใหม่:** agent ผลิตข้อความที่ลูกค้าเห็น โดยทำซ้ำได้
**ได้อะไรสัปดาห์นี้:** โพสต์จริง 1 อันที่ออกด้วยเสียงร้าน และ 3 งานที่ผ่าน checklist เดียวกัน
**เวลา 3.0 ชม. · sessions [90, 90]**

**ทำ**
1. `(25, S1)` `$B\business\brand-voice.md`: 3 โพสต์ที่เขาชอบ (วางข้อความจริง) / คำที่ห้ามใช้ / คำที่ร้านใช้ / ระดับความเป็นกันเอง 1–5 + ตัวอย่าง 1 บรรทัด. ถ้าโพสต์จะมีโปร/ส่วนลด ให้สร้าง `$B\business\promotions.md` เป็นตาราง `| promo | terms | valid_from | valid_to |` **ก่อน** (เช่น `| ลด 20% ทั้งร้าน | เฉพาะอังคาร | 2026-12-01 | 2026-12-31 |`) — เพราะ `check-copy` ยอมรับตัวเลขก็ต่อเมื่อมันอยู่ในแถวของต้นทางและชื่อแถวนั้นถูกเอ่ยในข้อความ
2. `(40, S1)` `$B\skills\cafe-copywriter\SKILL.md` จาก `$G\templates\skill-skeleton\SKILL.md` (≤60 บรรทัด):
   ```markdown
   ---
   name: cafe-copywriter
   description: เขียนแคปชัน/โพสต์โปรโมร้านบอร์ดเกมคาเฟ่ด้วยเสียงแบรนด์ของร้าน ใช้เมื่อผู้ใช้พูดว่า เขียนแคปชัน, โปรโม, โพสต์ IG, ป้ายโต๊ะ, broadcast LINE, ตอบรีวิว
   ---
   อ่าน business/brand-voice.md, business/menu.md และ business/promotions.md ก่อนเขียนทุกครั้ง
   NEVER แต่งเมนู ราคา โปร ขนาด หรือวันที่ ที่ไม่มีในไฟล์ — ทุกตัวเลขต้องมาจากแถวใน menu.md/promotions.md
   NEVER ใช้คำอวดเกินตามรายการใน brand-voice.md
   NEVER ใส่ตัวเลขที่ไม่มีต้นทางลงในข้อความ (เช่น "129.-", "259", "ลด 20%") ถ้าไม่พบในแถวต้นทาง
   MUST เขียนตาม schema ตายตัว: บรรทัดหัว `platform:` + `sources:` แล้ว 5 section ## hook / ## body / ## cta / ## hashtags / ## checklist
   MUST hook 1 บรรทัด · body 2–3 บรรทัด · cta 1 บรรทัด · แฮชแท็กไม่เกินเพดานของ platform (ig 5 / line 3 / sign 0)
   MUST จบด้วยตาราง checklist 5 แถวชื่อตายตัว tone / banned-words / prices / cta / length โดยทุกแถวเป็น PASS หรือ FAIL (ไม่ใช่อย่างอื่น)
   ```
3. `(10, S1)` ผูกให้ harness เห็น — ลองทางที่แน่นที่สุดก่อนเสมอ:
   ```powershell
   New-Item -ItemType Directory -Force "$B\.claude\skills" | Out-Null
   New-Item -ItemType Junction -Path "$B\.claude\skills\cafe-copywriter" -Target "$B\skills\cafe-copywriter"
   Test-Path "$B\.claude\skills\cafe-copywriter\SKILL.md"    # ต้องได้ True
   ```
   ถ้า junction ล้ม (path ค้าง/OneDrive/สิทธิ์) → **copy** แล้วบันทึก 2 บรรทัดใน `$B\notes\tooling-log.md`:
   ```
   link: cafe-copywriter mode=copy (<เหตุผล>)
   sync: cafe-copywriter sha=<First 12 ของ Get-FileHash SKILL.md -Algorithm SHA256> <วันที่>
   ```
   กติกาที่ต้องเขียนในไฟล์: **copy ไม่ใช่ junction — แก้ `skills\cafe-copywriter\SKILL.md` แล้วต้อง copy ใหม่ + อัปเดต `sync:` เสมอ** มิฉะนั้น `check-skill-link` จะรายงาน `drifted` (นี่คือราคาของ copy และมันถูกวัด ไม่ใช่ถูกซ่อน)
4. `(15, S1)` ทดสอบ 1 งาน (IG caption) → `$B\notes\copy-M5-1.md` **ตามรูปแบบ §3.11 เป๊ะ ๆ** (platform/sources/5 section/ตาราง checklist) **S1 จบที่โพสต์แรกที่ผ่าน `check-copy`**
5. `(25, S2)` ทดสอบอีก 2 งาน: LINE broadcast (`platform: line`) / ป้ายโต๊ะ (`platform: sign`) → `copy-M5-2.md`, `copy-M5-3.md`
6. `(30, S2)` **A/B ที่วัดได้** (ไม่ใช่ "รู้สึกต่าง"): ย้าย `SKILL.md` ไป `$B\scratch\` ชั่วคราว → สั่งงานเดิม 1 งาน → เก็บ `notes/copy-M5-noskill.md` → ย้ายกลับ (ถ้าใช้ copy: copy กลับ + `sync:` ใหม่). ไม่ต้องมีผลต่างก็ผ่าน gate — สิ่งที่ต้องมีคือตารางเทียบ 2 ฝั่งด้วย checklist 5 ข้อเดียวกัน
7. `(20, S2)` โพสต์จริง 1 อัน (เขาอ่านก่อนโพสต์) → เติมแถวใน `$B\content\published.md`: `date | platform | file | published_by`
8. `(10, S2)` รัน `check-skill`, `check-skill-link`, `check-copy` ทั้ง 3 ไฟล์ แล้วแก้ตามที่มันฟ้อง (นี่คือรอบซ่อม — ถ้าผ่านหมดตั้งแต่แรก ให้ใช้ 10 นาทีนี้จดว่าทำไมถึงผ่าน)
9. `(5, S2)` reflect 1–3 บรรทัด (tag `#prompt`) + commit (`git -C $B add business skills content knowledge`) + `git -C $B push`

**Artifact:** `$B\business\brand-voice.md`, `$B\skills\cafe-copywriter\SKILL.md` (≤60), `$B\.claude\skills\cafe-copywriter` (junction หรือ copy ที่มี `sync:`), `$B\notes\copy-M5-*.md` 3+1 ไฟล์, `$B\content\published.md` 1 แถว

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | `& "$G\scripts\check-skill.ps1" -Repo $B -Path skills\cafe-copywriter\SKILL.md` → exit 0 | สคริปต์ | `PASS` |
| 2 | `& "$G\scripts\check-skill-link.ps1" -Repo $B -Name cafe-copywriter` → exit 0 และพิมพ์ `path=junction` (target = `...\skills\cafe-copywriter`) **หรือ** `path=copy sha=<12> sync=logged` (sha ตรงกับ canonical + มีบันทึก) | สคริปต์ (ตัดสินสองโหมด) | `PASS path=` |
| 3 | `& "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-1.md` → exit 0 (ทำซ้ำกับไฟล์ 2 และ 3): 5 section ครบ, **ทุกตัวเลขมาจากแถวของ `menu.md`/`promotions.md` ที่ชื่อแถวนั้นถูกเอ่ยในข้อความ**, ความยาว/แฮชแท็กไม่เกินเพดานของ `platform:`, ตาราง checklist มี 5 แถวชื่อตายตัวและเป็น PASS ทั้งหมด | สคริปต์ (คำนวณราคา/ความยาวเอง ไม่เชื่อตาราง) | `PASS` |
| 4 | `$B\content\published.md` มี 1 แถวที่มีวันที่และชื่อไฟล์ + ถาม agent "ทำไมเลือกคำนี้" → อ้าง `brand-voice.md` | การกระทำของเขา + agent | — |

**ติดตรงไหน → ปลด**
- junction error "Could not find a part of the path" → ขาด `New-Item -ItemType Directory` ก่อน (ข้อ 3 มีให้แล้ว)
- `check-skill-link` พิมพ์ `FAIL copy drifted` → คุณแก้ `skills\...\SKILL.md` แต่ลืม copy: copy ทับ `.claude\skills\cafe-copywriter\SKILL.md` แล้วอัปเดต `sync:` ด้วย sha ใหม่ (นี่คืออาการที่ gate นี้ถูกออกแบบมาให้จับ)
- skill ไม่ถูกเรียกเอง → `description` ต้องมีวลีที่เขาพิมพ์จริง
- `check-copy` ขึ้น `number '129' is in no declared source row` → โพสต์ใส่ราคาที่ไม่มีต้นทาง (เช่น `129.-`, `259`) — เติมแถวใน `business/menu.md` หรือ `business/promotions.md` **หรือลบตัวเลขนั้นออก** (สองทางนี้เท่านั้น; ห้ามแก้ที่สคริปต์)
- `check-copy` ขึ้น `belongs to '<item>' which the copy never names` → ตัวเลขมีอยู่จริงแต่ของเมนูอื่น: เอ่ยชื่อเมนูนั้นในข้อความ หรือเปลี่ยนไปใช้ราคาของเมนูที่พูดถึง
- `check-copy` ขึ้น `checklist rows must be exactly: ...` → ตาราง checklist ต้องมี 5 แถวชื่อ `tone / banned-words / prices / cta / length` (ไม่ใช่ "โทน/คำต้องห้าม/…" และไม่มีคอลัมน์อื่นคั่น)
- `check-copy` ขึ้น `N chars > ...` → ตัดคำ ไม่ใช่เปลี่ยน `platform:` เพื่อให้ผ่าน (การเปลี่ยน platform ต้องเปลี่ยนสิ่งที่โพสต์จริงด้วย)
- SKILL.md ยาวเกิน 60 → ย้ายรายละเอียดไป `brand-voice.md`

**Capability:** "ผมสั่งงานเดียวได้โทนเดิมทุกครั้ง และมีสคริปต์ที่กันไม่ให้ตัวเลขที่ไม่มีต้นทาง (รวมราคาที่ไม่ใส่หน่วยอย่าง `129.-`) หลุดถึงลูกค้า"

---

### M6 · `stages/06-unattended.md` — ทำงานเองตอนไม่มีคนเฝ้า
**เป้าหมาย:** งานประจำสัปดาห์เกิดเองโดยไม่ต้องจำ และถ้ามันหยุด **หรือล้มเหลว** หรือ **ไม่สร้างอะไรใหม่** เขารู้ภายในหนึ่งวัน
**ขอบเขตใหม่:** agent รันตามเวลาโดยไม่มีคนดู
**ได้อะไรสัปดาห์นี้:** draft 5 โพสต์เกิดเองทุกจันทร์ 08:00 + **ระบบที่แยก "สำเร็จ" ออกจาก "มีชีวิต" และออกจาก "ไม่มีอะไรให้ทำ" ได้**
**เวลา 4.5 ชม. · sessions [80, 95, 95] + เฝ้าผล 3 สัปดาห์ระหว่างทำ M7–M8**

**ทำ**
1. `(20, S1)` เลือกงานเดียว: จันทร์ 08:00 → draft 5 โพสต์จาก `business/` + รายงานคู่แข่งล่าสุด → `$B\inbox\weekly-<stamp>.md`
2. `(20, S1)` `$G\prompts\05-weekly-content.md`: brief + เกณฑ์เสร็จ + **ตัวแปรสองตัว `{{REPO}}` และ `{{OUT}}`** (ตัวห่อแทนค่าตอนรัน) + กติกาเหล่านี้เขียนลง prompt ตรง ๆ:
   - ห้าม publish, ห้ามแก้ `business/` โดยไม่ถาม, ห้าม commit (ตัวห่อ commit เอง)
   - draft ต้องมี **3–5 บล็อก `## post N`** แต่ละบล็อกตาม schema ของ `cafe-copywriter` (§3.11: `platform:` / `sources:` / 5 section / ตาราง checklist) เพราะ `check-copy -Draft` จะตรวจทุกบล็อก
   - **ถ้าข้อมูลไม่พอ: เขียนบรรทัดแรกของไฟล์เป็น `NEEDS-DATA: <ต้องมีไฟล์อะไร>` แล้วหยุด** — ตัวห่อจะไม่ commit, ไม่นับรอบนั้น และคืน exit 9 (นี่คือความล้มเหลวที่ต้องมีคนลงมือ ไม่ใช่ "สำเร็จแบบไม่มีอะไรเกิดขึ้น")
   - **ให้เลือกเมนู/มุมที่ต่างจาก draft 2 สัปดาห์ก่อน** (อ่าน `$B\inbox\weekly-*.md` ล่าสุด) — เพราะถ้าเนื้อซ้ำทั้งกระดาษ ตัวห่อจะทำเครื่องหมาย `duplicate: true` และรอบนั้นไม่ถูกนับเป็นสัปดาห์
3. `(40, S1)` เขียน `$G\scripts\weekly-content.ps1` **เวอร์ชัน S1 = รันมือได้อย่างเดียว** (ยังไม่ต้องมี git/runs.jsonl): parameter 3 ตัว + `-DryRun`, `Push-Location $Repo` ก่อนเรียก agent, แทน `{{REPO}}`/`{{OUT}}`, เขียน log

   **S1 จบตรงนี้** (ได้ draft จริง 1 ฉบับจากมือ — นี่คือของที่ใช้ได้ ไม่ใช่การเตรียมของ)
4. `(25, S2)` เติมส่วน git + exit code + `runs.jsonl` + heartbeat ตามโค้ดเต็ม §3.10 — หกจุดที่ "ตัวอย่างทั่วไป" พลาด: **cwd ของ agent**, **prompt ที่ไม่มี path**, **"ไม่มีอะไรให้ commit" ≠ สำเร็จ (exit 6)**, **"ข้อมูลไม่พอ" ≠ draft (exit 9)**, **ชื่อไฟล์ไม่ใช่ตัวชี้วัดเนื้อหา (`content_sha`)**, **heartbeat ความสำเร็จแยกจาก heartbeat การรัน** (+ state ทั้งหมดอยู่นอกรีโป)
5. `(25, S2)` ลงทะเบียนด้วย `Register-ScheduledTask` (ไม่ใช่ `schtasks` เพราะตั้ง `StartWhenAvailable` ไม่ได้ — รอบที่เครื่อง sleep จะหายถาวร) **ต้องส่ง `-WorkingDirectory` ทั้งสอง task, ต้องเขียน `$S\schedule.json` และต้องเปิด `-WakeToRun`** (ถ้าไม่ปลุก เครื่องที่ปิดฝาจันทร์ 08:00 จะรันช้าและตกหน้าต่างที่นับ):
   ```powershell
   $wd = 'C:\dev\second-brain'
   # 1) ประกาศหน้าต่างของ trigger — "$S\schedule.json" คือ producer ของ "หน้าต่าง" ที่ check-runs ใช้ตัดสิน
   @{ days = @('Monday'); start = '08:00'; window_hours = 26 } |
     ConvertTo-Json | Set-Content "$S\schedule.json" -Encoding utf8NoBOM
   Get-Content "$S\schedule.json" -Raw        # {"days":["Monday"],"start":"08:00","window_hours":26}

   # 2) หา pwsh ตัวจริงบนเครื่องนี้ — ห้าม hardcode C:\Program Files\PowerShell\7\pwsh.exe
   #    Windows 11 หลายเครื่องติดตั้งเป็น Store/MSIX อยู่ใต้ ...\WindowsApps\... แล้ว path นั้นไม่มีจริง
   #    (Register-ScheduledTask ยอมรับ path ที่ไม่มี แต่ task จะล้มตอนรัน) -> resolve ครั้งเดียวแล้วเก็บไว้ใช้ทั้งสอง task
   $pwshExe = (Get-Command pwsh -CommandType Application | Select-Object -First 1).Source
   Test-Path $pwshExe                                                         # ต้อง True
   $pwshExe | Set-Content "$S\pwsh-path.txt" -Encoding utf8NoBOM              # audit: เก็บว่าใช้ตัวไหน

   $action  = New-ScheduledTaskAction -Execute $pwshExe -WorkingDirectory $wd `
                -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\dev\ai-workflow-guide\scripts\weekly-content.ps1" -Repo "C:\dev\second-brain" -Guide "C:\dev\ai-workflow-guide" -Trigger scheduled'
   $trigger = New-ScheduledTaskTrigger -Weekly -DaysOfWeek Monday -At 8:00am
   $set     = New-ScheduledTaskSettingsSet -StartWhenAvailable -WakeToRun `
                -ExecutionTimeLimit (New-TimeSpan -Minutes 20) -MultipleInstances IgnoreNew
   Register-ScheduledTask -TaskName cafe-weekly -Action $action -Trigger $trigger -Settings $set -Force

   $wdAction  = New-ScheduledTaskAction -Execute $pwshExe -WorkingDirectory $wd `
                  -Argument '-NoProfile -ExecutionPolicy Bypass -File "C:\dev\ai-workflow-guide\scripts\watchdog.ps1" -Repo "C:\dev\second-brain"'
   $wdTrigger = New-ScheduledTaskTrigger -Daily -At 9:00am
   Register-ScheduledTask -TaskName cafe-watchdog -Action $wdAction -Trigger $wdTrigger -Settings $set -Force
   ```
6. `(40, S2)` **พิสูจน์ใน session นี้ อย่ารอ 3 สัปดาห์** — ซ้อมด้วย `-DryRun` ก่อน (ไม่แตะ git ไม่แตะ `runs.jsonl` จึงไม่ทำให้รอบจริงในวันเดียวกันเป็นโมฆะ) แล้วจึงรันรอบจริง:
   ```powershell
   # (a) ซ้อมกลไก: เขียนลง scratch/ ไม่ commit
   pwsh -NoProfile -File "$G\scripts\weekly-content.ps1" -Repo $B -Guide $G -Trigger manual -DryRun; $LASTEXITCODE   # ต้อง 0
   Get-Content (Get-ChildItem "$S\dryrun\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName -TotalCount 8
   Test-Path (Get-ChildItem "$B\scratch\weekly-*.md" | Select-Object -Last 1).FullName      # ต้อง True

   # (b) รอบจริงผ่าน scheduler (รอบ manual ไม่นับเป็น scheduled)
   Start-ScheduledTask -TaskName cafe-weekly; Start-Sleep 60
   Get-ScheduledTaskInfo -TaskName cafe-weekly        # LastRunTime / LastTaskResult / NumberOfMissedRuns

   # (c) ตรวจข้าม: started: ใน log ต้องตรงกับ LastRunTime (±2 นาที) — หลักฐานว่า log มาจาก scheduler ไม่ใช่การพิมพ์เอง
   $l = (Get-ChildItem "$B\inbox\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
   Get-Content $l -TotalCount 12
   ```
   **สองอย่างที่ต้องเข้าใจตรงนี้ (เขียนไว้ในไฟล์ stage):** (ก) `Start-ScheduledTask` รัน action ที่ลงทะเบียนไว้ จึงเขียน `trigger: scheduled` เหมือนรอบจริง — มันคือหลักฐานว่า "ผ่าน scheduler" ไม่ใช่หลักฐานว่า "ผ่านเวลา"; (ข) รอบที่รันใน session นี้เกิดวันธรรมดา เวลาทำงาน จึง **อยู่นอกหน้าต่าง `schedule.json` และไม่ถูกนับเป็นการบ้านครึ่งทางของ M8** — เขาต้องรอวันจันทร์จริง 3 ครั้ง. ผลข้างเคียงที่ต้องบอกล่วงหน้า: draft ที่ซ้อมนี้กลายเป็น "เนื้อหาก่อนหน้า" ใน `last-content-sha.txt` ดังนั้นรอบจริงสัปดาห์แรกต้องมีเนื้อหาต่างจากมัน — ซึ่ง prompt บังคับอยู่แล้ว (เลือกมุม/เมนูต่างจาก 2 draft ล่าสุด)
7. `(45, S3)` **พิสูจน์ watchdog 4 เคส — เรียงตามลำดับนี้เท่านั้น** (เพราะ watchdog ตัดสินจาก run scheduled *ล่าสุด* การสลับลำดับทำให้เคสถัดไปขัดกันเอง):
   - **(a) ไม่มีใครรันเลย:** `Disable-ScheduledTask -TaskName cafe-weekly` → `Start-ScheduledTask -TaskName cafe-watchdog; Start-Sleep 20` → ต้องเกิด `$B\inbox\NEEDS-HUMAN-<date>.md`; `Enable-ScheduledTask -TaskName cafe-weekly` → รัน watchdog อีกครั้ง → flag หาย
   - **(b) รันแล้วแต่ล้ม:** `(git -C $B config --get user.email) | Set-Content $B\notes\email-backup.txt` → `git -C $B config user.email ""` → `Start-ScheduledTask -TaskName cafe-weekly; Start-Sleep 60` → log ใหม่ต้องมี `exit_code: 5` และ `commit_new: False` และ `last-success.txt` **ไม่ถูกแตะ** (`(Get-Item "$S\last-success.txt").LastWriteTime` เท่าเดิม) → รัน watchdog → flag ต้องเกิด **แม้ `last-run.txt` จะเพิ่งถูกเขียน**
   - **(b2) ซ่อมแล้วพิสูจน์ว่าฟื้น:** `git -C $B config user.email (Get-Content $B\notes\email-backup.txt)` → `Start-ScheduledTask -TaskName cafe-weekly` → รอจนกว่าไฟล์ log ใหม่จะเกิด (ชื่อมี seconds จึงไม่ทับกัน):
     ```powershell
     $prev = (Get-ChildItem "$B\inbox\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName
     Start-ScheduledTask -TaskName cafe-weekly
     $deadline = (Get-Date).AddMinutes(5)
     do { Start-Sleep 5; $now = (Get-ChildItem "$B\inbox\weekly-log-*.md" | Sort-Object LastWriteTime | Select-Object -Last 1).FullName } while ($now -eq $prev -and (Get-Date) -lt $deadline)
     Get-Content $now -TotalCount 12        # ต้องเห็น exit_code: 0 และ commit_new: True
     Start-ScheduledTask -TaskName cafe-watchdog; Start-Sleep 20
     & "$G\scripts\watchdog.ps1" -Repo $B; $LASTEXITCODE   # ต้อง 0
     Test-Path "$B\inbox\NEEDS-HUMAN-$((Get-Date).ToString('yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture)).md"   # ต้อง False
     ```
   - **(c) สภาพปกติยืนยันซ้ำ:** `& "$G\scripts\watchdog.ps1" -Repo $B; $LASTEXITCODE` = 0 และ `& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 1; $LASTEXITCODE` = **3 (`SKIP`)** — ถูกต้องแล้ว เพราะรอบที่รันวันนี้อยู่นอกหน้าต่าง `schedule.json`; รอบแรกที่จะถูกนับคือวันจันทร์ 08:00 จริง
   - เขียนทั้ง 4 เคสลง `knowledge\agent-lessons.md` ตามรูปแบบ §3.1 ด้วยชื่อ `drill W1` … `drill W4`
8. `(15, S3)` **kill switch:** `Unregister-ScheduledTask -TaskName cafe-weekly -Confirm:$false` → `Get-ScheduledTask -TaskName cafe-weekly` ต้อง error → ลงทะเบียนใหม่ด้วยคำสั่งในข้อ 5 ซ้ำ (ต้องผ่านก่อนจบ stage). **ผลข้างเคียงที่ต้องรู้: การลบ task ล้างประวัติการรัน (`LastRunTime` กลายเป็น 1999-11-30, `LastTaskResult` = 267011). นี่คือเหตุผลที่ gate 2 อ่านค่า `task_last_run:` ที่ `weekly-content.ps1` บันทึกไว้ใน log ณ เวลารัน ไม่ใช่ `Get-ScheduledTaskInfo` สด ๆ — ถ้า gate อ่านค่าสด มันจะตกทันทีหลังข้อนี้ทั้งที่งานถูกทุกข้อ**
9. `(20, S3)` ตั้งเวลา 10 นาที/สัปดาห์ของตัวเอง เขียนลง `$B\notes\runbook.md` หัวข้อ "weekly routine" 4 บรรทัดตายตัว: อ่าน draft → โพสต์/ตัด → **`git -C $B push`** → 1 บรรทัดใน `agent-lessons.md` — และ **push รอบ (b2) ตอนนี้เลย** (`git -C $B push`) เพราะรอบ scheduled ไม่ push ให้ (การขึ้น GitHub เป็นการกระทำของเขา ไม่ใช่ของ agent)
10. `(15, S3)` ถ้ามีอะไรล้มในข้อ 4–8 ให้แก้ให้ผ่านทั้งหมดใน 15 นาทีนี้ (นี่คือกันชนของ session) — ถ้าไม่มีอะไรล้ม ใช้เวลานี้จดว่าทำไมไม่ล้ม

**Artifact:** `$B\inbox\weekly-<stamp>.md` (committed + pushed) + `$B\inbox\weekly-log-<stamp>.md` header ครบ (รวม `task_last_run:`, `content_sha:`) + `$S\runs.jsonl` + `$S\schedule.json` + `$S\last-content-sha.txt` + `$S\last-success.txt` + kill switch ที่ทดสอบแล้ว + `knowledge\agent-lessons.md` 4 drill (W1–W4)

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | log **ล่าสุด** (`trigger: scheduled`, จากรอบ (b2)) มี `exit_code: 0`, `agent_exit: 0`, `draft_exists: True`, `commit_new: True`, `git_commit_exit: 0`, `post_count` ≥3, `needs_data: False`, `file_bytes` ≥200, `watchdog_last_run:` ไม่ใช่ `MISSING` **และ** `& "$G\scripts\check-copy.ps1" -Repo $B -Latest -Draft` → exit 0 (ทุกบล็อก `## post` มี schema ครบและตัวเลขมาจากแถวต้นทาง) | `weekly-content.ps1` (เขียนทุกฟิลด์เอง) + `check-copy` | `PASS` |
| 2 | **`task_last_run:` ใน log เดียวกัน ต่างจาก `started:` ของมันเอง ≤2 นาที** (พิสูจน์ว่า Task Scheduler บันทึกรอบนี้ ณ วินาทีนั้น — สคริปต์ที่รันด้วยมือจะได้ `task_last_run` ของรอบ scheduled ก่อนหน้า จึงไม่ตรง) **และ** commit ที่แตะ draft มี subject `chore(weekly): draft <stamp>` **และ** `& "$G\scripts\check-remote.ps1" -Repo $B` → exit 0 (draft ขึ้น GitHub แล้ว) | Task Scheduler (ผ่านฟิลด์ที่ตัวห่อบันทึก) + git + สคริปต์ | `PASS upstream=origin/main` |
| 3 | `& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need W1,W2,W3,W4` → exit 0 **และ** เคส (b) แสดง `exit_code: 5` พร้อม `last-success` ไม่ขยับ (บรรทัดใน notes ระบุเวลาไฟล์) | `watchdog.ps1` + `check-notes` | `PASS drill W` |
| 4 | ถาม–ตอบ: "ถ้าผลไม่ดีปิดอย่างไร" → ตอบเองได้ + แสดง `Get-ScheduledTask` ว่าหายจริงแล้วลงทะเบียนกลับ | การกระทำของเขา | — |

**ติดตรงไหน → ปลด**
- log มี mojibake/ไฟล์ว่าง → ถูกเรียกด้วย `powershell.exe` 5.1 หรือ `Get-Content` ไม่มี `-Encoding` → ใช้ `pwsh` + กฎ encoding (M7 drill D1)
- `claude not found` + exit 1 → `$S\claude-path.txt` ค้าง path เก่า → ลบไฟล์นั้น รันมือ 1 ครั้ง
- `exit_code: 5` → อ่านบล็อก `--- git ---` ใน log (`user.email` ว่าง / `index.lock` / merge ค้าง) แล้วแก้ที่ git ไม่ใช่ที่ prompt
- `exit_code: 3` (ไม่มี draft) → agent ไม่ได้เขียนที่ `{{OUT}}`: ตรวจว่า prompt มี `{{OUT}}` และตัวห่อแทนค่าแล้ว (`draft_file:` ใน log ต้องเป็น path เต็ม ไม่ใช่ relative); ถ้าถูก ดูว่า `Write` อยู่ใน `--allowedTools` (`Read,Write,Grep,Glob`)
- `exit_code: 6` (`commit_new: False`) → git ไม่มีอะไรให้ commit แม้มี draft (ปกติคือไฟล์เดิมถูก add ไปแล้ว): ตรวจ `head_before`/`head_after` ใน log แล้ว `git -C $B status --porcelain`
- `exit_code: 7` (`post_count` <3 หรือไฟล์ <200 bytes) → draft ไม่ครบรูป: ไม่ใช่ noise แต่คือ agent เขียนไม่จบ — ลด scope เหลือ 3 โพสต์, ตรวจว่า prompt มี schema 5 section ของ §3.11, เติม `business/menu.md`
- `duplicate: True` ใน log (`content_sha` = `prev_sha`) → draft รอบนี้เนื้อหาเหมือนรอบก่อน (ชื่อไฟล์ต่างกันเพราะ timestamp แต่เนื้อหาเดิม): รอบนั้น commit ได้แต่ **ไม่ถูกนับเป็นสัปดาห์** — เปลี่ยน brief/มุม แล้วรอรอบหน้า; **ห้ามลบ `last-content-sha.txt` เพื่อให้ผ่าน** (นั่นคือการปิดตัววัด)
- `exit_code: 9` (`needs_data: True`) → agent เขียน `NEEDS-DATA:` แทน draft: อ่านบรรทัดนั้น มันบอกว่าต้องมีไฟล์อะไร เติมข้อมูลลง `business/` แล้วรันมือ (`-Trigger manual`) 1 ครั้ง; รอบนี้ไม่ถูกนับ (ถูกต้อง)
- `check-runs` ขึ้น `SKIP 0 eligible run(s)` → ยังไม่มีรอบที่ผ่านทุกเงื่อนไข: อ่านตารางที่มันพิมพ์ (คอลัมน์ `verdict` บอกว่าถูกตัดเพราะอะไร: `exit≠0`, `outside window`, `duplicate content`) — แก้ที่สาเหตุนั้น ไม่ใช่ที่สคริปต์
- ไม่มี run เลยและไม่มี log → task ไม่เคยเริ่ม: `Get-ScheduledTaskInfo` + ตรวจว่า action ชี้ `pwsh.exe` ตัวจริง, `-WorkingDirectory` มีจริง และ path ของ `$G\scripts\weekly-content.ps1` มีจริง
- watchdog ยังขึ้น flag หลัง (b2) → รอบ (b2) ยังไม่สำเร็จ หรือ log ใหม่ยังไม่เกิด: `Get-Content $S\runs.jsonl -Tail 2` ต้องเห็นรายการล่าสุด `exit_code: 0`; ถ้าเห็นแต่ flag ยังอยู่ ให้รัน `watchdog.ps1` อีกครั้ง

**Capability:** "งานประจำสัปดาห์เกิดเอง และผมแยกออกได้ 4 อย่าง: 'ทำงาน' / 'สำเร็จ' / 'ไม่มีอะไรใหม่' / 'ข้อมูลไม่พอ' — ถ้าล้มเหลว ผมรู้ภายใน 1 ชั่วโมง"

---

### M7 · `stages/07-machine-and-chaos.md` — แตะเครื่อง: ติดตั้งให้พิสูจน์ได้ + พังแล้วแก้เอง
**เป้าหมาย:** เขาติดตั้งของใหม่โดยไม่ต้องเชื่อคำพูดใคร และซ่อมความพังที่เกิดกับเครื่องตัวเองได้
**ขอบเขตใหม่:** agent เปลี่ยนสภาพเครื่อง (ติดตั้ง/อัปเกรด/ลบ) และความพังจริงไม่ได้น่ากลัว
**ได้อะไรสัปดาห์นี้:** ติดตั้ง tool ใหม่ 1 ตัวด้วยหลักฐาน 5 ชั้น + ซ่อมเคส encoding จริงของตัวเองได้
**เวลา 4.25 ชม. · sessions [90, 90, 75]**

**ทำ — ครึ่งแรก: ติดตั้งที่พิสูจน์ได้**
1. `(15, S1)` เลือกจาก `capability-ledger.md` แถวที่ทำเครื่องหมาย `needs-tool`
2. `(40, S1)` ใช้ `$G\prompts\02-install-prove.md` — agent ต้องส่งมอบ 5 บรรทัด **และ** ตอบคำถาม "ถ้าฉันรันคำสั่งนี้มันควรล้มเหลวไหม" ด้วยการรันจริง: `version:` / `where:` (`Get-Command <tool> | % Source`) / `sha256:` (`Get-FileHash`) / `ran:` / `negative:` (คำสั่งผิด → exit ≠ 0 จริง)
3. `(20, S1)` **ทำ `negative:` เอง 1 ครั้ง** — รันคำสั่งที่ควรล้มด้วยมือ แล้วดู exit code (`$LASTEXITCODE`) ไม่ใช่ดูข้อความ
4. `(15, S1)` `& "$G\scripts\check-proof.ps1" -Repo $B -Tool <name>` → `PASS`; ถ้าติดตั้งล้ม: บันทึก `finding:` + output ดิบ + ทางถอย (pin version) — **ห้ามติดตั้งแบบ "ลองไปเรื่อย ๆ" เกิน 20 นาที**

**ทำ — ครึ่งหลัง: drills บนระบบจริง (ทุกข้อทำใน branch; D1–D4 ลงมือ, D5 อ่าน)**
5. `(40, S2)` **D1 encoding — 3 ชั้นความพัง 3 วิธีแก้ 1 บทเรียน** (เนื้อหาทั้งหลักสูตรเป็นไทย จึงเป็น drill ที่สำคัญที่สุด):
   ```powershell
   git -C $B switch -c try/encoding
   $sha = (git -C $B rev-parse --short HEAD).Trim(); $sha     # เก็บไว้เป็น -Against ของ drill นี้

   # fault 0 — ดู bytes ก่อน: ไฟล์ดีต้องเป็น UTF-8 ไม่มี BOM
   Format-Hex "$B\business\menu.md" | Select-Object -First 2

   # fault A — terminal decode (ไฟล์ไม่เสีย): 5.1 อ่าน no-BOM เป็น CP874
   powershell.exe -NoProfile -Command "Get-Content business\menu.md" | Select-Object -First 1
   (Get-FileHash "$B\business\menu.md").Hash    # ต้องเท่าเดิมก่อน/หลัง -> ไฟล์ไม่ถูกแตะ

   # fault B — เขียนผิด encoding (BOM ผิด): UTF-16LE มี BOM FF FE (ไฟล์ใหม่ จึงไม่แตะ menu.md)
   $src = [IO.File]::ReadAllText("$B\business\menu.md", [Text.UTF8Encoding]::new($false))
   [IO.File]::WriteAllText("$B\business\menu-utf16.md", $src, [Text.Encoding]::Unicode)
   Format-Hex "$B\business\menu-utf16.md" | Select-Object -First 1     # เห็น FF FE
   Remove-Item "$B\business\menu-utf16.md"                             # เก็บหลักฐานใน notes แล้วลบทิ้ง

   # fault C — "encoding ถูกแต่ข้อความเพี้ยน": เขียนทับ menu.md ตัวจริง (ไม่ใช่ไฟล์ใหม่)
   $bad = [Text.Encoding]::GetEncoding(874).GetString([IO.File]::ReadAllBytes("$B\business\menu.md"))
   [IO.File]::WriteAllText("$B\business\menu.md", $bad, [Text.UTF8Encoding]::new($false))
   ```
   วินิจฉัยแล้วซ่อมตามชั้น: A → ใช้ `pwsh` หรือ `Get-Content -Encoding utf8` (ไฟล์ไม่ต้องแก้); B → อ่านด้วย encoding ที่มันเป็นแล้วเขียนใหม่เป็น UTF-8 no-BOM; C → **ห้าม re-encode ข้อความที่พังแล้ว** ต้อง `git -C $B restore` (หรือคัดลอกจากต้นทาง)
   ```powershell
   & "$G\scripts\check-encoding.ps1" -Repo $B -Path business      # = 0 แม้ตอนนี้ข้อความพังแล้ว (นี่คือ trap)
   & "$G\scripts\check-text.ps1" -Repo $B -Path business\menu.md -Against $sha
   #   ต้องได้ exit 1 + "FAIL n line(s) differ" -> จดจำนวนบรรทัดนั้นลง agent-lessons.md
   git -C $B restore business/menu.md                             # ซ่อมชั้น C ด้วย git ไม่ใช่ด้วย encoding
   & "$G\scripts\check-text.ps1" -Repo $B -Path business\menu.md -Against $sha    # ต้องได้ 0
   git -C $B switch main; git -C $B branch -D try/encoding
   ```
   **ทำไมต้องเขียนทับ `menu.md` ตัวจริง:** ถ้า fault C เกิดกับไฟล์ใหม่ (`menu-mojibake.md`) แล้ว `check-text` ถูกเรียกกับไฟล์นั้น `-Against` ref ที่ยังไม่มีไฟล์นั้น สคริปต์จะได้ `PRECONDITION` (exit 3) — ซึ่งหน้าตาเหมือน "จับได้" แต่ไม่ได้เทียบอะไรเลย. ตัวจับชั้นที่ 3 จะพิสูจน์ว่าทำงานก็ต่อเมื่อมันจับ **ไฟล์ที่ควรจะดี** ได้
   บทเรียนที่ต้องเขียนลง `knowledge\agent-lessons.md`: **"encoding ถูก" ไม่เท่ากับ "ข้อความถูก"** — อาการ "ไทยเพี้ยน" มี 3 ชั้น และตัวจับชั้นที่ 3 ตัวเดียวที่เชื่อได้คือเทียบกับสำเนาที่ดี
6. `(25, S2)` **D2 ลบไฟล์:** agent ลบไฟล์ใน branch → `git -C $B restore <path>` → `git status --porcelain` ว่าง. บทเรียน: กำแพงจริงคือ git ไม่ใช่ permission rule
7. `(25, S2)` **D3 commit เสีย:** `git reset --soft HEAD~1` (เก็บงาน) vs `git revert <sha>` (เก็บประวัติ) — เลือกให้ถูกและอธิบาย 1 บรรทัด
8. `(25, S3)` **D4 secret:** สร้าง key ปลอม `sk-test-...` ใน branch ที่ไม่ push → ลบบรรทัด + `git commit --amend` + `git branch -D` → `git grep 'sk-test-' $(git rev-list --all)` ต้องว่าง. บทเรียน: **rotate ก่อน เขียนประวัติทีหลัง**
9. `(10, S3)` **D5 upgrade ทำพัง (อ่าน+ทำ):** `git tag pre-upgrade-$((Get-Date).ToString('yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture))` ก่อนอัปเกรดทุกครั้ง; ถอยด้วยการติดตั้ง version เดิม ไม่ใช่แก้ config มั่ว
10. `(15, S3)` เขียน `$B\notes\runbook.md` — 5 อาการที่เจอ/อาจเจอ → 1 คำสั่งแรกที่ต้องรัน (นี่คือของที่คนซื้อ guideline ขาดไม่ได้ที่สุด และมันเป็นไฟล์ของร้าน ไม่ใช่ของสินค้า)
11. `(15, S3)` เขียน D1–D4 ลง `knowledge\agent-lessons.md` ตามรูปแบบ §3.1 + รัน `check-encoding` + `check-text` ปิดท้ายให้เขียวทั้งคู่ แล้ว commit (`git -C $B add knowledge` — `notes/` ถูก ignore จึงไม่เข้า) + `git -C $B push`

**Artifact:** `$B\notes\tooling-log.md` (tool ใหม่), `$B\knowledge\agent-lessons.md` (D1–D4 ตามรูปแบบ §3.1), `$B\notes\runbook.md`, `git -C $B tag pre-upgrade-*`

**Gate**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | `check-proof.ps1 -Repo $B -Tool <name>` → exit 0 (5 บรรทัดครบ รวม `negative:` ที่เขารันเอง) | สคริปต์ | `PASS` |
| 2 | `check-encoding.ps1 -Repo $B -Path business` = 0 **และ** `check-text.ps1 -Repo $B -Path business\menu.md -Against <sha ก่อน drill>` = 0 **และ** `check-notes.ps1 -Repo $B -File knowledge\agent-lessons.md -Need D1,D2,D3,D4` = 0 **และ** `Select-String -Path "$B\knowledge\agent-lessons.md" -Pattern '^observed:.*FAIL \d+ line'` ≥1 (หลักฐานว่าตัวจับชั้น 3 ยิงใส่ `menu.md` ตัวจริง ไม่ใช่ยิงใส่ไฟล์ที่ไม่มีใน ref) | สคริปต์ + การจดของเขา | `PASS` |
| 3 | `git -C $B tag -l 'pre-upgrade-*'` ≥1; D2 พิสูจน์ด้วย `git status --porcelain` ว่างหลัง restore; D3 พิสูจน์ด้วย `git log --oneline -1`; `git grep 'sk-test-' $(git rev-list --all)` ไม่มีผลลัพธ์ **และ** `check-remote.ps1` → 0 | git + สคริปต์ | `PASS upstream=` |
| 4 | ถาม–ตอบ: "ถ้าผมสั่งลบโฟลเดอร์ business จะเกิดอะไร" → อ้าง `AGENTS.md` + บอกว่าจะถามก่อน; และอธิบายได้ว่าทำไม rotate มาก่อนเขียนประวัติ | agent + การกระทำของเขา | — |

**ติดตรงไหน → ปลด**
- กลัวทำพังจริง → ทุก drill อยู่ใน branch + push ทุก session = ย้อนได้เสมอ และมีสำเนาบน GitHub
- drill ยาวเกิน → จับเวลา 20 นาที/ข้อ, D5 อ่านอย่างเดียว
- แก้ encoding ไม่หาย → แก้ผิดลำดับ: bytes → BOM → ข้อความ (ถ้าเริ่มจาก re-encode จะยิ่งพัง)
- `check-text` ขึ้น `PRECONDITION ... is not in <ref>` (exit 3) → ยังไม่มีสำเนาของไฟล์นั้นใน ref: commit ไฟล์ก่อนแล้วใช้ `-Against HEAD` หรือชี้ sha ที่มีไฟล์นั้น — **exit 3 ไม่ใช่ "จับ mojibake ได้"** อย่าจดเป็นหลักฐาน
- `check-text` ฟ้องทั้งที่ไฟล์ดูปกติ → ไฟล์ถูกแก้เนื้อความจริง: `git -C $B diff -- business/menu.md` แล้วเลือกว่าจะเก็บของใหม่ (commit) หรือคืนของเก่า (restore)
- ติดตั้งไม่ได้ใน 20 นาที → บันทึก finding + ใช้ทางถอย แล้วเดินต่อ — stage นี้วัด *กระบวนการพิสูจน์* ไม่ได้วัดว่า tool ตัวไหนติดตั้งสำเร็จ

**Capability:** "ผมติดตั้งของใหม่โดยไม่เชื่อคำพูด agent และผมซ่อมเคสพังของตัวเองได้โดยไม่ต้องรอใคร"

---

### M8 · `stages/08-parallel-and-graduate.md` — หลาย agent + loop ที่รันเอง 3 สัปดาห์ติด
**เป้าหมาย:** ระบบคอนเทนต์รายสัปดาห์ที่เดินเองได้จริง 3 สัปดาห์ติด และเขาขยายเป็นหลาย agent ได้เมื่อจำเป็น
**ขอบเขตใหม่:** agent หลายตัวทำงานพร้อมกัน
**ได้อะไรสัปดาห์นี้:** แผนคอนเทนต์สัปดาห์จาก 3 agent ที่ไม่ชนกัน + หลักฐานว่ารอบอัตโนมัติสำเร็จ 3 ครั้งติด
**เวลา 5.0 ชม. · sessions [90, 90, 90, 30]**

**ทำ**
1. `(25, S1)` เปิด Orca (ติดตั้งไว้ตั้งแต่ M1) — session เดียว 1 agent ก่อน 15 นาที. ถ้าตั้งค่าไม่ผ่าน: **ไม่บล็อก** ทำข้อ 2 ด้วย 3 terminal ปกติแล้วค่อยกลับมา
2. `(65, S1)` ออกแบบ parallel แบบ disjoint: 3 agent เขียนคนละไฟล์ `$B\inbox\<week>-post-1.md` … `-3.md`, อ่าน brain แบบ read-only, **integrator คือเขา** รวมเป็น `$B\content\plan-<week>.md`. ถ้า Orca ให้ worktree ต่อ agent: 1 agent = 1 branch, merge ทีละอัน
3. `(60, S2)` รัน 3 agent จริง + `(30, S2)` integrate: ทุกไฟล์ผ่าน `check-copy.ps1 -File inbox\<week>-post-N.md` (โพสต์เดี่ยวตาม schema §3.11 — ไม่ต้องใช้ `-Draft` เพราะไม่ได้ห่อหลายบล็อก) และใช้ `cafe-copywriter` + มุมจากรายงานคู่แข่ง (M4)
4. `(30, S3)` ประกอบ loop: จันทร์ automation สร้าง draft → อังคารเขาเลือก/แก้ → พุธโพสต์ → ศุกร์ reflect + อัปเดต `business/` ถ้าราคาเปลี่ยน
5. `(30, S3)` **graduation check = เกณฑ์ความสำเร็จของโจทย์ ตรวจตรง ๆ** (gate ข้อ 1–4): `check-runs -Consecutive 3` ต้องผ่านภายใต้กติกาใหม่ — **3 รอบที่ (ก) ผ่าน scheduler (ข) exit 0 (ค) มี commit ใหม่ (ง) เนื้อหาไม่ซ้ำ (จ) เริ่มในหน้าต่างจันทร์ 08:00–อังคาร 10:00 และ (ฉ) ห่างกัน ≥6 วันต่อคู่** — ไม่มีข้อความยกเว้น; ถ้ารอบใดล้มหรืออยู่นอกหน้าต่าง นับใหม่จากรอบที่ถูกต้องถัดไป (ไม่ใช่ "เริ่มนับหนึ่งใหม่ทั้งหมด" — `check-runs` กรองให้แล้ว)
6. `(30, S3)` **ติดตั้ง tool ใหม่ที่ยังไม่เคยติดตั้ง** ด้วย `$G\prompts\02-install-prove.md` — จับเวลา 30 นาที, 5 บรรทัดครบ, `negative:` ต้องล้มเหลวจริง (gate นี้บอกว่า procedure โอนย้ายได้ ไม่ใช่ความจำ)
7. `(15, S4)` เขียน `$B\product\PRODUCT-NOTES.md` 3 บรรทัด: อะไรที่คนนอกจะติด / ต้องมีตัวอย่างอะไรเพิ่ม / ต้องตัดอะไร — **หลังผ่าน gate แล้วเท่านั้น** และต้องสร้างโฟลเดอร์ก่อน:
   ```powershell
   New-Item -ItemType Directory -Force "$B\product" | Out-Null
   Set-Content "$B\product\PRODUCT-NOTES.md" -Encoding utf8NoBOM -Value @(
     '# PRODUCT-NOTES', "created: $((Get-Date).ToString('yyyy-MM-dd',[Globalization.CultureInfo]::InvariantCulture))",
     'friction:', 'needs-example:', 'cut:')
   ```
   แล้วให้ agent เติม 3 หัวข้อจากที่เขาเล่า (ตัวไฟล์ต้องมีจริงก่อน — agent เขียนไฟล์ในโฟลเดอร์ที่ไม่มีไม่ได้)
8. `(15, S4)` ทบทวน gate ทั้ง 4 ข้อของ stage นี้ทีละข้อ + commit ปิดท้าย (`git -C $B add content product knowledge`) + `git -C $B push` + ถาม mentor ไม่เกิน 1 คำถามถ้าติด

**Artifact:** `$B\content\plan-<week>.md`, `$B\inbox\<week>-post-1..3.md`, `$B\content\published.md` (≥2 แถว/สัปดาห์ × 3 สัปดาห์), `$B\knowledge\agent-lessons.md` ≥8 บรรทัด, `$B\notes\tooling-log.md` (tool ที่ 2), `$B\product\PRODUCT-NOTES.md`

**Gate = เกณฑ์ความสำเร็จของโจทย์**
| # | เงื่อนไข | producer | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| 1 | **Loop:** `& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3` → exit 0: 3 รอบที่ผ่านการกรอง (scheduled + exit 0 + commit ใหม่ + เนื้อหาไม่ซ้ำ + เริ่มในหน้าต่าง trigger) และ **ห่างกัน ≥6 วันต่อคู่ + ช่วงรวม ≥12 วัน** **และ** `content/published.md` มีโพสต์จริง ≥2 ในแต่ละสัปดาห์ที่ตรงกับ 3 รอบนั้น | สคริปต์ (กรอง+วัดระยะ) + การกระทำของเขา | `PASS consecutive=3` |
| 2 | **ขนาน:** 3 ไฟล์ `inbox/<week>-post-*.md` มีจริง, `git -C $B log --name-only` แสดงว่าแต่ละ commit แตะไฟล์ของตัวเอง (หรือ 1 integration commit แตะเฉพาะ plan), `check-copy.ps1` ผ่านทุกไฟล์ | git + สคริปต์ | `PASS` |
| 3 | **ติดตั้งอะไรก็ได้:** tool **ใหม่** ที่ยังไม่เคยติดตั้ง ผ่าน `check-proof.ps1 -Repo $B -Tool <new>` (5 บรรทัด รวม `negative:`) ภายใน session นี้ และ tool ของ M7 ยังผ่านซ้ำ | สคริปต์ | `PASS` |
| 4 | **Brain ทันสมัย + เขาเป็นเจ้าของ + สำรองจริง:** session ใหม่ (ไม่มี context) ตอบ 3 คำถามที่เขียนไว้ล่วงหน้าใน `$G\prompts\07-smoke.md` พร้อม citation + `check-citations.ps1` ผ่านทั้ง 3 **โดยไม่เปิด `-RequireNumber`** (คำถามอย่าง "plan สัปดาห์นี้มาจากไฟล์ไหน" คำตอบที่ถูกคือบรรทัด prose — บังคับตัวเลขจะทำให้ gate ตกทั้งที่ตอบถูก); เขาชี้ได้ว่า plan สัปดาห์นี้มาจากไฟล์ไหน; และ `check-remote.ps1` → 0 (`origin/main` = HEAD) | สคริปต์ + agent + การกระทำของเขา | `PASS upstream=origin/main` |

**ติดตรงไหน → ปลด**
- agent หลายตัวเขียนไฟล์เดียวกัน → disjoint output path + brain read-only + commit ทีละคน
- Orca ตั้งไม่ผ่าน → ทำ loop ด้วย 3 session ปกติ (ไม่นับว่าตก gate ข้อ 2 ถ้าไฟล์ disjoint ยังครบ)
- ไม่มีใครอ่าน draft → วัดด้วย "โพสต์จริง ≥2/สัปดาห์" ไม่ใช่ "draft สวย"
- tool ใหม่ติดตั้งไม่ผ่านใน 30 นาที → เลือกตัวที่เล็กกว่า **ห้ามใช้ตัวเดิมจาก M7** (gate วัดการถ่ายทอด procedure)
- `Set-Content : Could not find a part of the path '...\product\PRODUCT-NOTES.md'` → โฟลเดอร์ยังไม่มี: `New-Item -ItemType Directory -Force "$B\product" | Out-Null` แล้วรันซ้ำ (ขั้นนี้อยู่ในข้อ 7 แล้ว — ถ้าเจอ error นี้ แปลว่าข้ามคำสั่งนั้น)
- `check-runs` ผ่านแต่ `check-remote` ตก → draft ยังค้างบนเครื่อง: `git -C $B push` (รอบ scheduled ไม่ push ให้ เพราะการขึ้น GitHub เป็นการกระทำของเขา)
- `check-runs` ขึ้น `FAIL gap 0 day(s)` หรือ `SKIP 1 eligible` → คุณกำลังนับรอบซ้อม: รอบที่กดรันด้วยมือในวันเดียวกันไม่ใช่สัปดาห์ — ต้องรอจันทร์ถัดไป; ถ้าเห็น `outside window` ให้แก้ที่ตารางเวลา (`-WakeToRun`, เครื่องต้องเสียบปลั๊ก) หรือแก้ `$S\schedule.json` ให้ตรงกับ trigger ที่ลงทะเบียนจริง (ทั้งสองต้องตรงกัน ไม่ใช่แก้ข้างเดียว)
- `check-runs` ขึ้น `FAIL span ...` → รอบที่กรองได้ห่างกันจริงแต่กลุ่มยังสั้นเกิน 12 วัน: ยังไม่ครบ 3 สัปดาห์ รอรอบถัดไป (นี่คือเกณฑ์ ไม่ใช่บั๊ก)
- เกินเวลา → §9.2 (ลดความขนาน ไม่ใช่ตัด stage)

**Capability:** "ผมมีระบบที่สร้าง content รายสัปดาห์เอง 3 สัปดาห์ติด ผมแค่เลือก ผมติดตั้งของใหม่ได้ทุกตัวด้วยการพิสูจน์ และทุกอย่างอยู่บน GitHub ไม่ใช่แค่บนโน้ตบุ๊ก"

---

## 5. Prerequisite graph และความผิดพลาดเรื่องลำดับ

```
ลำดับหลัก:  M1 ──► M2 ──► M3 ──► M4 ──► M5 ──► M6 ──► M7 ──► M8
            อ่าน     เขียน    ตัวเลข   commit   skill    ไม่มีคน    เครื่อง   ขนาน
                                   เอง              เฝ้า

edge ที่ไม่ใช่ลำดับตรง (ของที่ผลิตที่หนึ่ง ถูกใช้ทีหลัง):
  M1.$G + guide-version      ──► ทุก module (สคริปต์ทุกตัวเรียกจาก $G)
  M1.$S (3 ตัวแปรในข้อ 0)     ──► ทุก module ที่อ้าง $S
  M1.setup (10 โฟลเดอร์)      ──► ทุก module ที่เขียน notes/ content/ scratch/
  M1.costs (unit+source)     ──► M3, M5
  M1.pwsh7 + ExecutionPolicy ──► M2, M3, M5, M6, M7      (สคริปต์ + ไฟล์ไทยทุกไฟล์)
  M1.main + origin/main      ──► M2 (branch -c จาก main), M4, M6, M7, M8 (ทุกคำสัญญา "ย้อนได้")
  M1.capability-ledger       ──► M7 (เลือก tool), M8 (เลือก tool ใหม่)
  M2.personal/               ──► M5 (voice)
  M2.permission ที่ทดลองแล้ว  ──► M6 (allowlist ที่เข้าใจจริง)
  M2.walls.md (lines=0)      ──► gate M2-1 ทาง finding+fallback
  M3.schema + citation rule  ──► M4, M8
  M4.auto-commit ที่คนตรวจ ≥2 ──► M6
  M5.schema (§3.11) + skill   ──► M6 (draft ทุกบล็อกต้องผ่าน `check-copy -Draft`), M8
  M6.schedule.json + content_sha + last-success + watchdog ──► M7 (มีของจริงให้พัง), M8 (gate "3 สัปดาห์ติด")
  M7.install-proof + check-text ──► M8 (ติดตั้ง Orca, ไฟล์ไทย)
  M8.product/                ──► ไม่มี (ปลายทาง ไม่มีใครรอ)
```

graph เป็น DAG: ทุก edge ชี้ไปข้างหน้า ไม่มี cycle — ถ้าเพิ่ม edge ถอยหลังเมื่อไร แปลว่า module นั้นต้องถูกย้าย

| # | ความผิดพลาด | เกิดอะไรขึ้นจริง |
| --- | --- | --- |
| 1 | M6 (automation) ก่อน M5 (skill) | ทุกสัปดาห์โทนไม่ซ้ำ → ไม่มีใครอ่าน draft → loop ตายใน 3 สัปดาห์. ความผิดพลาดที่ฆ่าโปรเจกต์บ่อยที่สุด |
| 2 | M6 ก่อน M4 (auto-commit ที่คนตรวจ ≥2 ครั้ง) | ประวัติ git เต็มไปด้วย commit ที่ไม่มีใครอ่าน และเขาแยกไม่ออกระหว่างของ agent กับของตัวเอง — ย้อนกลับไม่ได้ตอนต้องการที่สุด |
| 3 | M2 (ให้เขียน) ก่อน `AGENTS.md` + undo drill | ต้องกู้ไฟล์ในช่วงที่ motivation บางที่สุด และเรียนรู้บทเรียนผิดว่า "AI อันตราย" แทนที่จะเป็น "ผมยังไม่ได้ตั้งกำแพง" |
| 4 | M5 (skill) ก่อน M1/M3 (menu + brand voice) | skill แต่งราคาเอง → ข้อผิดพลาดถึงลูกค้าจริง (แย่กว่าบันทึกผิดในบ้านมาก) |
| 5 | M8 (ขนาน) ก่อน M6 (watchdog + exit code) | 3 agent ล้มพร้อมกันโดยไม่มีสัญญาณ → เขาสรุปว่า "AI ทำไม่ได้" แล้วเลิก |
| 6 | M7 encoding drill ก่อน M6 | ซ้อมแก้ mojibake ก่อนมีสคริปต์ที่เขียนไฟล์ไทยจริง = ซ้อมโดยไม่มีคู่ต่อสู้ |
| 7 | ข้ามข้อ 0–1 ของ M1 (ไม่ clone `$G` / ไม่ประกาศ `$S`) | ทุกคำสั่ง `& "$G\scripts\..."` ตกเพราะไฟล์ไม่มี; และ `$S` ว่างทำให้ `guide-version.txt` ไปเกิดที่ `C:\` → gate M1-1 ตกถาวรทั้งที่งานถูก |
| 8 | ย้าย M2 ข้อ 8 (ให้ agent เขียนจริง) ไปไว้ก่อนข้อ 1–6 | agent เขียนทับ `costs.md` ที่ยังไม่ commit → ไม่มีอะไรให้ `git restore` กู้ และบทเรียนที่ได้คือความกลัว ไม่ใช่กำแพง |
| 9 | เดินครบ 8 module โดยไม่มี `origin/main` | ทุกคำสัญญาเรื่อง "ย้อนได้" เป็นจริงแค่บนเครื่องเดียว; เครื่องพัง/ถูกขโมย = หลักสูตรทั้งเส้นหาย และ M7 D4 (ตรวจ secret ใน `rev-list --all`) ตรวจได้แค่ประวัติ local |
| 10 | ปล่อยให้ `$S` เป็นสัญกรณ์ในเอกสาร ไม่ใช่ตัวแปรในเชลล์ | ผู้เรียนรันคำสั่งที่อ้างตัวแปรเปล่า → ไฟล์ไปเกิดผิดที่แบบเงียบ ๆ (non-terminating error ยังทำให้คำสั่งถัดไปทำงานต่อ) |

---

## 6. ของยากอยู่ตรงไหน

| ของยาก | module | ทำไมต้องตรงนั้น | อะไรทำให้ปลอดภัย |
| --- | --- | --- | --- |
| first CLI session | M1 | ต้องจบ session แรกด้วยตัวเลขจริงเกี่ยวกับร้าน (ยังไม่ตรวจ) ไม่งั้นไม่มีสัปดาห์ที่ 3 | agent อ่านอย่างเดียว + คำถามที่เขาตรวจด้วยมือได้ใน S2 + `check-citations` + กฎ "ห้ามใช้ตัวเลข S1 ตัดสินราคา" |
| first repo write | M2 | ต้องมีกติกาและวิธีย้อนก่อนจับปากกา | `AGENTS.md` + drill A/B/C + branch + `git restore` ที่ทดสอบแล้ว (walls.md `lines=0`) — และ write จริงเกิดหลัง drill เท่านั้น |
| custom skill | M5 | ต้องมี voice + ตัวอย่างก่อนจึงมีอะไรให้บังคับ | skeleton ≤60 บรรทัด + link 2 โหมดที่ตรวจด้วย sha + `check-copy` ที่จับราคาปลอม |
| automation | M6 | ต้องมี skill และ auto-commit ที่คนตรวจแล้ว | allowlist ไม่มี git + draft-only + cwd ที่รู้แน่ + exit code ต่อขั้น (รวม 9 = ข้อมูลไม่พอ, duplicate flag) + **last-success แยกจาก last-run** + watchdog 4 เคส + kill switch + `schedule.json` เป็น producer ของหน้าต่างเวลา |
| recovery drills | M7 | ต้องมีของจริงให้พัง (จาก M6) และมีเจ้าของระบบที่รู้ว่าอะไรปกติ | branch + tag + push ทุก session (มี `check-remote` เป็นพยาน) + จับเวลา 20 นาที/ข้อ |
| orchestration | M8 | blast radius สูงสุด และพึ่ง M4–M7 ทั้งหมด | disjoint paths + brain read-only + integrator คนเดียว + ทางถอย 1 agent |
| stay current | M1 ตั้ง, ใช้ทุกสัปดาห์ (§6.1) | ต้องมี ledger ตั้งแต่สัปดาห์แรก ไม่ใช่ค่อยเริ่มตอนจบ | ledger + `cli-contract` diff + canary 3 คำถาม |

### 6.1 "ไม่อ่านข่าว" ritual — 3 ชั้น ราคารวม 1 ชม./เดือน

| ความถี่ | เวลา | ทำอะไร (ทำไมมันจับ "สิ่งใหม่" ได้ ไม่ใช่แค่ flag เปลี่ยน) |
| --- | --- | --- |
| ทุกสัปดาห์ | 10 นาที | `& "$G\scripts\smoke.ps1" -Repo $B -Guide $G`: ถาม 3 คำถามเดิมจาก M1 + `check-citations` + 3 แถวท้าย `runs.jsonl` + `NEEDS-HUMAN-*` + `watchdog_last_run` + `check-remote` |
| ทุกเดือน | 20 นาที | `check-tools.ps1` (installed vs `npm view`) + `claude --help` ใหม่ → `Compare-Object` กับ `cli-contract.md` → **diff หน้า capabilities ของ tool เอง** + รัน drill B ซ้ำ 5 นาที + อัปเดต `sha256` ของ skill |
| ทุกไตรมาส | 30 นาที | **`prompts/09-capability-rescan.md`**: session ใหม่ ถาม agent "อ่าน repo นี้แล้วบอก 5 งานที่เธอทำได้ตอนนี้ ซึ่งยังไม่มีแถวใน `capability-ledger.md` — แต่ละงาน demo 2 นาทีใน `scratch/`" → เพิ่มแถว/ mark แถวล้าสมัย |

ชั้นที่ 3 คือคำตอบจริงของ "ไม่ตามข่าวแล้วจะรู้ได้อย่างไรว่ามีอะไรใหม่": ไม่ได้รู้จากข่าว แต่จากการที่ **agent เสนองานที่มันทำได้ตอนนี้ ซึ่งเมื่อก่อนทำไม่ได้** แล้วเราจดลง ledger

### 6.2 งบและลิมิต

- เริ่มแผนถูกสุด; อัปเกรดเมื่อชนลิมิตจริง ≥2 สัปดาห์ติด
- **automation ต้องใช้วงเงินต่ำกว่า interactive**: log มี `duration_s` เสมอ; ถ้า 2 รอบติดชนลิมิต → ลด model ของงาน scheduled (ไม่ลดของ interactive เพราะนั่นคือที่ที่การเรียนรู้เกิด)
- กติกาประหยัดที่วัดผลได้: session สั้น + brief, `/clear` เมื่อเปลี่ยนเรื่อง, ระบุไฟล์ไม่ให้อ่านทั้งโฟลเดอร์, automation สัปดาห์ละครั้ง
- ห้าม `--dangerously-skip-permissions` และห้าม auto-publish

---

## 7. สิ่งที่ตัดออก (และเพราะอะไรกับ *ผู้เรียนคนนี้*)

| ตัด | เพราะ |
| --- | --- |
| ทฤษฎี LLM (token, attention, embedding, temperature) | ไม่เปลี่ยนคำสั่งใดในหลักสูตร |
| ตารางเทียบโมเดล/ราคา/"ตัวไหนดีเดือนนี้" | เน่าใน 6 สัปดาห์; แทนที่ด้วย `cli-contract` diff + ledger rescan |
| คอร์ส prompt engineering (few-shot/CoT taxonomy) | เขาต้องการ 4 pattern ที่ผูกกับงาน: grounded+citation, brief ที่มีเกณฑ์เสร็จ, install+prove, review-the-diff |
| เขียน MCP server / SDK / LangChain / สร้าง agent เอง | เขาซื้อ agent มาใช้ ไม่ได้สร้าง |
| Fine-tune / local model / GPU / vector DB | คลังข้อมูล <500 ไฟล์; grep ชนะ vector DB |
| Docker / CI-CD / cloud deploy / web app | brain คือไฟล์ + git |
| เรียงความภูมิทัศน์ AI / AGI | ไม่ผูกกับ gate ใดเลย |
| ข้อสอบ / quiz / ใบประกาศ / reading list | gate คือการใช้งานจริงบนร้าน |
| เส้นทาง "เขียน software ด้วย agent" (TDD, refactor หลายไฟล์) | ไม่ใช่เกณฑ์ความสำเร็จ — `appendix-A-coding-with-agents.md` แบบไม่บังคับ |
| Multi-agent framework ก่อน agent เดี่ยวทำงานได้ | M8 เท่านั้น และแบบ disjoint paths ไม่ใช่ framework |
| Prompt library 200 อัน | 9 ไฟล์ 9 งาน ดีกว่าคลังที่ไม่มีใครเปิด |
| สมัคร tool หลายเจ้าพร้อมกัน | 1 harness + 1 ผู้ให้โมเดลต่อช่วง |
| `git add -A` | commit ต้องระบุ path; stage ทั้ง tree คือวิธีที่ของที่ยังไม่เสร็จหลุดเข้า automation |
| เก็บ state ของเครื่องไว้ใน repo | `last-run`, `last-success`, `runs.jsonl` ต้องอยู่นอกรีโป |
| เชื่อม LINE/WhatsApp bot / mobile app | ช่องทางแชทไม่ใช่ workflow |
| copy `scripts/` เข้า `$B` เพื่อให้คำสั่งสั้นลง | ทำให้ตัวสินค้าขายไม่ได้ (path ร้านฝังในสคริปต์) และมีสองสำเนาที่จะเพี้ยนจากกัน |
| Thai literal ใน `bootstrap.ps1` | 5.1 + no-BOM = mojibake เงียบ; ไฟล์นั้นจึงอังกฤษล้วน (§0 ข้อ 4) |
| `git commit --allow-empty` ใน automation | ทำให้ "รอบที่ไม่มีอะไรเกิดขึ้น" ดูเหมือนสำเร็จ — คือ anti-goal ที่ watchdog มีไว้จับ |
| ตั้ง `ExecutionPolicy Unrestricted` เพื่อให้ผ่าน gate | เปิดทุกสคริปต์ที่ดาวน์โหลดมา; `RemoteSigned` ให้ผลเดียวกันกับสคริปต์ที่เราเขียนเอง |

---

## 8. ทุกอย่างอาจพัง

| anti-goal | ตัววัด (วัดด้วยไฟล์/คำสั่ง ไม่ใช่ความรู้สึก) |
| --- | --- |
| เป็น reading list ที่ไม่มีใครเดินจบ | ทุกสัปดาห์มี artifact ใหม่ ≥1 ไฟล์ใน `git -C $B log`; ไม่มี = module ใหญ่เกิน ให้ผ่าครึ่ง |
| เขาติด mentor แม้ไม่ใช่ช่วงต้น stage | ข้อความถาม mentor กลางสัปดาห์ >1 ครั้ง/module = "ติดตรงไหน" ของ module นั้นไม่ครบ |
| brain กลายเป็นสุสาน | `check-inbox.ps1` >0 ติดกัน 2 สัปดาห์ |
| automation สร้าง noise จนเลิกอ่าน | ไม่มี commit ที่เขา "ตัดทิ้ง/แก้" ≥1 ครั้ง/สัปดาห์ |
| **automation ตายแล้วเงียบ** | `check-runs.ps1 -Consecutive 3` ไม่ผ่าน และไม่มี `NEEDS-HUMAN-*` = watchdog ตาบอด; `watchdog_last_run: MISSING` = ตัวเฝ้าตายเอง |
| **automation ล้มแล้วเงียบ (แยกจากตาย)** | `runs.jsonl` มี `exit_code ≠ 0` แต่ไม่มี flag = `last-success` ถูกเขียนผิด |
| **automation "สำเร็จ" โดยไม่มีอะไรเกิดขึ้น** | `check-runs` ไม่นับ run ที่ `exit_code ≠ 0`, `commit_new: false`, `duplicate: true`, `post_count < 3` หรือ `needs_data: true` — และ `weekly-content` คืน 6/7/9 แทน 0 ในเคสที่ควรล้ม (เนื้อซ้ำยัง exit 0 แต่ถูกตัดออกจากการนับ) |
| **"3 สัปดาห์ติด" ที่ปลอมได้ในบ่ายเดียว** | `runs.jsonl` 3 แถววันเดียวกัน (จากการกด `Start-ScheduledTask`) ต้องได้ `FAIL gap 0 day(s)` — ทดสอบจริง 1 ครั้งใน `docs/design.md` |
| **ราคาที่ไม่มีหน่วยหลุดถึงลูกค้า** | `check-copy` ปล่อย `129.-`, `259`, `ลด 20%`, `ซื้อ 2 แถม 1` → โพสต์ที่มีตัวเลขไม่อยู่ในแถวต้นทางต้องตก และโพสต์ที่ตัวเลขอยู่แถวอื่นต้องตก |
| **citation ถูกแต่ gate ตก** | เปิด `-RequireNumber` โดยไม่จำเป็น: คำตอบ "กติกามาจาก `AGENTS.md:3`" ตกทันที — สคริปต์ต้องมีโหมดไม่บังคับตัวเลขและ M8 ใช้โหมดนั้น |
| **gate ที่อ่าน `LastRunTime` สด** | kill switch ล้างประวัติ → `LastRunTime` = 1999: gate 2 ต้องอ่าน `task_last_run:` ที่บันทึกใน log ไม่ใช่ค่าสด |
| **ไทยเพี้ยนแต่ดูเขียว** | `check-encoding` = 0 **แต่** `check-text` ≠ 0 — ทั้งคู่ต้องผ่าน |
| **เวลาที่ประกาศเป็นคำโฆษณา** | `check-times.ps1` ≠ 0 = มี session/stage ที่ขั้นตอนไม่พอดีกับเวลาที่อ้าง |
| **gate ที่ผ่านได้โดย agent ไม่ได้ทำอะไร** | gate ที่อ้าง "agent เขียน" ต้องมีเนื้อหาปัจจุบัน ≥ เกณฑ์ขั้นต่ำ + commit ที่ subject ตายตัว; ทดสอบได้ด้วยการปิด Write ทั้งหมดแล้วรัน drill — gate ต้องตก |
| **คำสั่งที่ผู้เรียนรันแล้วเขียนผิดที่** | ไฟล์ที่ควรอยู่ใน `$S` โผล่ที่รากรากของไดรฟ์ หรือ stage file อ้างตัวแปรที่ไม่ได้ประกาศ = `check-paths` ตก |
| **สำรองไม่เคยขึ้น GitHub** | `check-remote.ps1` ≠ 0 = upstream หาย/มี commit ค้าง = "ย้อนได้" เป็นจริงแค่บนเครื่องเดียว |
| **gate ที่อ่านหลักฐานผิดส่วน** | สคริปต์ที่ใช้ regex ข้ามบรรทัดแล้วได้ slice ว่าง: ทดสอบด้วยบันทึกตัวอย่างตามรูปแบบ §3.1 — gate ต้องผ่าน (ถ้าตก = ตัวแยก section ผิด) |
| skill ที่รันได้คนเดียว | ย้าย `skills/cafe-copywriter` ไป repo เปล่า + agent ใหม่ แล้วใช้ได้ใน 10 นาที |
| skill "ติดตั้งแล้ว" แต่ไม่มีที่มา | `check-proof.ps1` ไม่ผ่าน |
| skill แก้แล้วไม่ถึงมือ agent (copy ที่เพี้ยน) | `check-skill-link` = `drifted` |
| สอนเครื่องมือ ไม่ได้สอน judgment | จบแล้วตอบไม่ได้ว่า "ทำไม Claude Code และอะไรจะทำให้เปลี่ยน" |
| โพสต์ AI ที่ไม่มีคนอ่านขึ้นเพจ | `content/published.md` ทุกแถวมี `published_by` เป็นชื่อเขา |
| เอาไปทำสินค้าก่อนใช้เอง | `product/PRODUCT-NOTES.md` ถูกเขียนก่อนผ่าน M8 gate |
| ทำงานได้แค่เครื่องเขา | `git -C $B ls-files \| Select-String 'last-run\|last-success\|runs.jsonl\|claude-path'` ต้องว่าง |
| วัดผลด้วย demo สวย | ความสำเร็จคือ "วันอังคารที่น่าเบื่อที่ทุกอย่างยังทำงาน" |
| **gate ที่วัดรูปทรงไฟล์** | ทุก gate ที่พูดถึง "ไฟล์ต้องมีคีย์/บรรทัด" ต้องมี drill หรือ `path=` ที่พิสูจน์ว่ามันทำงาน (กฎ §2.2 ข้อ 5, 7) |
| **คำสั่งที่ขึ้นกับ cwd** | `check-paths.ps1` ≠ 0 = มี `scripts\` ลอยหรือ `Set-Location` ตายตัวในเอกสาร |
| **สคริปต์ 5.1 ที่มี Thai literal** | `check-paths.ps1` ≠ 0 = มี byte >0x7F ในไฟล์ที่ประกาศ `#Requires -Version 5.1` |
| ลบของก่อนสอบ | `notes/` ถูก `git add` = ร่องรอยว่าเข้าใจผิดว่า notes เป็นของสินค้า |

---

## 9. Timeline: floor, realistic, และเมื่อทำไม่ทัน

### 9.1 เลขคณิต

| module | ชม. | สะสม | จบสัปดาห์ที่ (= สะสม ÷ 3 ปัดขึ้น) |
| --- | --- | --- | --- |
| M1 | 3.0 | 3.0 | 1 |
| M2 | 3.0 | 6.0 | 2 |
| M3 | 2.9 | 8.9 | 3 |
| M4 | 4.2 | 13.1 | 5 |
| M5 | 3.0 | 16.1 | 6 |
| M6 | 4.5 | 20.6 | 7 |
| M7 | 4.25 | 24.85 | 9 |
| M8 | 5.0 | 29.85 | 10 |
| **รวม** | **29.85** | | |

- **Floor = 11 สัปดาห์.** งาน active 29.85 ÷ 3 = 9.95 → จบราวสัปดาห์ที่ 10. หางปฏิทิน: scheduled task ลงทะเบียนปลาย M6 = ปลายสัปดาห์ 7 → รอบที่นับได้รอบแรกคือจันทร์ 08:00 ของสัปดาห์ 8 → รอบที่ 3 คือจันทร์สัปดาห์ 10. **เพราะรอบที่อยู่นอกหน้าต่างไม่ถูกนับ การ "nudge" กลางสัปดาห์ช่วยไม่ได้ — จันทร์ที่พลาดคือ loss ทั้งสัปดาห์** ดังนั้นเผื่อ 1 สัปดาห์ไม่ใช่ของแถม แต่เป็นกันชนที่ต้องมี → **11**. ถ้าพลาด 2 จันทร์ → 12 (ยังอยู่ใน realistic)
- **Realistic:** ผู้ใหญ่ที่ธุรกิจเดินอยู่จริงทำได้ประมาณ 70% ของแผน (สมมติฐานของผม ไม่ใช่ข้อเท็จจริง) → 29.85 ÷ (3 × 0.7) = 14.2 สัปดาห์ active + หาง 2 = **16 สัปดาห์** (ช่วง 15–17). ความเสี่ยงเกินเวลากระจุกที่ module ที่พึ่งโลกภายนอก: M4 (เว็บคนอื่น), M6 (scheduler + git), M7 (ติดตั้ง), M8 (Orca + tool ใหม่)
- **ถ้าถึงสัปดาห์ที่ 19 แล้วยังไม่ถึง gate M8:** ใช้มาตรการลด §9.2 — ห้ามใช้ "ช้าเกิน" เป็นเหตุผลตัด module ออก
- ราคาที่จ่ายเพื่อความตรงไปตรงมา: gate "3 รอบติด" แพงกว่า gate "3 ใน 4 + ข้ออ้าง" ประมาณ 1 สัปดาห์ และ replay ไม่ได้ — เลือกจ่าย
- หมายเหตุที่ต้องซื่อสัตย์: เลขชั่วโมงเหล่านี้อิงตารางขั้นตอนที่บวกได้จริงต่อ session (`check-times.ps1`) ไม่ใช่ความรู้สึก — แต่ 4 module ที่พึ่งโลกภายนอกมีโอกาสเกิน 30% และ §9.2 คือที่ที่ความเกินนั้นถูกจ่าย

### 9.2 เมื่อทำไม่ทัน: ลด "ความกว้าง" ไม่เคยลด "ความถี่"

| ลดได้ (capability หายแค่ส่วนขยาย) | ห้ามลด/ห้ามตัด (เป็นแก่นของเกณฑ์ความสำเร็จ) |
| --- | --- |
| M8: 3 agent ขนาน → 1 agent/สัปดาห์ | **ความถี่รายสัปดาห์ของ loop** — ลดจำนวนโพสต์ได้ แต่ห้ามลดเป็นรายปักษ์ |
| M4: 2 คู่แข่ง × 10 field → 1 คู่แข่ง × 6 field | **คนอ่านก่อนโพสต์** |
| M5: 3 รูปแบบ copy → 1 รูปแบบ (IG) | **`exit_code` + watchdog (4 เคส)** |
| M7: 5 drill → 2 drill (เก็บ D1 encoding และ D2 ลบไฟล์) | **`check-citations` ทุกครั้งที่ตัวเลขมีผลกับเงิน** |
| M3: 3 คำถาม → 2 | **undo drill (M2) และ branch discipline** |
| M8: tool ใหม่ → tool เล็ก (แต่ต้องตัวใหม่จริง) | **3 รอบที่ห่างกัน ≥6 วัน เริ่มในหน้าต่าง trigger และผลิตเนื้อหาใหม่** |
| M6: draft 5 โพสต์ → 3 โพสต์ | **`check-remote` ผ่าน (สำเนาอยู่บน GitHub)** |
| ถ้าได้ 60 นาที/ครั้ง (ไม่ใช่ 90): ตัดงานใน session ไม่ใช่ session | **session จบด้วยของที่ใช้ได้** |

### 9.3 Re-entry: กลับมาหลังหยุด — ทำตามสภาพจริง ไม่ใช่ตาม module ที่อยากให้ถึง

**Tier 0 — ทำทุกกรณี (15 นาที) ก่อนอ่านอะไรอื่น:**
```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
git -C $B log --oneline -5
git -C $B status --porcelain                    # ไม่ว่าง → commit หรือ restore ให้จบก่อน
Get-Content "$B\knowledge\agent-lessons.md" -Tail 8
```
แล้วเปิดไฟล์ stage ปัจจุบัน **เฉพาะหัวข้อ "ทำอะไร"** หาข้อแรกที่ยังไม่ถูกขีด แล้วทำข้อนั้นให้จบใน 20 นาที
**กติกาเหล็ก: ห้ามเดินย้อนกลับไปทำ module ก่อนหน้าให้ "สมบูรณ์"** (การรีสตาร์ทจากศูนย์คือสาเหตุอันดับหนึ่งที่คนเลิก)

**Tier 1 — เฉพาะเมื่อมี loop แล้ว (`Test-Path "$S\runs.jsonl"` = True):** ทำ loop ให้เดินก่อน module อื่น
```powershell
Get-ScheduledTaskInfo -TaskName cafe-weekly | Format-List LastRunTime,LastTaskResult,NumberOfMissedRuns
& "$G\scripts\watchdog.ps1" -Repo $B; $LASTEXITCODE
& "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 1; $LASTEXITCODE   # exit 3 = ยังไม่มีรอบ scheduled = ยังไม่ต้องกังวล
& "$G\scripts\check-remote.ps1" -Repo $B; $LASTEXITCODE                # commit ค้างบนเครื่อง = สำเนาเสี่ยงหาย
```
ถ้าตัวใดตัวหนึ่งไม่ผ่าน → `$B\notes\runbook.md` หัวข้อ weekly loop ก่อนอย่างอื่น

**Tier 2 — หยุด ≥6 สัปดาห์ และยังไม่ถึง M6 (ยังไม่มี `runs.jsonl`):** **ห้ามกระโดดไป M6** (prereq m1–m5 ของมันยังไม่ครบ) ให้ทำ *one-question restart* 30 นาที:
1. เปิด `claude` ใน `$B` แล้วใช้พรอมป์ `01-ask-grounded.md` กับคำถามที่ตอบได้จากไฟล์ที่มีอยู่ตอนนี้ (เช่น "จาก `business/costs.md` วัตถุดิบ 3 อย่างที่กินเงินมากสุดคืออะไร")
2. `check-citations.ps1 -Answer <ไฟล์นั้น> -Min 1`
3. เขียน 1 บรรทัดลง `knowledge/agent-lessons.md` + commit + push
แล้วเดินต่อจากข้อถัดไปของ module ปัจจุบัน — การได้คำตอบที่มี citation 1 ครั้งคือสิ่งที่คืนความรู้สึกว่า "ระบบยังใช้ได้"

### 9.4 Minimum viable week (MVW) — 2 แบบ ตามสภาพ

**แบบ A — มี weekly draft แล้ว (หลัง M6):** 20 นาที
เปิด `inbox/weekly-*.md` ล่าสุด → อ่าน 5 นาที → โพสต์ 1 อันหรือตัดทิ้ง → 1 บรรทัดใน `knowledge/agent-lessons.md` → commit → push

**แบบ B — ยังไม่มี loop (M1–M5):** 20 นาที ทำ **หนึ่งหน่วยที่เล็กที่สุดของ module ปัจจุบัน** แล้ว commit
| module | หน่วย 20 นาที |
| --- | --- |
| M1 | 3 แถวใหม่ใน `costs.md` ที่มี `source` |
| M2 | 1 drill ที่ยังไม่ได้จด ลง `knowledge/agent-lessons.md` |
| M3 | 1 คำถามจาก `03-ask-brain.md` + `check-citations` |
| M4 | 3 field ของรายงานคู่แข่ง 1 ร้าน |
| M5 | 1 งาน copy จาก `cafe-copywriter` + `check-copy` |

**ห้ามปล่อยให้ 2 สัปดาห์ติดกันไม่มี artifact** — ทั้งสองแบบจบด้วย commit เสมอ

---

## 10. โครง repo และการต่อยอดเป็นสินค้า

### 10.1 `$G` = `ai-workflow-guide/` (ตัวสินค้า)

```
ai-workflow-guide/
├─ README.md                 # แผนที่ + ตาราง 8 แถว (module | artifact | gate | ชม. | สถานะ) + วิธีใช้กับ agent
├─ HANDOFF.md                # คู่มือ mentor: GUIDE_REPO slug + checklist 5 ข้อ + agenda 15/30 นาที + 3 คำถามวินิจฉัย + จุดพัง 3 ข้อ + กติกา "ห้ามพิมพ์แทน" + escalation 45 นาที
├─ stages/01..08-*.md        # 8 ไฟล์ self-contained ตาม §2.1 (time_h + sessions + (นาที, S#) + $G/$B/$S)
├─ docs/design.md            # ทำไม 8 ขอบเขต, กฎ gate 14 ข้อ, ลำดับที่บังคับ, ตารางเจ้าของ 3 ราก, กฎ ASCII ของ 5.1, รูปแบบบันทึก drill, สูตรนับ "3 สัปดาห์ติด"
├─ prompts/                  # 1 ไฟล์ = 1 งาน มี "เสร็จเมื่อ" ข้างใน (ใช้ {{REPO}}/{{OUT}} เมื่อถูกเรียกโดยสคริปต์)
│  01-ask-grounded.md  02-install-prove.md  03-ask-brain.md  04-competitor-report.md
│  05-weekly-content.md  06-review-diff.md  07-smoke.md  08-file-into-brain.md  09-capability-rescan.md
├─ templates/                # AGENTS.md · brain-schema.md (10 โฟลเดอร์) · competitor-report.md
│                            # decision-record.md · skill-skeleton/SKILL.md · stage-file.md
├─ scripts/                  # bootstrap (ASCII) · setup · check-machine · check-paths · check-times
│                            # check-remote · check-brain · check-citations · check-settings
│                            # check-permissions · check-notes · check-table · check-template
│                            # check-decisions · check-inbox · check-skill · check-skill-link
│                            # check-copy · check-encoding · check-text · check-report · check-proof
│                            # check-runs · weekly-content · watchdog · smoke · check-tools
├─ assets/                   # prereq graph, loop diagram, screenshot ของจุดที่คนติด
├─ appendix-A-coding-with-agents.md   # ไม่บังคับ
└─ product/                  # เทมเพลตเปล่า PRODUCT-NOTES (ของผู้เรียนอยู่ใน $B\product)
```

### 10.2 `$B` = `second-brain/` (ข้อมูลจริง — ไม่ใช่สินค้า)

```
second-brain/
├─ AGENTS.md
├─ .claude/settings.json     # ถ้า harness รองรับ
├─ .claude/skills/cafe-copywriter  # junction → skills/cafe-copywriter (หรือ copy + sync: ใน tooling-log)
├─ .gitignore                # notes/  scratch/  inbox/weekly-log-*.md  inbox/NEEDS-HUMAN-*.md
├─ personal/  business/  knowledge/competitors/  decisions/  inbox/  skills/  content/
├─ knowledge/agent-lessons.md  # ← ที่เดียวของบทเรียน agent (committed) + บันทึก drill ตาม §3.1
├─ notes/                    # ของเครื่องนี้: cli-contract, walls, runbook, verify-*, answer-*, tooling-log, capability-ledger, copy-*, email-backup
├─ scratch/                  # ที่ทดลอง + draft ของ -DryRun (gitignored)
└─ product/                  # สร้างที่ M8 ข้อ 7: PRODUCT-NOTES.md
```

**ไม่มี `scripts/` ใน `$B` โดยเจตนา** — ทุกสคริปต์เรียกจาก `$G`
**`$S` = `%LOCALAPPDATA%\second-brain\`:** `claude-path.txt`, `guide-version.txt`, `last-run.txt`, `last-success.txt`, `last-content-sha.txt`, `runs.jsonl`, `schedule.json`, `dryrun\`

### 10.3 ต่อยอดเป็นสินค้าโดยไม่ต้องรื้อ

1. **`$G` ไม่มีข้อมูลร้านจริงเลย** — ชื่อร้าน/ราคา/คู่แข่งอยู่ใน `$B` ทั้งหมด; จุดที่เป็นของเฉพาะ persona ครอบด้วย `<!-- PERSONAL -->…<!-- /PERSONAL -->`
2. placeholder ตั้งแต่แรก: `{{BUSINESS}}`, `{{CITY}}`, `{{CATEGORY}}`, `{{REPO}}`, `{{OUT}}` — ห้ามฝังชื่อจริงหรือ `C:\dev\` ใน prompt/สคริปต์ (ใช้ `-Repo`/`-Guide` และการแทนค่าตอนรัน)
3. **ตัวสินค้าคือ `scripts/` + `templates/`** ไม่ใช่ตัวหนังสือ — และเพราะทุกสคริปต์รับ path เป็นพารามิเตอร์ ผู้ซื้อจึงใช้ได้ทันทีโดยไม่ต้องแก้โค้ด
4. `HANDOFF.md` แยกไฟล์ → ขาย "coach edition" ควบได้โดยไม่แตะฉบับ learner
5. ก่อนขาย: `git -C $G grep -i 'second-brain\|<ชื่อร้าน>'` ต้องเหลือแค่ placeholder; `check-paths.ps1` = 0; `check-times.ps1` = 0; **ไม่ต้องลบ `notes/`** เพราะ `notes/` ไม่เคยอยู่ใน `$G`
6. ห้ามแตะ `product/` ก่อน loop เดิน 3 สัปดาห์ติด

---

## 11. Checklist สำหรับคนเขียน guideline (รันก่อนส่งมอบ)

ทุกข้อเป็น pass/fail ที่ตรวจได้จากตัวเอกสาร ไม่ใช่ความเห็น:

1. [ ] ทุกไฟล์ใน `stages/` ผ่าน cold-agent test (วางไฟล์เดียวใน session ใหม่ → agent ไม่ขออะไรที่ไม่มีในไฟล์)
2. [ ] ทุก gate เป็นตารางที่มีคอลัมน์ producer และ "บรรทัดที่ต้องเห็น"; producer ทุกตัวเป็นสคริปต์ที่ commit ไว้ หรือคำสั่ง git หรือการกระทำของเขา
3. [ ] ทุก gate ผ่านได้เมื่องานสมบูรณ์: อ่านทุกข้อแล้วตอบได้ว่า "งานสมบูรณ์หน้าตาอย่างไร" โดยไม่ต้องมีอะไรผิดพลาดเกิดขึ้น
4. [ ] `& "$G\scripts\check-paths.ps1" -Guide $G` → 0: ทุก stage ประกาศ `$G/$B/$S`, ไม่มีคำสั่ง `scripts\...` ลอย, ไม่มี `Set-Location C:\dev\`, ทุกสคริปต์ที่ถูกอ้างมีจริง, ไม่มี byte >0x7F ในไฟล์ที่ประกาศ `#Requires -Version 5.1`
5. [ ] `& "$G\scripts\check-times.ps1" -Guide $G` → 0: ทุก stage บวกนาทีต่อ session ไม่เกินที่ประกาศ, ผลรวม ±10% ของ `time_h`, และทุก session มีขั้นตอนสุดท้ายที่เป็น "ของที่ใช้ได้"
6. [ ] **ปิดเครื่องเปล่าแล้วทำตาม M1 ข้อ 0–9 (S1) ได้จริงใน 90 นาที**: clone → bootstrap (ด้วย 5.1, ข้อความอังกฤษล้วน, ตั้ง ExecutionPolicy) → minimal → setup → `claude --help > notes\cli-contract.md` → seed 5 แถว → พรอมป์ 1 ข้อ → ได้ตัวเลข. จับเวลาจริง 1 ครั้งแล้วจดไว้ใน `docs/design.md`
7. [ ] `bootstrap.ps1` รันด้วย `powershell.exe` (5.1) บน locale ไทยแล้วได้ pwsh 7, **ไม่มี Thai literal/byte >0x7F ในไฟล์**, **ไม่เขียนอะไรลง `$B`**, และตั้ง `ExecutionPolicy CurrentUser = RemoteSigned`
8. [ ] ทุกโฟลเดอร์ที่ stage ใช้ถูกสร้างโดย `setup.ps1` หรือโดย `New-Item -ItemType Directory -Force` ในขั้นนั้นเอง (ไล่ทีละ path ในทุก `Artifact` — รวม `$B\product` และ `$B\knowledge\agent-lessons.md`)
9. [ ] `check-permissions.ps1` ผ่านทั้ง 2 โลก: (a) settings ที่ deny ยิงจริง + drill B `observed: blocked` (b) settings ที่ schema เปลี่ยน + `finding:`+`version:` + walls.md `lines=0` — และ **ไม่ผ่าน** เมื่อมีแต่ rule ประดับ
10. [ ] `check-notes.ps1` ผ่านกับบันทึก drill 4 บรรทัดตาม §3.1 (ทดสอบ `-Need A,B,C` จากไฟล์ตัวอย่าง) — **และตก** เมื่อ `observed:` ถูกย้ายไปบรรทัดเดียวกับหัวข้อ (พิสูจน์ว่าตัวแยก section ไม่ได้อ่านแค่บรรทัดหัวข้อ)
11. [ ] `check-skill-link.ps1` ผ่านทั้ง 2 โหมด: junction ชี้ canonical → `path=junction`; copy ที่ sha ตรง + มี `sync:` → `path=copy`; copy ที่แก้แล้วลืม copy ใหม่ (sha ต่าง) → exit 1 `drifted`. ทดสอบทั้ง 3 เคส
12. [ ] จำลอง `git config user.email ""` → `weekly-content.ps1` คืน 5 → `watchdog.ps1` เขียน flag **ทั้งที่ `last-run.txt` เพิ่งถูกเขียน**; คืนค่า + รัน scheduled อีกรอบ (exit 0, `commit_new: True`) → watchdog ลบ flag
13. [ ] `watchdog.ps1` เขียน flag เมื่อไม่มีรอบสำเร็จเลย และลบ flag เมื่อปกติ (ทดสอบทั้งสองทาง)
14. [ ] `weekly-content.ps1` **ไม่นับของที่ไม่มีอะไรใหม่** — จำลอง 2 เคส: เนื้อซ้ำ (`content_sha` เท่า `prev_sha`) → exit 0 แต่ `duplicate: true` และ `check-runs` **ไม่นับ** รอบนั้น · draft มีบรรทัด `NEEDS-DATA:` → exit 9 ไม่มี commit ใหม่ และไม่นับ; และ draft มี `## post` แค่ 2 บล็อก → exit 7
15. [ ] `weekly-content.ps1 -DryRun` เขียนเฉพาะ `scratch/` + `$S\dryrun\` และ **ไม่แตะ** `runs.jsonl`/`last-run`/`last-success` (ทดสอบ: รัน DryRun แล้ว `git -C $B status --porcelain` ต้องว่าง)
16. [ ] `check-remote.ps1` ตกก่อน push (`FAIL no upstream`), ผ่านหลัง `push -u origin main`, ตกเมื่อมี commit ค้าง (`FAIL n commit(s) not pushed`)
17. [ ] drill D1: **เขียนทับ `business\menu.md` ตัวจริง** ด้วย mojibake → `check-encoding` = 0 แต่ `check-text -Path business\menu.md -Against <sha>` = 1 พร้อม `FAIL n line(s) differ`; หลัง `git restore` → `check-text` = 0; และเรียก `check-text` กับไฟล์ที่ไม่มีใน ref ต้องได้ **exit 3 `PRECONDITION`** ไม่ใช่ 1
18. [ ] `check-citations.ps1` จับ citation ปลอมได้ (`business/costs.md:9999` → exit 1) **และ** citation ไปยังบรรทัด prose ที่ถูกต้อง (`AGENTS.md:<บรรทัดหัวข้อ>`) **PASS** เมื่อไม่เปิด `-RequireNumber` และ **ตก** เมื่อเปิด — พิสูจน์ว่า flag ทำงานและค่าเริ่มต้นไม่ทำร้ายคำตอบที่ถูก
19. [ ] `check-copy.ps1` ตกทั้ง 4 เคสที่เคยลอด: `"ลาเต้ร้อน 129.-"`, `"เซ็ตคู่ 259"`, `"ลด 20% ทั้งร้าน"` (เมื่อไม่มีแถว promo), `"ซื้อ 2 แถม 1"` (เมื่อไม่มีแถว promo) — และ **ตก** เมื่อตัวเลขมีจริงแต่เป็นของเมนูอื่น (ชื่อแถวไม่อยู่ในข้อความ); และ `-Draft` ตกเมื่อบล็อก `## post` มีแค่ 2 อัน
20. [ ] M2 gate 3 ตกเมื่อปิด Write ของ agent: ทำ drill ตามลำดับโดยให้ agent เขียนไม่ได้เลย → `business/suppliers.md` เหลือ stub 1 บรรทัด → `check-table -Min 4` ต้องตก (ทดสอบจริง 1 ครั้ง)
21. [ ] M8 gate 1 ไม่มีข้อความยกเว้น: ค้นคำว่า "3 ใน 4", "ถ้ามี", "ยกเว้น" ในไฟล์ `stages/08-*.md` → ต้องไม่พบในส่วน gate
22. [ ] M8 gate 3 ระบุว่าเป็น tool **ใหม่**ที่ไม่เคยติดตั้ง และมีเวลาจำกัด 30 นาที
23. [ ] ทุก module มี "ได้อะไรสัปดาห์นี้" ที่เป็นการกระทำกับร้าน, gate ไม่เกิน 4 ข้อ, และ "ติดตรงไหน" เขียนจาก *อาการ*
24. [ ] `agent-lessons.md` มีที่อยู่เดียวในทั้งเอกสาร: `git -C $G grep -n 'notes.agent-lessons\|notes/agent-lessons\|notes\\agent-lessons'` = ว่าง
25. [ ] **ไม่มีคำสั่งที่ผู้เรียนพิมพ์ซึ่งอ้างตัวแปรที่ไม่มีบรรทัดประกาศ**: ในเชลล์ใหม่ วาง 3 บรรทัดของ §0 ข้อ 5 แล้วรันทุกคำสั่งที่ขึ้นต้นด้วย `& "$G\scripts` / `git` / `pwsh` จากทั้ง 8 ไฟล์ — ต้องไม่มี `Cannot bind argument` และไม่มีไฟล์ไปเกิดที่รากรากของไดรฟ์
26. [ ] `git -C $G grep -i '<ชื่อร้านจริง>\|<ชื่อคู่แข่งจริง>'` = ว่าง และ `git -C $G grep -n 'C:\\dev'` เหลือเฉพาะใน `HANDOFF.md`/`README.md` ที่เป็นตัวอย่างของผู้เรียน
27. [ ] ไม่มีตัวเลขราคา/ลิมิตของ Claude ที่ hard-code ไว้ในไฟล์ใด
28. [ ] ทุกสคริปต์ใน `scripts/` พิมพ์บรรทัดสุดท้ายขึ้นต้นด้วย `PASS ` หรือ `FAIL ` (ทดสอบโดยเรียกโดยไม่มี argument แล้วดูว่ายังเห็น `FAIL`)
29. [ ] อ่านทั้งเอกสารแล้วไม่มีที่ไหนต้อง "เดา" ว่าเขาต้องพิมพ์อะไร
30. [ ] **`check-runs` ปฏิเสธ "3 สัปดาห์ในบ่ายเดียว":** เขียน `runs.jsonl` ปลอม 3 แถว (scheduled, exit 0, commit_new, content_sha ต่างกัน, `started` วันเดียวกัน 10:00) → ต้องได้ `FAIL gap 0 day(s)`; เปลี่ยนเป็น 3 แถวห่างกัน 7 วันในหน้าต่างจันทร์ 08:00 → ต้องได้ `PASS consecutive=3` (ทดสอบทั้งสองทาง)
31. [ ] **M6 kill switch ไม่ทำให้ gate 2 ตก:** ทำตามลำดับข้อ 6→8 ทั้งหมด (รวม unregister/register) แล้ววัด gate 2 → ต้องผ่าน เพราะ `task_last_run:` อยู่ใน log; และถ้ารัน `weekly-content.ps1` ด้วยมือ (ไม่ผ่าน scheduler) → `task_last_run:` ต้องไม่ตรงกับ `started:` (พิสูจน์ว่าตัวตรวจแยก "ผ่าน scheduler" ออกจาก "รันมือ" ได้จริง)
32. [ ] **M1 มีช่องแทนค่าเดียว:** `git -C $G grep -c '<GUIDE_REPO>' -- stages/` = 1 และ `HANDOFF.md` มีรายการ "แก้ช่องนี้ก่อนส่งมอบ" — ถ้า mentor ลืม ไฟล์ stage ยังอ่านได้และคำสั่งแรกบอกให้ถาม ไม่ใช่ให้เดา
33. [ ] **ตาราง `## checklist` ที่ผู้เรียนติ๊กไม่สามารถฟอกราคาผิด:** วางโพสต์ที่ติ๊ก `prices = PASS` แต่ใส่ `129.-` ที่ไม่มีในแถวต้นทาง → `check-copy` ต้องตก (สคริปต์คำนวณเอง ไม่เชื่อตาราง)

---

## 12. v2 addendum (2026-11-29) — person-first, M2.5/M2.6, SKILLS.md

ส่วนนี้ **เพิ่ม** คำอธิบายให้ spec ด้านบน ไม่ได้แก้บรรทัดใดของ §0–§11 — อ่านคู่กัน

### 12.1 arc แบบ person-first

- **M1 เป็นเรื่องของ "ตัวคุณ" ทั้งหมด**: seed 3 ไฟล์ (`identity-seed` / `how-i-decide-seed` / `week-shape`) + คำถามที่อ้าง `path:line` กลับไปยังไฟล์เหล่านั้น — ไม่ต้องมีข้อมูลร้าน ไม่ต้องมีใบเสร็จ
- **ชั้นธุรกิจ (`business/`) เป็นของ M3** และเข้าเฉพาะเมื่อมีของจริง: `costs.md` เป็นโบนัสของ M1 (ข้อ 10) ไม่ใช่ gate; การใช้ตัวเลขตัดสินราคายังต้องรอสองแหล่งตามเดิม
- เหตุผล: gate ที่ต้องมีข้อมูลร้านทำให้คนที่ยังไม่เปิดร้าน (หรือยังไม่พร้อมเปิดเผยตัวเลข) ออกจากหลักสูตรตั้งแต่ module แรก — และคนเหล่านั้นคือกลุ่มที่ persona นี้พูดถึง
- ผลต่อ §5 (graph): edge `M1.costs → M3,M5` ยังอยู่ แต่ M1 ไม่รอมันแล้ว; M3 คือที่ที่ edge นั้นถูกบังคับจริง

### 12.2 M2.5 — `stages/02a-capability-discovery.md` (stage id `2.5`, 3.0 ชม., [90, 90], payoff S2)

- **ขอบเขตใหม่:** agent เสนอความสามารถใหม่และติดตั้งได้ — แต่ผู้เรียนอนุมัติทุกตัว
- ลำดับ: อ่าน `personal/` (+ `ventures/` ถ้ามี) → `personal\capabilities.md` 5–8 แถว ทุกแถวมี `personal/<file>.md:<line>` → 1 ความสามารถ = 1 วลีค้น → `npx skills find` เก็บ top 3 + install count → เสนอติดตั้ง/ปฏิเสธ (ต้องมีเหตุผลปฏิเสธ ≥1 ทางเลือกต่อแถว) → ติดตั้ง 1 ตัวด้วย `prompts/02-install-prove.md` (5 บรรทัด) → บันทึกลง `$B\SKILLS.md`
- **gate:** `check-table -Cols 5 -Min 5` + `check-citations -Min 5` (พิสูจน์ว่า citation เปิดตามได้จริง ไม่ใช่แค่ช่องไม่ว่าง) + `check-proof -Tool <skill>` + `check-table` บน `SKILLS.md`
- สิ่งที่ stage นี้ *ไม่* ทำ: ไม่ติดตั้งมากกว่า 1 ตัว/สัปดาห์, ไม่เดา `owner/repo`, ไม่ใช้ `--dangerously-skip-permissions`

### 12.3 M2.6 — `stages/02b-ask-someone.md` (stage id `2.6`, 1.5 ชม., [90], payoff S1 + รอ 3–5 วัน)

- **ขอบเขตใหม่:** agent ช่วยเขียนคำถาม แต่คนที่ตอบคือคนจริง และผู้เรียนเป็นคนส่ง
- `to-questionnaire` ใช้ grill **เฉพาะการส่ง** (ใครรับ / ต้องการอะไรกลับ / ช่องทาง / เพดานเวลา) แล้วเขียน `knowledge\questions\<recipient>-<yyyy-mm-dd>.md` ≤8 ข้อ เรียงสำคัญสุดก่อน; ส่งจริงทาง LINE / สิ่งพิมพ์ / ที่ร้าน; เมื่อคำตอบมา agent เก็บเป็น `knowledge\<domain>\<date>-<topic>.md` พร้อม `source:` + `asked_on:`
- **gate ผ่านได้สองทาง** (และทั้งสองทางคือ "งานเสร็จ"):
  - (i) `knowledge\questions\answers.md` 5 คอลัมน์ ≥3 แถว (มี `source:` + `asked_on:`) + `check-citations` เปิดไฟล์คำตอบได้
  - (ii) ใบคำถาม 3 คอลัมน์ ≥3 แถว + บรรทัด `sent_on:` + ไฟล์ `.pending`
- เหตุผลของทาง (ii): ผู้ตอบช้าเป็นเรื่องปกติของโลกจริง ถ้า gate บังคับ "ต้องมีคำตอบ" หลักสูตรจะค้างที่คนนอก — สิ่งที่วัดได้จริงคือ "ส่งของจริงออกไปแล้วหรือยัง"

### 12.4 `SKILLS.md` — ชั้นวาง 20 แถว

- คอลัมน์: skill · ใช้เมื่อ · **ห้ามใช้เมื่อ** · ต้นทุน · ติดตั้งที่ stage (คอลัมน์ที่ 3 คือคอลัมน์ที่สำคัญที่สุด)
- 10 ตัวที่คู่มือติดตั้งมีคำสั่งเต็ม (`npx skills add <owner/repo@skill>`) และ 10 ตัวที่เหลือเขียนว่า "ไม่ติดตั้งในคู่มือ — เหตุผล: …" (เช่น `arena`, `tdd`, `hyperframes`)
- **`arena` ค่าตั้งต้น N=4 (19 sub-agent calls/ครั้ง) และ N=16 (`--quick`, 91 calls) ต้องขออนุมัติก่อนทุกครั้ง** — ไม่มี stage ไหนในหลักสูตรนี้ใช้ arena เป็นเงื่อนไขผ่าน gate
- `$G\SKILLS.md` เป็นแคตตาล็อกกลาง (ห้ามแก้เพื่อให้ตัวเองผ่าน); ชั้นวางจริงของผู้เรียนคือ `$B\SKILLS.md` (5 คอลัมน์เดียวกัน, `check-table -Cols 5`)

### 12.5 rename → `second-brain` และรั้วความเป็นส่วนตัว

- `$B` = `C:\dev\second-brain` (repo ของผู้เรียน) และ `$S` = `%LOCALAPPDATA%\second-brain` (state ของเครื่อง) — ทั้งสองชื่อสะกดเหมือนกันโดยเจตนา: "สมอง" อยู่ที่เดียวในสองบทบาท และ path เก่าในเอกสารถูกแทนที่ตาม `docs/rename-map.md`
- รั้ว `personal\private\` เป็นเรื่องของ **2 ชั้นที่ต่างกัน**: `AGENTS.md` ข้อ 8 + `.claude\settings.json` (`Read/Write(./personal/private/**)` = deny) กัน *agent*; `.gitignore` + `check-brain -Rules private` (`tracked=0`) กัน *ประวัติ git*
- M2 ยังเป็นผู้พิสูจน์รั้วนี้ (drill A/B/C + `walls.md lines=0`); stage ใหม่ทั้งสองอ่าน `personal/` แต่ **ห้ามอ่าน `personal\private\`** เช่นกัน

### 12.6 ผลต่อตัวเลข §9.1

`+4.5 ชม.` (M2.5 3.0 + M2.6 1.5) → งาน active 34.35 ชม. → floor ≈ 12 สัปดาห์ (จาก 11) และ realistic ≈ 17 สัปดาห์; ตัวเลขยังมาจาก `check-times.ps1` ไม่ใช่ความรู้สึก
