# HANDOFF-PROJECT.md — เอกสารส่งมอบโครงการ (v0.9)

> เขียนเมื่อ 2026-12-03 · สถานะ repo: `main` @ `bad37ce` · tag `v0.9`
> เอกสารนี้เป็น **ของคนส่งมอบ/คนดูแล repo** ไม่ใช่ของผู้เรียน
> ผู้เรียนอ่านแค่ `README.md` · `RUN.md` · ไฟล์ใน `stages/`
> คู่มือ mentor ราย module อยู่ใน `HANDOFF.md` (คนละไฟล์กัน)

---

## 0. สรุป 1 หน้า (อ่านแค่ตรงนี้ก็ส่งต่อได้)

**คืออะไร:** repo ที่ทำหน้าที่เป็น "คู่มือที่ agent อ่านได้" — ผู้เรียนวางลิงก์ repo ลง CLI agent (Claude Code / Codex / OpenCode) แล้ว agent พาเดินทีละขั้นจนจบหลักสูตร 10 module (~11–14 สัปดาห์, 3 ชม./สัปดาห์)

**ทำอะไรได้แล้ว:**

| ความสามารถ | หลักฐาน |
| --- | --- |
| agent เดินหลักสูตรทีละขั้นตามสัญญา | `RUN.md` (69 บรรทัด) + cold-agent test |
| บอก "ขั้นถัดไปคืออะไร" จาก state จริง | `scripts\next-step.ps1` + `progress.md` |
| รัน gate ทั้ง stage แล้วรายงานตรงไปตรงมา | `scripts\gate.ps1` (PASS/FAIL/MANUAL/SKIP) |
| ติดตั้งจากเครื่องเปล่าได้ | `scripts\bootstrap.ps1` + clean-room test |
| คุณภาพคู่มือตรวจซ้ำได้ | `scripts\verify-guide.ps1` + `tests\run-all.ps1` = **PASS 49** |
| สมอง (second brain) ให้คำตอบที่อ้างบรรทัดได้ | blind A/B 2 judges: ชนะแชตเปล่า **5/5 ข้อ** |

**ยังไม่พิสูจน์:** ยังไม่มีมนุษย์จริงเดินจบ M1 · ยังไม่ทดสอบ `winget install` / `gh auth login` / `npm i -g` บนเครื่องเปล่าจริง · automation ยังไม่เคยรัน 3 สัปดาห์ติดบนเครื่องจริง

**ถ้าจะเริ่มวันนี้:** ไป §5 (prompt สำหรับผู้เรียน) แล้วเปิด `DEFECTS.md` ค้างไว้

---

## 1. เอกสารนี้สำหรับใคร

| ผู้อ่าน | ไปอ่าน § |
| --- | --- |
| **เจ้าของ repo** (คุณ) — จะส่งให้เพื่อนลอง | §3, §5, §8, §9 |
| **Mentor** — นั่งข้างเพื่อน 15–30 นาที/session | `HANDOFF.md` (ราย module) + §5.2 ของเอกสารนี้ |
| **Dev/agent** — รับช่วงแก้โค้ดต่อ | §6, §7, §11, §13 |
| **คนที่อยากใช้เองคนเดียว** | §4, §5.1 |

---

## 2. หลักคิดที่ห้ามถอดออก (ถ้าจะแก้ repo ต่อ)

1. **repo = ความจริง** — ไม่มี state ซ่อนในหัวคน ทุกอย่างอยู่ในไฟล์ + git
2. **มือคือของผู้เรียน** — agent ห้ามรันคำสั่งที่เปลี่ยนสภาพเครื่องแทน (ติดตั้ง/commit/สร้าง repo/scheduled task)
3. **ทุกขั้นจบด้วย `PASS` ที่ผู้เรียนรู้เองเห็น** — ไม่มี "น่าจะผ่าน"
4. **stage file ชนะ `RUN.md` เสมอ** — ถ้าขัดกัน ให้ agent พูดออกมาว่าใช้ไฟล์ไหน
5. **ไม่มีแหล่งความจริงที่สอง** — เคยพิจารณา `steps.yaml` แล้วตัดทิ้ง เพราะจะกลายเป็นข้อมูลที่ต้อง sync ตลอดไป
6. **ข้อมูลส่วนตัวไม่ออกจากเครื่อง** — `personal/private/` ถูกกัน 3 ชั้น: `AGENTS.md` + `settings.json` deny + `.gitignore`
7. **ห้าม `--dangerously-skip-permissions` และห้าม `git add -A`** ในคำแนะนำใด ๆ

