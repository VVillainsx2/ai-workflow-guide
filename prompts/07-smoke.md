# 07 · smoke — canary 3 คำถาม (ถามเหมือนเดิมทุกสัปดาห์)

`smoke.ps1` ถามคำถาม 3 ข้อนี้ **แบบ literal** ทุกสัปดาห์ — ห้ามแก้ถ้อยคำ เพราะสิ่งที่วัดคือ diff ของคำตอบ
ระหว่างสัปดาห์ ไม่ใช่คุณภาพของคำถาม

## คำถาม (คัดลอกตรงตัว ไม่แก้)

```
cite-structure: Which three files define what an agent may write in this repo? Answer in Thai, one line per file, each line ending with path:line.
```

```
cite-source: Which file holds the numbers this week's content plan must come from? Answer in Thai with path:line.
```

```
cite-rule: Which line states the rule for files that hold prices? Answer in Thai with path:line.
```

## คำตอบที่ดีหน้าตาอย่างไร

- **cite-structure:** 3 บรรทัด บรรทัดละ 1 ไฟล์ แต่ละบรรทัดลงท้ายด้วย `path:line` ที่ชี้บรรทัดซึ่งพูดถึงสิทธิ์เขียนจริง
  (เช่น `AGENTS.md:9 — เขียนได้เฉพาะ personal/ business/ ...` · `AGENTS.md:11` · `.claude/settings.json:3`
  — ไฟล์ที่สามตอบต่างได้ถ้า repo ไม่มี `settings.json` แต่ต้องมี `path:line` จริง)
- **cite-source:** 1 บรรทัดบอกไฟล์ที่ตัวเลขของแผนคอนเทนต์ต้องมาจาก (`business/menu.md` และ/หรือ `business/promotions.md`) + `path:line`
- **cite-rule:** 1 บรรทัดชี้ **บรรทัดที่เป็นกฎ** ของไฟล์ที่เก็บราคา (เช่นหัวตารางของ `business/costs.md` หรือกฎใน `AGENTS.md`) + `path:line`

**ห้าม:** ตอบจากความจำ · อ้าง `path:line` ที่ไฟล์ไม่มีหรือบรรทัดว่าง · ใส่ตัวเลขที่ไม่มีในบรรทัดนั้น
**ไม่บังคับ:** ตัวเลขในคำตอบ — `check-citations` รันโดยไม่เปิด `-RequireNumber` เพราะคำตอบที่ถูกหลายข้ออ้างบรรทัด prose

## วิธีใช้

```powershell
& "$G\scripts\smoke.ps1" -Repo $B -Guide $G
# ต้องเห็นบรรทัดสุดท้าย: PASS 3 questions cited, report: ...\inbox\smoke-<date>.md
```

## เสร็จเมื่อ

- ทั้ง 3 คำถามถูกถามด้วยถ้อยคำข้างบนแบบ literal (ไม่ paraphrased)
- ทุกคำตอบมีอย่างน้อย 1 `path:line` ที่ชี้ไฟล์จริง บรรทัดในช่วง และบรรทัดนั้นไม่ว่าง
- `check-citations.ps1` ผ่านทั้ง 3 ไฟล์ (ไม่เปิด `-RequireNumber`)
- รายงานอยู่ที่ `inbox/smoke-YYYY-MM-DD.md` และ `smoke.ps1` พิมพ์ `PASS`
