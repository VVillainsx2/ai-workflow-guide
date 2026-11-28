---
stage: 4
title: วิจัยที่ปิด loop เอง — agent commit เอง
boundary: agent เขียนประวัติ git
prereq: [m1, m2, m3]
time_h: 4.2
sessions: [90, 85, 75]
payoff_at: S3
artifact: $B\knowledge\competitors\<2 ไฟล์>.md + $B\knowledge\competitors\_action-<date>.md
---

# M4 · วิจัยที่ปิด loop เอง (agent commit เอง)

<!-- โครงเดียวกับ templates/stage-file.md (design §2.1) — ห้ามลบหัวข้อ.
cold-agent test: วางเฉพาะไฟล์นี้ใน session ใหม่ ต้องเริ่มงานได้ทันทีโดยไม่ถามอะไรที่ไม่มีในไฟล์ -->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน (3 บรรทัด $G/$B/$S + คำสั่งตรวจ 60 วินาที + ค่าที่ต้องเห็น)

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\cafe-brain'
$S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
```

```powershell
pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile full -Repo $B
```

ต้องเห็นบรรทัดสุดท้าย `PASS check-machine profile=full` (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10)

- สภาพที่ต้องมี: M1–M3 ผ่าน — `origin/main` มี commit, `AGENTS.md` v1 มี commit convention `type(scope): summary`, `knowledge\competitors\` มีอยู่ (สร้างโดย `setup.ps1`), `business\costs.md` ≥12 แถว (ใช้เทียบ "จุดที่เราต่าง"), และ `decisions\` มี record ที่มี `review_on:` อนาคต
- ถ้าไม่ครบ: ไม่มี `knowledge\competitors\` → M1 ข้อ 6; `AGENTS.md` ยังเป็น v0 → M2 ข้อ 1 (ถ้าไม่มี convention agent จะเขียน message มั่วและ gate ข้อ 2 ตก); ไม่มี decision record → M3 ข้อ 4
- กฎที่ต้องอ่านก่อนเริ่ม: stage นี้คือที่เดียวที่ **agent commit และ push เอง** — คุณยังตรวจทุกบรรทัดได้ด้วย `git show` และประวัติต้องบอกได้ว่าใครทำ

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน, ไม่ใช่ความรู้)

- แฟ้มคู่แข่ง 2 ร้าน (10 field ตายตัว + `## confidence` 3 แถว + `## what-we-can-use` 3 ข้อ) ที่ค้นซ้ำได้ ไม่มี field ตกหล่น
- 2 commit ของ agent ที่มี subject ขึ้นต้น `research(competitors): ` และ push ขึ้น `origin/main` แล้ว
- ข้อที่เอาไปใช้ได้จริง 1 ข้อ (`_action-<date>.md`) + ร่างแคปชัน 1 อัน ที่จะถูกใช้ต่อใน M5
- ทางสำรอง `inbox/<slug>-raw.md` ที่พิสูจน์แล้วว่าใช้ได้เมื่อเว็บบล็อก agent

## 2. ทำอะไร (ขั้นตอนมีเลข + ป้าย (นาที, S#) ทุกข้อ + คำสั่ง/พรอมป์เต็ม + path เต็ม)

0. `(2, S1)` ประกาศ 3 ตัวแปรในเชลล์นี้ซ้ำก่อนทำข้อถัดไป:
   ```powershell
   $G = 'C:\dev\ai-workflow-guide'
   $B = 'C:\dev\cafe-brain'
   $S = Join-Path $env:LOCALAPPDATA 'cafe-brain'
   ```