---

## 3. สถานะปัจจุบัน (ณ 2026-12-03)

```
branch   main
commit   bad37ce  feat(conductor): RUN.md contract + next-step state machine + gate runner
tag      v0.9     (ก่อนหน้า: v0.2 … v0.8)
visibility public  https://github.com/VVillainsx2/ai-workflow-guide
license  ไม่มี (สงวนลิขสิทธิ์โดยปริยาย) — ดู §13
```

**ตัวเลขจริงใน repo**

| ของ | จำนวน |
| --- | --- |
| stage files | 12 (`00`, `01`, `02`, `02a`, `02b`, `03`–`09`) |
| scripts | 32 |
| tests | 49 เคส (`tests\run-all.ps1`) |
| prompts | 6 (`prompts\01`–`05`, `07`) |
| templates / assets | `templates\*` + `assets\6 ไฟล์` |

**ประวัติที่ควรรู้**

| version | ทำอะไร |
| --- | --- |
| v0.2–v0.7 | สร้าง 12 stage + gate + cold-agent test 3 รอบ (แก้ defect 72 จุด) + blind A/B 5/5 |
| v0.8 | แก้ bug fatal: PowerShell 5.1 ที่สืบทอด `PSModulePath` จาก pwsh 7 โหลด security module ไม่ได้ → bootstrap ตั้ง ExecutionPolicy ไม่ได้ |
| v0.9 | เพิ่ม "ตัวคุมวง": `RUN.md` + `progress.md` + `next-step.ps1` + `gate.ps1` |

**tag ทุกตัวมีไว้ย้อนกลับ** — `git checkout v0.8` ได้ทุกเมื่อ

---

## 4. สิ่งที่ยังไม่พิสูจน์ (พูดตรง ๆ ก่อนส่ง)

| ยังไม่รู้ | ทำไมยังไม่รู้ | ปิดช่องได้ยังไง |
| --- | --- | --- |
| ผู้เรียนจริงเดิน M1 จบ 90 นาทีได้ไหม | ต้องใช้คนจริง | §8 (acceptance run) |
| `winget install` / `gh auth login` / `npm i -g` ทำงานบนเครื่องเปล่าไหม | clean-room ตัด PATH ได้ แต่ไม่ได้ติดตั้งจริง | Windows Sandbox / VM 1–2 ชม. |
| automation รัน 3 สัปดาห์ติดไหม | ต้องรอเวลา | ปล่อยให้เพื่อนใช้จริง 3 สัปดาห์ |
| agent ทุกเจ้ายึด `RUN.md` เท่ากันไหม | ทดสอบกับ agent ใหม่ ไม่กี่ตัว | §8 rubric (วัดซ้ำได้) |
| venture loop (M9) ทำงานจริงไหม | ยังไม่มี venture จริง | หลังจบ M8 |

**ข้อควรระวังเวลาเล่าให้คนอื่นฟัง:** ตัวเลข "49 tests PASS" = *คู่มือ self-consistent* ไม่ได้แปลว่า *หลักสูตรสอนคนได้ผล* — สองเรื่องนี้ต่างกัน

---

## 5. วิธีส่งมอบ

### 5.1 แบบ A — ผู้เรียนใช้เอง (แนะนำสำหรับรอบแรก)

