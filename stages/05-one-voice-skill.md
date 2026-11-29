---
stage: 5
title: เสียงเดียว: skill แรกของร้าน
boundary: agent ผลิตข้อความที่ลูกค้าเห็น และทำซ้ำได้ทุกครั้ง
prereq: [m1, m2, m3, m4]
time_h: 3.0
sessions: [90, 90]
payoff_at: S2
artifact: business/brand-voice.md + skills/cafe-copywriter/SKILL.md + content/published.md (1 แถวใหม่)
---

# M5 · เสียงเดียว: skill แรกของร้าน

<!--
โครงเดียวกับทุก stage (design §2.1) — หัวข้อครบทั้ง 8 ข้อ
cold-agent test: เปิด session ใหม่ วางเฉพาะไฟล์นี้ แล้วถาม "เธอต้องการอะไรจากผมก่อนเริ่ม"
ถ้ามันขออะไรที่ไม่มีในไฟล์ = ไฟล์ยังไม่ self-contained ห้ามเดินต่อ
-->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
& "$G\scripts\check-brain.ps1" -Repo $B -Rules all
```

ต้องเห็นบรรทัดสุดท้าย `PASS check-brain` (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10)

- สภาพที่ต้องมี: M4 ผ่าน; `$B\business\menu.md` มีตารางที่ `check-brain -Rules costs` ผ่าน (ทุกแถวมี `unit` + `source`);
  `$B\AGENTS.md` เป็น v1 (เขียนได้ใน 7 โฟลเดอร์); `$B\notes\tooling-log.md` มีอยู่ (ถ้ายังไม่มี สร้างด้วย `New-Item -ItemType File -Force`)
- ถ้าไม่ครบ: หยุดที่ M1 ข้อ 6 (โฟลเดอร์/`AGENTS.md`) หรือ M3 (ตัวเลขใน `business/`) — stage นี้ไม่ซ่อมข้อมูลร้านให้

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน ไม่ใช่ความรู้)

- โพสต์จริง 1 อันที่ขึ้นช่องทางร้านแล้ว และออกด้วยเสียงเดียวกับ 3 โพสต์ที่เขาชอบ
- 3 งานเขียน (IG / LINE / ป้ายโต๊ะ) ที่ผ่าน checklist ชุดเดียวกัน — ไม่ใช่ 3 นิสัยต่างกัน
- ตัวเลขที่ไม่มีต้นทาง (เช่น `129.-`, `259`, `ลด 20%`) หลุดถึงลูกค้าไม่ได้อีก เพราะมีสคริปต์กัน ไม่ใช่เพราะเขาระวัง

## 2. ทำอะไร

0. `(2, S1)` ประกาศ 3 ตัวแปรด้านบนซ้ำในเชลล์นี้ก่อนทำข้อถัดไป
1. `(23, S1)` เขียน `$B\business\brand-voice.md` — **ไฟล์นี้ผู้เรียนเขียนเอง ไม่มีสคริปต์ไหนสร้างให้** (โฟลเดอร์ `business\` มาจาก `setup.ps1`):
   3 โพสต์ที่เขาชอบ (วางข้อความจริง ไม่สรุป) / คำที่ห้ามใช้ / คำที่ร้านใช้ / ระดับความเป็นกันเอง 1–5 พร้อมตัวอย่าง 1 บรรทัด.
   สร้างไฟล์ตั้งต้นก่อนแล้วเติมทับ (ถ้าไม่มีไฟล์ `Set-Content` สร้างให้):
   ```powershell
   Set-Content "$B\business\brand-voice.md" -Encoding utf8NoBOM -Value @(
     '# brand-voice', '',
     '## 3 โพสต์ที่ชอบ', '- <วางข้อความจริงของโพสต์ 1>', '- <โพสต์ 2>', '- <โพสต์ 3>', '',
     '## คำที่ห้ามใช้', '- <...>', '',
     '## คำที่ร้านใช้', '- <...>', '',
     '## ความเป็นกันเอง 1-5', '3 — <ตัวอย่าง 1 บรรทัด>')
   ```
   ถ้าโพสต์จะมีโปรหรือส่วนลด ให้สร้าง `$B\business\promotions.md` **ก่อน** (ผู้เรียนเขียนเองเช่นกัน) — เพราะ `check-copy`
   ยอมรับตัวเลขก็ต่อเมื่อมันอยู่ในแถวของต้นทาง และชื่อแถวนั้นถูกเอ่ยในข้อความ:
   ```powershell
   Set-Content "$B\business\promotions.md" -Encoding utf8NoBOM -Value @(
     '| promo | terms | valid_from | valid_to |',
     '| --- | --- | --- | --- |',
     '| ลด 20% ทั้งร้าน | เฉพาะวันอังคาร | 2026-12-01 | 2026-12-31 |')
   ```
2. `(40, S1)` สร้าง skill แรก — โฟลเดอร์ต้องมีก่อนไฟล์ (agent เขียนไฟล์ในโฟลเดอร์ที่ไม่มีไม่ได้):
   ```powershell
   New-Item -ItemType Directory -Force "$B\skills\cafe-copywriter" | Out-Null
   Copy-Item "$G\templates\skill-skeleton\SKILL.md" "$B\skills\cafe-copywriter\SKILL.md" -Force
   ```
   แล้วแก้ให้ตรงเสียงร้าน โดยเนื้อหาต้องเท่ากับก้อนนี้ (≤60 บรรทัด — รายละเอียดทั้งหมดอยู่ใน `brand-voice.md`):
   ```markdown
   ---
   name: cafe-copywriter
   description: เขียนแคปชัน/โพสต์โปรโมร้านบอร์ดเกมคาเฟ่ด้วยเสียงแบรนด์ของร้าน ใช้เมื่อผู้ใช้พูดว่า เขียนแคปชัน, โปรโม, โพสต์ IG, ป้ายโต๊ะ, broadcast LINE, ตอบรีวิว
   ---

   # cafe-copywriter

   อ่าน `business/brand-voice.md`, `business/menu.md`, `business/promotions.md` ก่อนเขียนทุกครั้ง

   NEVER แต่งเมนู ราคา โปร ขนาด หรือวันที่ ที่ไม่มีในไฟล์ — ทุกตัวเลขต้องมาจากแถวใน `menu.md`/`promotions.md`
   NEVER ใช้คำอวดเกินตามรายการใน `brand-voice.md`
   NEVER ใส่ตัวเลขที่ไม่มีต้นทางลงในข้อความ (เช่น `129.-`, `259`, `ลด 20%`) ถ้าไม่พบในแถวต้นทาง
   MUST เขียนตาม schema ตายตัว: บรรทัดหัว `platform:` + `sources:` แล้ว 5 section `## hook` / `## body` / `## cta` / `## hashtags` / `## checklist`
   MUST hook 1 บรรทัด · body 2–3 บรรทัด · cta 1 บรรทัด · แฮชแท็กไม่เกินเพดานของ platform (ig 5 / line 3 / sign 0)
   MUST จบด้วยตาราง checklist 5 แถวชื่อตายตัว `tone` / `banned-words` / `prices` / `cta` / `length` ทุกแถว PASS หรือ FAIL

   ## ตัวอย่างผลลัพธ์

       platform: ig
       sources: business/menu.md, business/promotions.md

       ## hook
       <1 บรรทัด>

       ## body
       <2–3 บรรทัด>

       ## cta
       <1 บรรทัด>

       ## hashtags
       #<tag1> #<tag2>

       ## checklist
       (5 แถวตายตัว tone / banned-words / prices / cta / length — รูปแบบบรรทัดบอกไว้ใต้บล็อกนี้)

   ## ห้ามทำ

   - ห้าม publish หรือโพสต์เอง — คนที่ร้านอ่านก่อนทุกครั้ง
   - ห้ามแก้ `business/` เพื่อให้ copy ผ่าน — ข้อมูลผิดคือข้อมูลผิด
   - ห้ามแก้ไฟล์นี้ให้ยาวเกิน 60 บรรทัด — รายละเอียดไปอยู่ `brand-voice.md`
   ```
   แถว checklist ในตัวอย่างข้างบนคือ 5 บรรทัดนี้เป๊ะ ๆ: `` | tone | PASS | `` · `` | banned-words | PASS | `` ·
   `` | prices | PASS | `` · `` | cta | PASS | `` · `` | length | PASS | `` — ไม่มีคอลัมน์อื่นคั่น
3. `(10, S1)` ผูกให้ harness เห็น — ลองทางที่แน่นที่สุดก่อนเสมอ (junction ก่อน copy):
   ```powershell
   New-Item -ItemType Directory -Force "$B\.claude\skills" | Out-Null
   New-Item -ItemType Junction -Path "$B\.claude\skills\cafe-copywriter" -Target "$B\skills\cafe-copywriter"
   Test-Path "$B\.claude\skills\cafe-copywriter\SKILL.md"    # ต้องได้ True
   ```
   ถ้า junction ล้ม (path ค้าง/OneDrive/สิทธิ์) → **copy** แล้วบันทึก 2 บรรทัดใน `$B\notes\tooling-log.md`:
   ```powershell
   Copy-Item "$B\skills\cafe-copywriter\SKILL.md" "$B\.claude\skills\cafe-copywriter\SKILL.md" -Force
   $sha12 = (Get-FileHash "$B\skills\cafe-copywriter\SKILL.md" -Algorithm SHA256).Hash.Substring(0,12)
   Add-Content "$B\notes\tooling-log.md" -Encoding utf8NoBOM -Value @(
     "link: cafe-copywriter mode=copy (junction failed)",
     "sync: cafe-copywriter sha=$sha12 $((Get-Date).ToString('yyyy-MM-dd'))")
   ```
   กติกาที่ต้องเขียนในไฟล์: **copy ไม่ใช่ junction — แก้ `skills\cafe-copywriter\SKILL.md` แล้วต้อง copy ใหม่ + อัปเดต `sync:` เสมอ**
   มิฉะนั้น `check-skill-link` จะรายงาน `drifted` (นี่คือราคาของ copy และมันถูกวัด ไม่ใช่ถูกซ่อน)
4. `(15, S1)` ทดสอบงานแรก (IG caption) → `$B\notes\copy-M5-1.md` ตาม schema เป๊ะ ๆ. วางคำสั่งนี้ให้ agent:
   > ใช้ skill `cafe-copywriter` เขียน IG caption สำหรับเมนูที่ขายดีที่สุดใน `business/menu.md`
   > เขียนผลลัพธ์เป็น `notes/copy-M5-1.md` ตาม schema ของ skill (platform / sources / 5 section / checklist 5 แถว)
   > ทุกตัวเลขต้องมาจากแถวของ `business/menu.md` และต้องเอ่ยชื่อเมนูนั้นในข้อความ ห้ามแก้ `business/`
   ```powershell
   & "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-1.md      # ต้องเห็น PASS check-copy (blocks=1)
   ```

**S1 จบที่นี่** — ได้โพสต์แรกที่ผ่าน `check-copy` แล้วใน S1 (ประตูอยู่ที่ข้อ 4 ไม่ใช่รอ S2) — ของที่ใช้ได้ ไม่ใช่การเตรียมของ

5. `(25, S2)` ทดสอบอีก 2 งานด้วย skill เดิม: `platform: line` (broadcast) → `notes\copy-M5-2.md` และ `platform: sign` (ป้ายโต๊ะ) → `notes\copy-M5-3.md`
6. `(30, S2)` **A/B ที่วัดได้ ไม่ใช่ "รู้สึกต่าง"** — ปิด skill ให้ครบ *ทั้งสองที่ที่ harness อ่าน* (canonical + `.claude\skills`) สั่งงานเดิม 1 งาน เก็บผล แล้วคืนทั้งสอง:
   ```powershell
   Rename-Item "$B\.claude\skills\cafe-copywriter" 'cafe-copywriter.off'
   Rename-Item "$B\skills\cafe-copywriter\SKILL.md" 'SKILL.md.off'
   Test-Path "$B\.claude\skills\cafe-copywriter\SKILL.md"    # ต้องได้ False — นี่คือ path ที่ harness อ่านจริง
   Test-Path "$B\skills\cafe-copywriter\SKILL.md"            # ต้องได้ False (canonical หายด้วย)
   # สั่ง agent งานเดิม (ข้อ 4) แล้วเก็บเป็น notes/copy-M5-noskill.md
   Rename-Item "$B\skills\cafe-copywriter\SKILL.md.off" 'SKILL.md'
   Rename-Item "$B\.claude\skills\cafe-copywriter.off" 'cafe-copywriter'
   Test-Path "$B\.claude\skills\cafe-copywriter\SKILL.md"    # ต้องได้ True (คืนครบก่อนไปต่อ)
   & "$G\scripts\check-skill-link.ps1" -Repo $B -Name cafe-copywriter   # ต้องกลับมา PASS path=
   ```
   ทำไมต้องปิดสองที่: `check-skill-link` พิมพ์ `path=junction` หรือ `path=copy` — ในโหมด copy การย้ายแค่ `skills\...\SKILL.md`
   ไม่ทำให้ `.claude\skills\cafe-copywriter\SKILL.md` หาย และไฟล์นั้นคือไฟล์ที่ harness อ่านจริง ถ้าไม่ปิดมัน แขน A/B จะไม่พิสูจน์อะไรเลย.
   หลังคืนไฟล์ ให้รัน `check-skill-link` ซ้ำ (โหมด copy ต้องมี `sync:` ตรงกับ sha ที่คืนมา)
   ไม่ต้องมีผลต่างก็ผ่าน gate — สิ่งที่ต้องมีคือตารางเทียบ 2 ฝั่งด้วย checklist 5 ข้อเดียวกัน
7. `(20, S2)` โพสต์จริง 1 อัน (เขาอ่านก่อนโพสต์) → เติมแถวใน `$B\content\published.md`: `date | platform | file | published_by`
8. `(10, S2)` รันทั้งสามตัวแล้วแก้ตามที่มันฟ้อง (นี่คือรอบซ่อม — ถ้าผ่านหมดตั้งแต่แรก ให้ใช้เวลานี้จดว่าทำไมถึงผ่าน):
   ```powershell
   & "$G\scripts\check-skill.ps1" -Repo $B -Path skills\cafe-copywriter\SKILL.md
   & "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-1.md
   & "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-2.md
   & "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-3.md
   ```
9. `(5, S2)` reflect 1–3 บรรทัด (tag `#prompt`) ต่อท้าย `$B\knowledge\agent-lessons.md` แล้ว commit + push:
   ```powershell
   git -C $B add business skills content knowledge
   git -C $B commit -m "feat(m5): one-voice skill + first published post"
   git -C $B push
   ```