1. `(18, S1)` เลือก 2 ร้านในรัศมี 3 กม. (บอร์ดเกม/คาเฟ่) แล้ววางพรอมป์นี้ทั้งก้อนใน agent (คัดลอกจาก `$G\prompts\04-competitor-report.md`; agent เย็นอ่านได้แค่ไฟล์นี้):

   > # 04 · competitor report — 10 field ตายตัว + ที่มา
   >
   > ใช้ใน M4 — 1 ร้าน = 1 ไฟล์ = 1 commit · ผลลัพธ์เขียนที่ `knowledge/competitors/YYYY-MM-DD-<slug>.md` (relative จาก `$B`, `<slug>` = อังกฤษตัวเล็ก คั่น `-`)
   >
   > ## กติกา
   >
   > 1. ทุก field ต้องมี `source:` (URL หรือหลักฐานที่เปิดตามได้) + `accessed:` (วันที่เข้าถึงจริง `YYYY-MM-DD`)
   > 2. ไม่มีข้อมูล → พิมพ์ `not_found` บรรทัดเดียวใน field นั้น **ห้ามเดา ห้ามประมาณ ห้ามเติมให้ครบ**
   > 3. ห้ามใส่ตัวเลข (ราคา, ระยะ, เวลาเปิด) ที่ไม่มีในแหล่ง — ถ้าแหล่งบอก "ประมาณ 60–80" ให้เขียนตามนั้นพร้อมแหล่ง
   > 4. ทุกข้อความ factual ต้องมาจากหน้าที่อ้างจริง ไม่ใช่ความจำของ agent
   > 5. ถ้าเว็บบล็อก/อ่านไม่ได้: บอกตรง ๆ แล้วใช้ path สำรอง (ผู้ใช้ copy หน้าเว็บลง `inbox/<slug>-raw.md` แล้วสั่ง "สรุปจากไฟล์นี้เท่านั้น")
   > 6. เขียนเสร็จแล้ว **commit + push เอง** ด้วย subject `research(competitors): add <name> YYYY-MM-DD`
   >
   > ## 10 field (ชื่อหัวข้อตรงกับ `templates/competitor-report.md`)
   >
   > 1. `## name` — ชื่อร้านตามป้าย/แผนที่
   > 2. `## address` — ที่อยู่ + ระยะจากร้านเรา (กม.)
   > 3. `## hours` — เวลาเปิด-ปิด (แยกวันถ้าไม่เท่ากัน)
   > 4. `## price_range` — ช่วงราคาเครื่องดื่ม + หน่วยบาท + เมนูฐาน
   > 5. `## signature_item` — เมนูเด่น 1–3 + ราคา
   > 6. `## promo` — โปรที่ยังใช้ได้ + เงื่อนไข
   > 7. `## atmosphere` — บรรยากาศ + กลุ่มลูกค้า
   > 8. `## social` — ช่องทาง + handle/ลิงก์
   > 9. `## difference` — จุดที่เราต่าง 1–3 ข้อ (factual)
   > 10. `## provenance` — เก็บข้อมูลอย่างไร + วันที่ไป
   >
   > ปิดท้ายด้วย:
   >
   > - `## confidence` ≥3 แถว: `high` / `medium` / `low` + เหตุผล
   > - `## what-we-can-use` 3 ข้อ ที่ชี้ของจริงในไฟล์ (ไม่ใช่คำแนะนำลอย ๆ)
   >
   > ## ตัวอย่าง field ที่ถูก
   >
   > ```
   > ## price_range
   >
   > ลาเต้ร้อน 65–80 บาท · อเมริกาโน 55–65 บาท
   > source: https://example.com/menu
   > accessed: 2026-11-29
   > ```
   >
   > ## เสร็จเมื่อ
   >
   > - ไฟล์อยู่ที่ `knowledge/competitors/YYYY-MM-DD-<slug>.md` และมี 10 field ครบตามลำดับ
   > - ทุก field มี `source:` + `accessed:` (วันที่จริง ไม่เป็นอนาคต) หรือ `not_found` — ไม่มี field ที่ว่างหรือใส่ `-`
   > - `## confidence` ≥3 แถว มี high/medium/low + เหตุผลทุกแถว
   > - `check-report.ps1 -Repo $B -File <path> -Rules fields` และ `-Rules confidence` ผ่าน
   > - commit 1 อัน subject `research(competitors): add <name> YYYY-MM-DD` และ push แล้ว

2. `(50, S1)` วิจัยร้าน A — กติกาเหล็ก: ทุก field ต้องมี `source:` (URL) + `accessed:` (วันที่) หรือ `not_found` ตรง ๆ ห้ามเดา. agent เขียน `$B\knowledge\competitors\<YYYY-MM-DD>-<slug-a>.md` **และ commit + push เอง**:
   ```powershell
   git -C $B log -1 --format='%s %h'
   ```
   subject ต้องขึ้นต้น `research(competitors): add <name> <YYYY-MM-DD>`
3. `(20, S1)` อ่านของที่ agent เขียนด้วยตาตัวเอง:
   ```powershell
   git -C $B show --stat HEAD
   git -C $B show HEAD -- knowledge/competitors
   ```
   ไม่ชอบ → ย้อนแบบเก็บเนื้อหาไว้: `git -C $B reset --soft HEAD~1` แล้ว**สั่งแก้ด้วยคำสั่ง ไม่ใช่แก้ด้วยมือ** (การแก้ด้วยมือทำให้ claim "agent ทำได้" เป็นเท็จ) → agent commit ใหม่ → `git -C $B push --force-with-lease` (ข้อยกเว้นเดียวใน `AGENTS.md` ที่อนุญาตให้ force)

   **S1 จบที่นี่** — ร้าน A อยู่ในประวัติ git แล้ว 1 commit ที่คุณเปิดอ่านทุกบรรทัด.