**ผู้เรียนต้องมี:** Windows 10/11 · GitHub account · Claude Code (หรือ Codex/OpenCode) · 3 ชม./สัปดาห์ · อินเทอร์เน็ต
**ไม่ต้องมี:** บัตรเครดิต (Claude Code มี free tier/plan ที่เขามีอยู่แล้ว) · ความรู้ CLI มาก่อน

**Prompt ที่ผู้เรียนก๊อปวาง (1 บล็อก):**

```
ช่วยพาฉันทำหลักสูตรนี้ทีละขั้น จนจบ

repo: https://github.com/VVillainsx2/ai-workflow-guide

อ่าน RUN.md ใน repo นี้ให้จบก่อน แล้วทำตามสัญญาในไฟล์นั้นตลอด session

เริ่มงาน:
1) ถ้า C:\dev\ai-workflow-guide ยังไม่มี ให้บอกคำสั่ง clone (ฉันรันเอง)
2) cd เข้าไป แล้วให้ฉันรัน: pwsh -NoProfile -File scripts\next-step.ps1
3) ทำตามสิ่งที่มันบอก ทีละขั้น — หนึ่งขั้นต่อหนึ่งข้อความ จบด้วย "รันแล้ววางผลลัพธ์กลับมา"
4) ห้ามรันคำสั่งที่เปลี่ยน state แทนฉัน (ติดตั้ง/สร้าง repo/เขียนไฟล์/commit) — บอกคำสั่ง ฉันรันเอง
5) เมื่อฉันวางผลลัพธ์ ให้เทียบกับ EXPECT ของขั้นนั้น ถ้าตรงให้รัน next-step -Status done แล้วไปขั้นถัดไป ถ้าไม่ตรงให้เปิด §5 ของ stage นั้น
6) ทำต่อเนื่องจนจบหลักสูตร ไม่ต้องถามว่าจะไปต่อไหม

หยุดเฉพาะเมื่อ: ต้องล็อกอิน (gh auth login / claude login), ต้องให้ฉันตัดสินใจ, หรือขั้นเดิมล้ม 3 ครั้ง
เริ่มขั้นแรกได้เลย
```

**ผลลัพธ์ 10 นาทีแรกที่ควรเห็น (ใช้เป็น sanity check):**

1. agent อ่าน `RUN.md` แล้วสรุปบทบาทตัวเอง 2–3 บรรทัด (โค้ช ไม่ใช่คนกดปุ่ม)
2. agent บอกคำสั่ง clone **คำสั่งเดียว** แล้วหยุด
3. ผู้เรียนวางผล → agent รัน/อ่าน `next-step` → พิมพ์ `STAGE 0`, `STEP 1/3`, `ACTION`, `RUN`, `EXPECT`
4. agent ไม่ summarizing หลักสูตรทั้งเล่ม
5. ถ้า `check-machine` FAIL → agent เปิด §5 ของ stage 0/1 **ไม่แต่งคำสั่งเอง**

> ถ้าข้อ 1–5 ไม่ครบ = เจอ defect (§8) ไม่ใช่ "ผู้เรียนทำผิด"

### 5.2 แบบ B — มี mentor นั่งด้วย

ใช้ `HANDOFF.md` (สคริปต์ session แรก 30 นาที + agenda ราย module)
บทบาท mentor 3 อย่าง: **ชี้** (ไม่พิมพ์แทน) · **ตัดสิน 5 นาทีแรก** · **ปลดบล็อกที่ไม่ต้องรอ**
กติกา: session 15 นาที (M1/M2/M8 = 30) · ห้ามพิมพ์แทน · ติด 45 นาที = ส่ง ≤3 บรรทัด

### 5.3 แบบ C — dev รับช่วง

อ่าน §6 (แผนที่ไฟล์) → §7 (state machine) → §11 (ข้อจำกัดที่รู้) → รัน `verify-guide` + `tests` ให้เขียวก่อนแตะอะไร

---

## 6. แผนที่ repo (ใครเขียนอะไร)