<!-- เวลา: S1 = 2+23+40+10+15 = 90/90 · S2 = 25+30+20+10+5 = 90/90 · รวม 180 = time_h 3.0 × 60 -->

## 3. Artifact

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\business\brand-voice.md` | `$B` | ข้อ 1 — ผู้เรียนเขียนเอง (`setup.ps1` สร้างโฟลเดอร์ `business\`) | committed |
| `$B\business\promotions.md` | `$B` | ข้อ 1 — `Set-Content` (`setup.ps1` สร้างโฟลเดอร์) | committed เฉพาะเมื่อมีโปร |
| `$B\skills\cafe-copywriter\SKILL.md` | `$B` | ข้อ 2 (`New-Item -ItemType Directory -Force`) | ≤60 บรรทัด, committed |
| `$B\.claude\skills\cafe-copywriter` | `$B` | ข้อ 3 (`New-Item -ItemType Directory -Force`) | junction หรือ copy ที่มี `sync:` |
| `$B\notes\copy-M5-1.md` … `-3.md` + `copy-M5-noskill.md` | `$B` | มีแล้ว (`setup.ps1`) | gitignored, gate อ่าน |
| `$B\content\published.md` | `$B` | `setup.ps1` (หัวตาราง) | 1 แถวใหม่, committed |

## 4. Gate

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| skill ≤60 บรรทัด มี `name:`/`description:` วลี trigger ≥4 และ MUST/NEVER/ห้าม ≥3 | `check-skill.ps1` อ่าน `$B\skills\cafe-copywriter\SKILL.md` ตรง ๆ | `& "$G\scripts\check-skill.ps1" -Repo $B -Path skills\cafe-copywriter\SKILL.md` | `PASS check-skill lines=` |
| harness เห็น skill จริง: junction ที่ resolve ตรง canonical (sha เท่ากัน) หรือ copy ที่ sha ตรง + มี `sync:` ใน tooling-log | `check-skill-link.ps1` (ตัดสินสองโหมด และพิมพ์ว่าทางไหน) | `& "$G\scripts\check-skill-link.ps1" -Repo $B -Name cafe-copywriter` | `PASS path=junction target=` |
| งานที่ 1–3 ผ่าน schema: 5 section เรียงถูก, hook 1 / body 2–3 / cta 1 บรรทัด, แฮชแท็กและความยาวไม่เกินเพดานของ `platform:`, ทุกตัวเลขมาจากแถวต้นทางที่ถูกเอ่ยชื่อ, checklist 5 แถว PASS (สคริปต์คำนวณราคา/ความยาวเอง) | `check-copy.ps1` อ่านไฟล์ที่ agent เขียน | `& "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-1.md` | `PASS check-copy` |
| A/B มีจริง: ไฟล์ที่ผลิตตอนไม่มี skill (`Test-Path` ของ `.claude\skills\cafe-copywriter\SKILL.md` = False ระหว่างทำ) ก็ยังถูกวัดด้วย checklist ชุดเดียวกัน (ไม่ต้องมีผลต่าง) | `check-copy.ps1` อ่าน `copy-M5-noskill.md` | `& "$G\scripts\check-copy.ps1" -Repo $B -File notes\copy-M5-noskill.md` | `PASS check-copy` |