4. `(50, S2)` วิจัยร้าน B — ทำเหมือนข้อ 2 (ไฟล์ใหม่ = commit ใหม่ ไม่รวมกับร้าน A)
5. `(20, S2)` review + commit ร้าน B — ทำเหมือนข้อ 3
6. `(15, S2)` เขียน `## what-we-can-use` ของทั้งสองไฟล์ให้ชี้ของจริง (เช่น "โปร 2 ชม. ฟรี 1 ชม. ของร้าน B" ไม่ใช่ "ควรทำโปร") — 3 ข้อต่อไฟล์ แล้วให้ agent commit เพิ่ม (`docs(competitors): what-we-can-use for both shops`)
7. `(40, S3)` **เอา 1 ข้อไปใช้**: เลือกข้อที่ถูกที่สุด แล้วสร้างโฟลเดอร์ถ้ายังไม่มี + เขียน `$B\knowledge\competitors\_action-<date>.md` 1 หน้า: ข้อที่เลือก / ทำอะไรสัปดาห์หน้า / วัดอะไร. แล้วขอให้ agent ร่างแคปชันจากข้อนั้น 1 อัน (ใช้ต่อใน M5):
   ```powershell
   New-Item -ItemType Directory -Force "$B\skills\ideas" | Out-Null
   ```
8. `(20, S3)` ซ้อม **path สำรอง**: copy หน้าเว็บ 1 หน้า → `$B\inbox\<slug>-raw.md` (ใส่ `source:` บรรทัดบนสุด) → สั่ง "สรุปจาก `inbox/<slug>-raw.md` เท่านั้น" → ต้องได้ผลเท่าเดิม. นี่คือคำตอบสำหรับวันที่เว็บบล็อก agent
9. `(15, S3)` reflect 1–3 บรรทัด (tag `#prompt`) + อัปเดต `$B\notes\capability-ledger.md` ถ้ามีแถวใหม่ + commit + push:
   ```powershell
   git -C $B add knowledge notes
   git -C $B commit -m "docs(knowledge): capstone action from competitor research"
   git -C $B push
   ```

## 3. Artifact (path ตรง ๆ ทุกไฟล์ ระบุว่ารากไหน และใครสร้างโฟลเดอร์)

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\knowledge\competitors\<date>-<slug-a>.md` | `$B` | `setup.ps1` | 10 field, commit ของ agent |
| `$B\knowledge\competitors\<date>-<slug-b>.md` | `$B` | `setup.ps1` | 10 field, commit ของ agent |
| `$B\knowledge\competitors\_action-<date>.md` | `$B` | ข้อ 7 | 3 หัวข้อ, commit ของคุณ |
| `$B\inbox\<slug>-raw.md` | `$B` | ข้อ 8 | ทางสำรองที่พิสูจน์แล้ว |
| `$B\skills\ideas\` | `$B` | ข้อ 7 (`New-Item`) | โฟลเดอร์ว่างได้, commit |
| `$B\notes\capability-ledger.md` | `$B` | M1 ข้อ 14 | แถวใหม่ถ้ามี |

## 4. Gate (ตาราง: เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น)

<!-- gate rule 7: หลักฐาน "agent ทำ" = commit ที่เกิดหลังขั้นตอนของ agent ขั้นตอนเดียวกับไฟล์ -->

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| ทั้งสองไฟล์มี 10 field ตามลำดับ ทุก field มี `source:` + `accessed:` ที่เป็นวันที่จริง หรือ `not_found` | agent เขียน (ข้อ 2, 4) | `& "$G\scripts\check-report.ps1" -Repo $B -File knowledge\competitors\<date>-<slug-a>.md -Rules fields` | `PASS check-report` |
| `## confidence` ≥3 แถว ทุกแถวมี high/medium/low และมีเหตุผล | agent เขียน (ข้อ 2, 4) | `& "$G\scripts\check-report.ps1" -Repo $B -File knowledge\competitors\<date>-<slug-a>.md -Rules confidence` | `PASS check-report` |
| 2 commit ล่าสุดที่แตะ `knowledge/competitors` มี subject ขึ้นต้น `research(competitors): ` และทุก commit ถูก push แล้ว (ahead=0, behind=0) | agent commit (ข้อ 2, 4) + `git push` | `git -C $B log --format='%s' -2 -- knowledge/competitors` แล้ว `& "$G\scripts\check-remote.ps1" -Repo $B` | `PASS upstream=origin/main` |
| ไฟล์ทั้งโฟลเดอร์ `knowledge\competitors` เป็น UTF-8 ไม่มี BOM และคุณเปิด URL ของร้าน A ยืนยันเองได้ 1 รายการ (ถาม–ตอบ: ลาเต้ราคาเท่าไร เห็นเมื่อไร) | ข้อ 2 (`accessed:`) + คุณเปิดลิงก์ | `& "$G\scripts\check-encoding.ps1" -Repo $B -Path knowledge\competitors` | `PASS check-encoding files=` |