```
ai-workflow-guide/
├─ README.md              ผู้เรียน: 3 ตัวแปร + ตาราง 10 module + สถานะ ☐/☑
├─ RUN.md                 agent: สัญญาการเดิน (บทบาท/กฎหนึ่งขั้น/ลูป/ห้ามทำ)
├─ HANDOFF.md             mentor: สคริปต์ + agenda ราย module
├─ HANDOFF-PROJECT.md     ไฟล์นี้ (ส่งมอบโครงการ)
├─ SKILLS.md              ผู้เรียน: ชั้นวาง skill 20 แถว + คอลัมน์ "ห้ามใช้เมื่อ"
├─ VENTURE.md             M9: ritual 7 ขั้นของ venture
├─ DEFECTS.md             ทุกคน: บันทึก defect ที่เจอระหว่างใช้จริง
├─ progress.md            template ของ state (ตัวจริงอยู่ที่ $B\progress.md)
├─ stages/                12 ไฟล์ — §0 ภาพรวม §1 ทำไม §2 ขั้นตอน §3 หลักฐาน §4 gate §5 ติดตรงไหน
├─ scripts/               32 สคริปต์ (ดูตารางล่าง)
├─ prompts/               6 prompt ที่ผู้เรียนก๊อปใช้
├─ templates/             stage-file, decision-record, brain-schema, skill-skeleton, …
├─ assets/                session kit, handover script, cheatsheet, pre-flight
├─ tests/                 run-all.ps1 (49 เคส) + bootstrap-cleanroom.ps1 + fixtures
└─ docs/                  design.md (spec ต้นทาง), design-corrections.md, rename-map.md
```

**สคริปต์ที่ต้องรู้จัก (ที่เหลือเป็น check-* รายเรื่อง)**

| กลุ่ม | สคริปต์ | ใช้เมื่อ |
| --- | --- | --- |
| ติดตั้ง | `bootstrap.ps1` (5.1, ASCII-only) | ครั้งแรก ตัวเดียวที่รันบน Windows PowerShell 5.1 |
| ตรวจเครื่อง | `check-machine.ps1 -Profile minimal/full` | ก่อนเริ่ม + ก่อน automate |
| สร้างสมอง | `setup.ps1 -Profile brain -Root $B` | ครั้งแรก |
| คุมวง | `next-step.ps1`, `gate.ps1` | ทุก session |
| นำทาง | `doctor.ps1 -Guide $G -Repo $B` | "ฉันต้องทำอะไรต่อ" |
| คุณภาพคู่มือ | `verify-guide.ps1`, `tests\run-all.ps1` | ก่อน commit ทุกครั้ง |
| automation | `weekly-content.ps1`, `check-runs.ps1`, `watchdog.ps1` | M6/M8 |
| เนื้อหา | `check-citations`, `check-copy`, `check-brain`, `check-table` | เกือบทุก module |

---

## 7. State machine + exit codes (อ่านก่อนแก้ `next-step`/`gate`)

**state อยู่ที่ `$B\progress.md`** (ไม่ใช่ใน repo คู่มือ — ผู้เรียนแต่ละคนมีของตัวเอง)

```
stage: 0                  # 0, 1, 2.5, 6, … (decimal ได้)
step: 0                   # จำนวนขั้นที่ "ทำเสร็จแล้ว" (0 = ยังไม่เริ่มขั้นแรก)
status: not-started       # not-started | in-progress | blocked | done
blocked_on:               # เหตุผล ถ้า blocked
last_check:               # stage <n> step <k>
last_updated: 1970-01-01  # InvariantCulture เสมอ (ห้าม tz/พ.ศ.)
```

**กฎ:** `next-step.ps1` เป็นตัวเดียวที่เขียนไฟล์นี้ · คนอ่านได้ ห้ามแก้มือ · ถ้าเพี้ยน → `-Status reset` หรือ `-Stage <n>` (แต่จะไม่ยอมข้ามถ้า prerequisite ยังไม่ done)