**โบนัส (ไม่นับ):** ถาม agent "ทำไมเลือกคำนี้" แล้วดูว่ามันอ้าง `brand-voice.md` บรรทัดไหนได้ — เป็นการซ้อมก่อน M7

## 5. ติดตรงไหน → คำสั่งปลด

- ขึ้น `New-Item : Could not find a part of the path '...\.claude\skills\cafe-copywriter'` → โฟลเดอร์พ่อยังไม่มี:
  `New-Item -ItemType Directory -Force "$B\.claude\skills" | Out-Null` แล้วรัน `New-Item -ItemType Junction` ซ้ำ
- ขึ้น `FAIL copy drifted: canonical=... link=...` → แก้ `skills\...\SKILL.md` แล้วลืม copy:
  `Copy-Item "$B\skills\cafe-copywriter\SKILL.md" "$B\.claude\skills\cafe-copywriter\SKILL.md" -Force` แล้วอัปเดต `sync:` ด้วย `(Get-FileHash ...).Hash.Substring(0,12)`
- ขึ้น `FAIL ... number '129' is in no declared source row` → ตัวเลขไม่มีต้นทาง: เติมแถวใน `$B\business\menu.md` หรือ `$B\business\promotions.md`
  **หรือ** ลบตัวเลขนั้นออกจากข้อความ — สองทางนี้เท่านั้น ห้ามแก้ที่ `$G\scripts\check-copy.ps1`