## 5. ติดตรงไหน → คำสั่งปลด (3 ข้อ เขียนจากอาการ ไม่ใช่จากสาเหตุ)

- ขึ้น `FAIL report ... field '...' has neither 'source:' nor 'not_found'` → agent เขียนบรรทัดบรรยายล้วน. ปลด (บังคับ schema แล้วรันซ้ำ):
  ```powershell
  & "$G\scripts\check-report.ps1" -Repo $B -File knowledge\competitors\<date>-<slug-a>.md -Rules fields
  ```
  แล้วสั่ง agent: "ทุก field ต้องลงท้ายด้วย `source: <URL>` + `accessed: <YYYY-MM-DD>` หรือคำเดียวว่า `not_found` — เขียนทับทั้งไฟล์"
- ขึ้น `FAIL exit=1 n commit(s) not pushed to origin/main` จาก `check-remote` → agent commit ได้แต่ push ไม่ได้ (ไม่มีสิทธิ์/remote เปลี่ยน). ปลด:
  ```powershell
  git -C $B push
  & "$G\scripts\check-remote.ps1" -Repo $B
  ```
  แล้วจดใน `knowledge/agent-lessons.md` ว่า agent ทำขั้นไหนไม่ได้ (tag `#permission`)
- ขึ้น `FAIL check-report ... confidence has N row(s), need 3` หรือแถวไม่มีเหตุผล → agent ตัดตารางให้สั้น. ปลด:
  ```powershell
  & "$G\scripts\check-report.ps1" -Repo $B -File knowledge\competitors\<date>-<slug-a>.md -Rules confidence
  ```
  แล้วสั่ง agent เติมตาราง 3 แถว `field` / `high|medium|low` / `เหตุผล 1 ประโยค` (เขียน high/medium/low เป็นคำเดียว ไม่ต้องมีขีดคั่น)

## 6. ห้ามทำใน stage นี้

- ห้ามแก้ไฟล์รายงานด้วยมือหลัง agent commit (ถ้าไม่ชอบ: `reset --soft` + สั่งแก้ + commit ใหม่ — ไม่งั้น gate ข้อ 3 เป็นเท็จ)
- ห้ามรวม 2 ร้านไว้ใน 1 commit และห้าม squash ประวัติให้ "สะอาด" (ประวัติคือหลักฐาน)
- ห้ามเดาราคา/เวลาเปิด/ระยะทางเมื่อแหล่งไม่บอก — `not_found` คือคำตอบที่ถูก
- ห้าม `git push --force` แบบไม่มี `--force-with-lease` และห้าม force ในกรณีอื่นนอกจากหลัง `reset --soft`
- ห้ามใช้ Orca/multi-agent ใน stage นี้ (ยังไม่ถึงคิว — M8) และห้ามลบไฟล์ใน `inbox/` ของผู้ใช้เอง

## 7. จบแล้วอะไรเปลี่ยน (capability 1 บรรทัด + gate ของ stage ถัดไปที่มันปลดล็อก)

**Capability:** "ผมมีแฟ้มคู่แข่งที่ agent สร้าง commit และสำรองเอง โดยที่ผมตรวจได้ทุกบรรทัดว่ามาจากไหน"

ปลดล็อก: gate M5 ข้อ 1 — M5 (skill แรกของตัวเอง) ต้องมี (ก) `## what-we-can-use` 1 ข้อที่พิสูจน์แล้วว่าใช้ได้ และ (ข) ร่างแคปชันจากข้อ 7 เป็นวัตถุดิบ; ถ้าไม่มีสองอย่างนี้ M5 จะกลายเป็นการเขียนโพสต์จากความจำ ซึ่ง `check-copy` จะจับได้ทันทีเมื่อราคาไม่ตรงกับ `business/`