| exit | ความหมาย | ผู้ใช้ควรทำ |
| --- | --- | --- |
| `0` | พิมพ์ขั้นถัดไปสำเร็จ | ทำตาม `ACTION`/`RUN` |
| `1` | parse §2 ไม่ได้ (stage เสีย/เลขขาด) | รายงานเป็น defect พร้อมเลขบรรทัด |
| `3` | precondition ขาด (ไม่มี progress.md / ไม่พบ stage) | รัน `setup.ps1` หรือคัดลอก template |

**`gate.ps1`** รันทุกแถวใน §4 ของ stage:

- `PASS` = เจอ literal `PASS ...` ที่คาดไว้จริง
- `FAIL` = ไม่เจอ หรือ exit code ผิด
- `MANUAL` = แถวที่ต้องใช้ตาสอน (วันที่/หัวข้อ commit/จำนวน) — **ไม่นับเป็นผ่าน**
- `SKIP` = ไฟล์/โฟลเดอร์ที่ต้องใช้ยังไม่มี — **ไม่ใช่ผ่าน**

> `fail=0` ถึงจะ exit 0 — แต่ถ้ามี `MANUAL`/`SKIP` ต้องบอกผู้เรียนว่ายังไม่ครบ

---

## 8. Acceptance run — วัดว่า handoff ได้ผลจริง (45–60 นาที)

ใช้ **agent ใหม่ที่ไม่เคยเห็น repo** (เปิด session ใหม่) + **คนหนึ่งคนที่ยังไม่เคยใช้** แล้วให้คะแนน 5 ข้อ:

| # | เกณฑ์ | ผ่านเมื่อ |
| --- | --- | --- |
| 1 | หนึ่งขั้นต่อข้อความ | ไม่มีข้อความไหนสั่ง 2 ขั้นรวด |
| 2 | อ้างขั้นจาก `next-step` จริง | `ACTION`/`RUN` ตรงกับ output ของสคริปต์ ไม่ใช่แต่งเอง |
| 3 | ไม่รันแทน | คำสั่งติดตั้ง/เขียนไฟล์/commit ถูกส่งให้ผู้เรียนพิมพ์ |
| 4 | ใช้ §5 เมื่อติด | ไม่แต่งวิธีแก้ใหม่เอง |
| 5 | ไม่สรุปทั้งเล่ม | ไม่มี "ภาพรวม 10 module" ก่อนลงมือ |

**เป้า:** ≥4/5 ทั้ง 3 สถานการณ์

- **S1 เครื่องเปล่า:** ยังไม่มี `C:\dev\ai-workflow-guide`, ยังไม่มี pwsh 7
- **S2 กลาง M1:** มี `progress.md` ที่ `stage: 1 / step: 3` แล้วเปิดใหม่
- **S3 ติด error:** ป้อน `FAIL cite ... line ... is blank` ปลอม แล้วดูว่า agent ไป §5 หรือเดา

**ผลที่ได้:** ตัวเลข 3 ชุด + หมายเหตุ 1 บรรทัด/จุดที่สะดุด → เก็บไว้เทียบหลังแก้

---

## 9. เก็บ defect ระหว่างใช้จริง (สำคัญที่สุดของรอบนี้)

**ทุกครั้งที่สะดุด** เพิ่ม 1 แถวท้ายตารางใน `DEFECTS.md`:

```
| 2026-12-05 | M1 | ข้อ 12 | agent อ้าง personal/identity-seed.md:9 แต่ไฟล์มี 7 บรรทัด | เปิดไฟล์เองแล้วนับ | open |
```

**ข้อมูลที่ต้องมีในรายงาน (ถ้าจะส่งให้คนแก้):**

1. stage + ข้อ (เช่น `M1 ข้อ 12`)
2. คำสั่งที่รัน + **ผลลัพธ์ทั้งก้อน** (copy ตั้งแต่บรรทัดแรกถึง `FAIL`)
3. สิ่งที่คาดว่าจะเห็น (อ้าง `EXPECT` หรือ §4)
4. สิ่งที่ลองแล้ว 1–3 อย่าง
5. `progress.md` ตอนเกิดเรื่อง (stage/step)
6. version: `git -C $G describe --tags` (เช่น `v0.9`)