- ขึ้น `FAIL ... belongs to '<item>' which the copy never names` → ตัวเลขมีจริงแต่ของเมนูอื่น: เอ่ยชื่อเมนูนั้นในข้อความ
  หรือเปลี่ยนไปใช้ราคาของเมนูที่พูดถึง
- ขึ้น `FAIL ... checklist rows must be exactly:` → ตาราง checklist ต้องมี 5 แถวชื่อ `tone` / `banned-words` / `prices` / `cta` / `length` (ไม่ใช่คำไทย และไม่มีคอลัมน์อื่นคั่น)
- skill ไม่ถูกเรียกเองตอนสั่งงาน → `description:` ต้องมีวลีที่เขาพิมพ์จริง (เช่น `เขียนแคปชัน`, `ป้ายโต๊ะ`) แล้วรัน
  `& "$G\scripts\check-skill.ps1" -Repo $B -Path skills\cafe-copywriter\SKILL.md -Phrases 'เขียนแคปชัน,โปรโม,โพสต์ IG,ป้ายโต๊ะ'` ซ้ำ

## 6. ห้ามทำใน stage นี้

- ห้าม publish เองหรือให้ agent โพสต์ — คนที่ร้านอ่านก่อนทุกครั้ง (โพสต์จริงคือการกระทำของเขา)
- ห้ามแก้ `business/` เพื่อให้ copy ผ่าน และห้ามลบตัวเลขออกจาก `menu.md` เพื่อเลี่ยง gate
- ห้ามแก้ `$G\scripts\check-copy.ps1` หรือ `check-skill*.ps1` ให้ผ่าน easier — สคริปต์คือตัววัด ไม่ใช่คู่ต่อสู้
- ห้ามเขียน SKILL.md ยาวเกิน 60 บรรทัด (รายละเอียดไป `brand-voice.md`)
- ห้ามตั้ง scheduled task หรือ automation ใน stage นี้ (ยังไม่ถึงคิว — นั่นคือ M6 และต้องมี allowlist ที่ทดลองแล้ว)

## 7. จบแล้วอะไรเปลี่ยน

**Capability:** "ผมสั่งงานเดียวได้โทนเดิมทุกครั้ง และมีสคริปต์ที่กันไม่ให้ตัวเลขที่ไม่มีต้นทาง (รวมราคาที่ไม่ใส่หน่วยอย่าง `129.-`) หลุดถึงลูกค้า"

ปลดล็อก: **gate 1 ของ M6** — draft ทุกบล็อกที่ automation ผลิตจะถูกตรวจด้วย `check-copy -Latest -Draft` ซึ่งบังคับ schema เดียวกับที่ stage นี้สร้าง;
ถ้า skill ใน stage นี้ยังไม่ผ่าน gate ข้อ 1 ของ M6 จะตกทั้งที่ตัวห่อทำงานถูก