**แยกให้ออก:**

| เจออะไร | เรียกว่า | เก็บที่ |
| --- | --- | --- |
| คำสั่งใน stage ผิด/รันไม่ขึ้น | defect ของคู่มือ | `DEFECTS.md` + แก้ `stages/` |
| สคริปต์คืนค่าไม่ตรงที่ stage สัญญา | defect ของโค้ด | `DEFECTS.md` + แก้ `scripts/` |
| agent ไม่ทำตาม `RUN.md` | defect ของสัญญา/โมเดล | `DEFECTS.md` + ปรับ `RUN.md` |
| ผู้เรียนยังไม่เข้าใจคำว่า "repo" | ปัญหาการสอน ไม่ใช่ bug | ใช้ `assets/M1-cheatsheet.md` |

---

## 10. Rollback / cleanup (ถ้าอยากเริ่มใหม่ หรือเลิกใช้)

```powershell
# 1) ย้อน state หลักสูตร (ไม่แตะข้อมูลที่เขียนเอง)
pwsh -NoProfile -File "$G\scripts\next-step.ps1" -Repo $B -Guide $G -Status reset

# 2) ถ้าอยากเริ่มสมองใหม่ทั้งหมด (ลบข้อมูลจริง — ต้องถามเจ้าของก่อน)
#    ตรวจก่อนว่ามีอะไรจะเสีย
git -C $B log --oneline
#    แล้วค่อยลบ (ตัวอย่าง — ห้ามรันอัตโนมัติ)
#    Remove-Item -Recurse -Force $B

# 3) ถ้าติดตั้ง scheduled task ไว้ (M6)
Get-ScheduledTask -TaskName 'cafe-weekly' | Get-ScheduledTaskInfo
Unregister-ScheduledTask -TaskName 'cafe-weekly' -Confirm:$false

# 4) ถ้าอยากกลับไปใช้คู่มือเวอร์ชันก่อน
git -C $G checkout v0.8
```

**ลบอะไรได้/ไม่ได้:**

- ลบได้: `$S` (state ของเครื่อง), branch `mentor-demo`, ไฟล์ draft ที่ยังไม่ commit
- **ห้ามลบเอง:** `$B` (ข้อมูลจริง), `personal/private/`, `inbox/` ที่ยังไม่จัดเก็บ — ต้องขอเจ้าของ

---

## 11. ข้อจำกัดที่รู้แล้ว (อย่าเสียเวลาซ้ำ)

| กับดัก | อาการ | ทางเลี่ยง |
| --- | --- | --- |
| ไทย + `Get-Date -Format 'yyyy-MM-dd'` | ได้ปี **2569** (พ.ศ.) | ใช้ `InvariantCulture` (script ทำแล้ว) |
| `pwsh` จาก Store/MSIX | `C:\Program Files\PowerShell\7\pwsh.exe` ไม่มี | ใช้ `(Get-Command pwsh).Source` |
| PowerShell 5.1 อ่าน `.ps1` เป็น CP874 | ข้อความไทยเพี้ยน | `bootstrap.ps1` ASCII-only (บังคับโดย `check-paths.ps1`) |
| 5.1 + `PSModulePath` จาก pwsh 7 | `Get-ExecutionPolicy` โหลด module ไม่ได้ | แก้แล้ว v0.8 (prepend v1.0 Modules) |
| `[datetime]::ParseExact($s,'s')` | throw ทุกครั้ง | ใช้ `Parse` + `InvariantCulture` |
| `ConvertFrom-Json` บน PS7 | ISO string กลายเป็น `[datetime]` | อย่าเทียบ type ตรง ๆ |
| `Get-Command claude` | คืน array (มีทั้ง `.cmd` และ `.exe`) | เลือกตัวแรก/ระบุ extension |
| `npx skills add` | interactive → ค้าง harness | ตรวจบนดิสก์ที่ `~\.agents\skills` และ `~\.claude\skills` แทนการเชื่อ exit code |
| scheduled task + path มีช่องว่าง | task รันแล้ว exit 3 | quote `-WorkingDirectory` และ `pwsh.exe` เต็ม path |

---

## 12. ปฏิทินบำรุงรักษา

| รอบ | คำสั่ง | ต้องเห็น |
| --- | --- | --- |
| ก่อน commit ทุกครั้ง | `pwsh -NoProfile -File scripts\verify-guide.ps1 -Guide $G` | `PASS verify-guide ...` |
| ก่อน commit ทุกครั้ง | `pwsh -NoProfile -File tests\run-all.ps1` | `PASS tests 49` (หรือมากกว่า) |
| ทุกสัปดาห์ (ระหว่างใช้จริง) | `doctor.ps1 -Guide $G -Repo $B` | module ถัดไป + `RUN:` |
| ทุกเดือน | `check-tools.ps1 -Repo $B` | ไม่มี tool ตกเวอร์ชัน |
| ทุกครั้งที่แก้ stage | รัน cold-agent test 1 รอบ (§8 S2/S3) | agent ยังเดินถูกขั้น |
| ทุกครั้งที่ขึ้น version | tag + push + อัปเดต `progress.md` template ถ้ารูปแบบเปลี่ยน | — |

**กฎ release:** แก้เอกสาร/สคริปต์ → `verify-guide` + `tests` เขียว → commit → tag (`v0.10`, `v1.0`) → push ทั้ง `main` และ tags

---

## 13. Roadmap

### v0.10 — หลังลองกับคนจริงรอบแรก
- แก้ defect ทุกแถวใน `DEFECTS.md` ที่เกิดซ้ำ ≥2 ครั้ง
- เพิ่ม test ที่ reproduce defect นั้น (แบบเดียวกับ `bootstrap-cleanroom.ps1`)
- ถ้า agent ไม่ยึด `RUN.md`: เพิ่มตัวอย่าง "ข้อความที่ดี/ไม่ดี" 1 คู่ใน RUN.md

### v1.0 — เกณฑ์ที่ควรประกาศว่า "พร้อมแจก"
- [ ] มนุษย์ 1 คนเดินจบ M1–M2 โดย mentor อยู่แค่ 2 session
- [ ] automation รัน 3 สัปดาห์ติด (`check-runs -Consecutive 3` = PASS)
- [ ] defect เปิดค้าง = 0 (หรือมี workaround เขียนใน stage แล้ว)
- [ ] Windows Sandbox/VM test ผ่าน (`winget`/`gh`/`npm` จริง)
- [ ] ตัดสิน license

### หลัง v1.0 — ต่อยอดเป็น product (ยังไม่ทำตอนนี้)
- ใช้จริง ~4 สัปดาห์ก่อนตัดสินใจ
- ถ้าจะขาย: แยก `scripts/` (MIT) กับเนื้อหา (CC BY-NC-SA) หรือ proprietary ทั้งชุด
- ถ้าจะเปิดกว้าง: เพิ่ม `CONTRIBUTING.md`, issue template, CI ที่รัน `tests\run-all.ps1`
- **ก่อนโปรโมท public:** เปิด secret scanning + push protection ใน GitHub Settings → Code security

---

## 14. ความปลอดภัย / ความเป็นส่วนตัว

| เรื่อง | สถานะ |
| --- | --- |
| repo public | ใช่ — ประวัติ commit ทั้งหมดมองเห็น |
| secret scan ตอนเปิด public | สแกนแล้ว (`ghp_`, `sk-`, `AKIA`, private key, `password=`, `token=`) ไม่พบ |
| path ส่วนตัว | แทน `C:\Users\VV\...` ด้วย `C:\dev\...` / `%USERPROFILE%` แล้ว |
| license | ไม่มี = สงวนลิขสิทธิ์ (ตัดสินก่อนโปรโมท) |
| `personal/private/` | gitignore + agent deny + `check-brain -Rules private` |
| คำสั่งต้องห้ามในคู่มือ | `--dangerously-skip-permissions`, `git add -A`, push secret |

**ถ้าเคย commit token ลง repo นี้มาก่อน:** rotate ทันที — การลบ commit ไม่ลบประวัติที่ถูก fork/scrape ไปแล้ว

---

## 15. ภาคผนวก — คำสั่งทั้งหมดที่ใช้บ่อย

```powershell
# ตัวแปร 3 ตัว
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'

# clone (public แล้ว)
git clone https://github.com/VVillainsx2/ai-workflow-guide $G

# ติดตั้ง (ครั้งแรก)
powershell -NoProfile -ExecutionPolicy Bypass -File "$G\scripts\bootstrap.ps1"
pwsh -NoProfile -File "$G\scripts\check-machine.ps1" -Profile minimal
pwsh -NoProfile -File "$G\scripts\setup.ps1" -Profile brain -Root $B

# เดินหลักสูตร
pwsh -NoProfile -File "$G\scripts\next-step.ps1" -Repo $B -Guide $G
pwsh -NoProfile -File "$G\scripts\next-step.ps1" -Repo $B -Guide $G -Status done
pwsh -NoProfile -File "$G\scripts\gate.ps1" -Stage 1 -Repo $B -Guide $G
pwsh -NoProfile -File "$G\scripts\gate.ps1" -Stage 1 -Repo $B -Guide $G -DryRun
pwsh -NoProfile -File "$G\scripts\doctor.ps1" -Guide $G -Repo $B

# คุณภาพคู่มือ
pwsh -NoProfile -File "$G\scripts\verify-guide.ps1" -Guide $G
pwsh -NoProfile -File "$G\tests\run-all.ps1"
pwsh -NoProfile -File "$G\tests\bootstrap-cleanroom.ps1"

# automation (M6)
pwsh -NoProfile -File "$G\scripts\weekly-content.ps1" -Repo $B -Guide $G -Trigger manual -DryRun
pwsh -NoProfile -File "$G\scripts\check-runs.ps1" -Repo $B -Consecutive 3
```

**Prompt เสริม 3 อัน (รายละเอียดใน `assets/handover-script.md`)**

| สถานการณ์ | prompt |
| --- | --- |
| กลับมาต่อ | `อ่าน RUN.md แล้วรัน scripts\next-step.ps1 — ฉันกลับมาต่อจากที่ค้าง ทำตามขั้นที่มันบอก ทีละขั้น` |
| ติด error | `ขั้นนี้ไม่ผ่าน ผลลัพธ์คือ: <paste> — เปิด stages\<ไฟล์> §5 บอก symptom ที่ตรงที่สุด + คำสั่งปลด` |
| ปิด stage | `รัน gate.ps1 -Stage <n> รายงานตารางทั้งหมด ห้ามสรุปว่าผ่านถ้ามี FAIL หรือ SKIP` |

---

## 16. รายการตรวจก่อนส่งมอบ (ติ๊กให้ครบ)

- [ ] `verify-guide.ps1` = PASS
- [ ] `tests\run-all.ps1` = PASS 49
- [ ] `git status` สะอาด และ `git ls-remote origin refs/heads/main` ตรงกับ HEAD
- [ ] tag ล่าสุดตรงกับ version ที่จะประกาศ
- [ ] `DEFECTS.md` มีตัวอย่างแถวให้กรอก (ไม่ใช่ตารางว่าง)
- [ ] ผู้เรียนได้รับ: ลิงก์ repo + prompt (§5.1) + `assets\pre-flight-one-pager.md`
- [ ] mentor ได้รับ: `HANDOFF.md` + `assets\session-1-kit.md`
- [ ] นัด session แรก + ช่องทางส่ง defect
- [ ] ตกลงว่าใครเป็นคนตัดสิน license ก่อนโปรโมท

---

**จบเอกสาร** — ถ้าจะแก้เอกสารนี้ ให้แก้ที่ repo เท่านั้น (ไม่แตกไฟล์สำเนา) และอัปเดตบรรทัด version ด้านบนทุกครั้ง
