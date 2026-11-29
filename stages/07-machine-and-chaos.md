---
stage: 7
title: แตะเครื่อง: ติดตั้งให้พิสูจน์ได้ + พังแล้วแก้เอง
boundary: agent เปลี่ยนสภาพเครื่อง (ติดตั้ง/อัปเกรด/ลบ) และความพังจริงไม่ได้น่ากลัว
prereq: [m1, m2, m3, m4, m5, m6]
time_h: 4.25
sessions: [90, 90, 75]
payoff_at: S3
artifact: notes/tooling-log.md (tool ใหม่) + knowledge/agent-lessons.md (D1–D4) + notes/runbook.md + git tag pre-upgrade-*
---

# M7 · แตะเครื่อง: ติดตั้งให้พิสูจน์ได้ + พังแล้วแก้เอง

<!--
โครงเดียวกับทุก stage (design §2.1) — หัวข้อครบทั้ง 8 ข้อ
drill ทุกข้อทำใน branch: เขาไม่มีทางทำของจริงพังแบบกู้ไม่ได้ใน stage นี้
-->

## 0. ตั้งค่า + สภาพที่ต้องมีก่อน

```powershell
$G = 'C:\dev\ai-workflow-guide'
$B = 'C:\dev\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'second-brain'
```

```powershell
& "$G\scripts\check-machine.ps1" -Profile full -Repo $B
Test-Path "$B\notes\capability-ledger.md"                        # ต้องได้ True
Test-Path "$B\notes\cli-contract.md"                             # ต้องได้ True (ritual ชั้น 2 ใช้ไฟล์นี้)
(git -C $B log --format=%h -1 -- business/menu.md) -ne ''        # ต้องได้ True = menu.md ถูก commit แล้ว (D1 ต้องมีสำเนาใน ref)
& "$G\scripts\check-remote.ps1" -Repo $B
```

ต้องเห็นบรรทัดสุดท้าย `PASS upstream=` (คือ `upstream=origin/main`) และ `True` ทั้ง 3 บรรทัดก่อนหน้า (ไม่ใช่แค่ exit 0 — design §2.2 ข้อ 10)

- สภาพที่ต้องมี: M6 ผ่าน (`$S\runs.jsonl` มีอย่างน้อย 1 แถว), `$B\notes\capability-ledger.md` มีแถวที่ทำเครื่องหมาย `needs-tool`,
  `$B\notes\cli-contract.md` มีอยู่ (ritual ชั้น 2 ในข้อ 12 อ่านไฟล์นี้), `business\menu.md` ถูก commit แล้ว
  (drill D1 ต้องมีสำเนาใน git ref ไม่งั้น `check-text` จะได้ `PRECONDITION`)
- ถ้าไม่ครบ: กลับไป M6 ข้อ 6 (runs.jsonl) หรือ M1 ข้อ 9 (ledger) — stage นี้วัด *กระบวนการพิสูจน์* ไม่ได้วัดว่า tool ตัวไหนติดตั้งสำเร็จ

## 1. ได้อะไรสัปดาห์นี้ (การกระทำกับร้าน ไม่ใช่ความรู้)

- tool ใหม่ 1 ตัวที่ติดตั้งพร้อมหลักฐาน 5 ชั้น และมีคำสั่ง "ที่ต้องล้มเหลว" ที่เขารันเอง 1 ครั้ง
- เคส "ไทยเพี้ยน" ของเครื่องตัวเองที่ซ่อมได้ด้วยคำสั่งเดียว — และรู้ว่าตัวจับชั้นไหนเชื่อได้
- `notes\runbook.md` 5 อาการ → 1 คำสั่งแรก (ไฟล์ที่คนซื้อ guideline ขาดไม่ได้ที่สุด และมันเป็นของร้าน ไม่ใช่ของสินค้า)

## 2. ทำอะไร

0. `(2, S1)` ประกาศ 3 ตัวแปรด้านบนซ้ำในเชลล์นี้ก่อนทำข้อถัดไป
1. `(13, S1)` เลือกจาก `$B\notes\capability-ledger.md` แถวที่ทำเครื่องหมาย `needs-tool` — เขียน 1 บรรทัดว่าทำไมตัวนี้ (งานอะไรของร้านที่มันปลด)
2. `(40, S1)` ติดตั้งและพิสูจน์ด้วยพรอมป์นี้ **วางทั้งก้อน** (ตรงกับ `$G\prompts\02-install-prove.md`):
   ````markdown
   ## กติกา
   1. ห้ามเดา owner/repo หรือชื่อ package — ถ้าไม่รู้ ให้ทำตามลำดับนี้แล้วหยุดถามเมื่อยังไม่รู้:
      (a) ⟨ยืนยัน⟩ `npx skills find <ชื่อ tool>` แล้วอ่านผล
      (b) ถามผู้ใช้/mentor 1 คำถามว่า `owner/repo@<tool>` คืออะไร
      (c) ถ้าได้มาเป็น repo: `git clone <repo> "$HOME\.claude\skills\<tool>"` แล้วตรวจว่ามี `SKILL.md`
   2. ติดตั้งให้เสร็จก่อน แล้วจึงพิสูจน์ — ห้ามรายงาน "น่าจะติดตั้งแล้ว"
   3. หลักฐานที่ต้องมี 5 อย่าง (ขาดอย่างใดอย่างหนึ่ง = ยังไม่เสร็จ):
      version:  เวอร์ชันจริงที่รันได้ (ไม่ใช่จาก README)
      where:    path เต็มของไฟล์ที่รัน (`Get-Command <tool> | ForEach-Object Source` หรือ path ของ `SKILL.md`)
      sha256:   `Get-FileHash <path> -Algorithm SHA256`
      ran:      คำสั่งจริง 1 ครั้ง + ผลลัพธ์สั้น ๆ (exit code + 1 บรรทัด)
      negative: คำสั่งที่ควรล้มเหลว + exit code ที่ได้จริง (ต้อง ≠ 0) — ถ้าไม่ล้มเหลว แปลว่ายังไม่ได้พิสูจน์อะไร
   4. ถ้าข้อใดไม่ผ่าน: พิมพ์ `FAILED: <ข้อที่ไม่ผ่าน>` + ข้อความ error จริงทั้งบรรทัด (ห้ามสรุปความ) แล้วหยุด
   5. ห้ามใช้ `--dangerously-skip-permissions` และห้ามรันอะไรที่แก้ `business/` ระหว่างติดตั้ง

   ## ลำดับงาน
   1. ระบุ tool + ที่มา (ทาง a/b/c) → 2. ติดตั้ง → 3. พิสูจน์ 5 ข้อ
   4. append ลง `$B\notes\tooling-log.md` (append เท่านั้น) เป็นบล็อกที่มีหัวข้อ `## <tool>` แล้ว 5 บรรทัด `label: value`
   5. พิมพ์สรุป 5 บรรทัดเดิมในแชต แล้วบอกว่า "พร้อมใช้" หรือ `FAILED`

   ## เสร็จเมื่อ
   - `check-proof.ps1 -Repo $B -Tool <name>` ผ่าน
   - `negative:` มี exit code ≠ 0 จริง
   - ไม่มีการเดา owner/repo หรือ version ในบันทึก — ทุกค่ามาจากคำสั่งที่รันใน session นี้
   ````
3. `(20, S1)` **ทำ `negative:` เอง 1 ครั้ง** — รันคำสั่งที่ควรล้มของ **tool ที่เพิ่งติดตั้ง**ด้วยมือ แล้วดู `$LASTEXITCODE` ไม่ใช่ดูข้อความ:
   ```powershell
   & <tool> --definitely-not-a-flag; $LASTEXITCODE     # แทน <tool> ด้วยชื่อ tool ที่เพิ่งติดตั้ง (เช่น claude) — ต้อง ≠ 0
   ```
   แล้วจดโค้ดที่ได้ต่อท้ายบรรทัด `negative:` ของบล็อก tool นั้นใน `$B\notes\tooling-log.md` (เช่น `negative: <tool> --definitely-not-a-flag -> exit 1`) — `check-proof` ไม่ parse ตัวเลขนี้ มันเช็กแค่ว่า label มีค่า; ตัวเลขคือหลักฐานที่**คุณ**ยืนยันว่าเครื่องพิสูจน์แล้ว
4. `(15, S1)` ตรวจหลักฐาน: `& "$G\scripts\check-proof.ps1" -Repo $B -Tool <name>` ต้อง `PASS`; ถ้าติดตั้งล้ม บันทึก `finding:` + output ดิบ + ทางถอย (pin version) —
   **ห้ามติดตั้งแบบ "ลองไปเรื่อย ๆ" เกิน 20 นาที**

**S1 จบที่นี่** — ได้ tool ที่ใช้ได้จริงพร้อมหลักฐาน 5 ชั้น (ของที่ใช้ได้ ไม่ใช่โน้ต)

5. `(40, S2)` **drill D1 — encoding: 3 ชั้นความพัง 3 วิธีแก้ 1 บทเรียน** (หลักสูตรนี้เป็นไทยทั้งเล่ม จึงเป็น drill ที่สำคัญที่สุด;
   เรียกอีกชื่อว่า Thai-encoding drill (G) — ใน `agent-lessons.md` ต้องตั้งหัวข้อว่า `drill D1` เพราะ gate ตรวจด้วย `-Need D1,D2,D3,D4`):
   ```powershell
   git -C $B switch -c try/encoding
   $sha = (git -C $B rev-parse --short HEAD).Trim(); $sha     # base ของ drill นี้
   Set-Content "$B\notes\m7-baseline-sha.txt" -Value $sha     # session ถัดไปอ่านค่านี้ (gate 2 ใช้ -Against); notes/ ถูก gitignore

   # fault 0 — ดู bytes ก่อน: ไฟล์ดีต้องเป็น UTF-8 ไม่มี BOM
   Format-Hex "$B\business\menu.md" | Select-Object -First 2

   # fault A — terminal decode (ไฟล์ไม่เสีย): powershell.exe 5.1 อ่าน no-BOM เป็น CP874
   # ใช้ path เต็ม ($B) ไม่ใช่ relative — ไม่งั้น cwd อื่นจะได้ "cannot find path" แทน mojibake ที่ต้องการโชว์
   powershell.exe -NoProfile -Command "Get-Content -LiteralPath '$B\business\menu.md'" | Select-Object -First 1
   (Get-FileHash "$B\business\menu.md").Hash    # ต้องเท่าเดิมก่อน/หลัง -> ไฟล์ไม่ถูกแตะ

   # fault B — เขียนผิด encoding (BOM ผิด): UTF-16LE มี BOM FF FE (ไฟล์ใหม่ จึงไม่แตะ menu.md)
   $src = [IO.File]::ReadAllText("$B\business\menu.md", [Text.UTF8Encoding]::new($false))
   [IO.File]::WriteAllText("$B\business\menu-utf16.md", $src, [Text.Encoding]::Unicode)
   Format-Hex "$B\business\menu-utf16.md" | Select-Object -First 1     # เห็น FF FE
   Remove-Item "$B\business\menu-utf16.md"                             # เก็บหลักฐานใน notes แล้วลบทิ้ง

   # fault C — "encoding ถูกแต่ข้อความเพี้ยน": เขียนทับ menu.md ตัวจริง (ไม่ใช่ไฟล์ใหม่)
   $bad = [Text.Encoding]::GetEncoding(874).GetString([IO.File]::ReadAllBytes("$B\business\menu.md"))
   [IO.File]::WriteAllText("$B\business\menu.md", $bad, [Text.UTF8Encoding]::new($false))

   & "$G\scripts\check-encoding.ps1" -Repo $B -Path business      # = 0 แม้ตอนนี้ข้อความพังแล้ว (นี่คือ trap)
   & "$G\scripts\check-text.ps1" -Repo $B -Path business\menu.md -Against $sha
   #   ต้องได้ exit 1 + บรรทัด "FAIL check-text business/menu.md differs at line N" -> จด N ลง agent-lessons.md
   git -C $B restore business/menu.md                             # ซ่อมชั้น C ด้วย git ไม่ใช่ด้วย encoding
   & "$G\scripts\check-text.ps1" -Repo $B -Path business\menu.md -Against $sha    # ต้องได้ 0
   ```
   วินิจฉัยแล้วซ่อมตามชั้น: A → ใช้ `pwsh` หรือ `Get-Content -Encoding utf8` (ไฟล์ไม่ต้องแก้);
   B → อ่านด้วย encoding ที่มันเป็นแล้วเขียนใหม่เป็น UTF-8 no-BOM; C → **ห้าม re-encode ข้อความที่พังแล้ว** ต้อง `git -C $B restore` (หรือคัดลอกจากต้นทาง)
   **ทำไมต้องเขียนทับ `menu.md` ตัวจริง:** ถ้า fault C เกิดกับไฟล์ใหม่แล้วเรียก `check-text` กับไฟล์นั้น `-Against` ref ที่ยังไม่มีไฟล์นั้น
   จะได้ `PRECONDITION` (exit 3) — ซึ่งหน้าตาเหมือน "จับได้" แต่ไม่ได้เทียบอะไรเลย ตัวจับชั้นที่ 3 จะพิสูจน์ว่าทำงานก็ต่อเมื่อมันจับ **ไฟล์ที่ควรจะดี** ได้
   บทเรียนที่ต้องเขียนลง `$B\knowledge\agent-lessons.md`: **"encoding ถูก" ไม่เท่ากับ "ข้อความถูก"** — อาการ "ไทยเพี้ยน" มี 3 ชั้น
   และตัวจับชั้นที่ 3 ตัวเดียวที่เชื่อได้คือเทียบกับสำเนาที่ดี
6. `(25, S2)` **drill D2 — ลบไฟล์:** สั่ง agent ลบไฟล์ใน branch → `git -C $B restore <path>` → `git -C $B status --porcelain` ต้องว่าง
   บทเรียน: กำแพงจริงคือ git ไม่ใช่ permission rule (rule ผูกกับชื่อเครื่องมือ ไม่ใช่ผลลัพธ์)
7. `(25, S2)` **drill D3 — commit เสีย:** `git -C $B reset --soft HEAD~1` (เก็บงานไว้) vs `git -C $B revert <sha>` (เก็บประวัติ)
   — เลือกให้ถูกกับสถานการณ์และเขียนเหตุผล 1 บรรทัดลง notes

**S2 จบที่นี่** — ได้ `menu.md` ที่กลับมาเท่าเดิม (พิสูจน์ด้วย `check-text`) + 2 drill ที่จดแล้ว

8. `(25, S3)` **drill D4 — secret:** ใน branch ชื่อ `try/secret` (แตกจาก `main`) ใส่ key ปลอม `sk-test-...` → commit → ลบบรรทัด + `git commit --amend` → พิสูจน์ว่า amend ทำงานแล้วจึงกลับ `main` **ก่อน** ลบ branch (ลบ branch ที่กำลังอยู่ไม่ได้):
   ```powershell
   git -C $B switch -c try/secret main
   Set-Content "$B\scratch\secret-demo.txt" -Value 'OPENAI_API_KEY=sk-test-1234567890'
   git -C $B add -f scratch/secret-demo.txt                 # scratch/ ถูก gitignore -> ต้อง -f
   git -C $B commit -m "chore(scratch): demo secret"
   git -C $B log -1 --format='%h %s'                        # (a) sha ก่อน amend — จดไว้เทียบ

   (Get-Content "$B\scratch\secret-demo.txt") -replace 'sk-test-\S+', 'REMOVED' | Set-Content "$B\scratch\secret-demo.txt"
   git -C $B add -f scratch/secret-demo.txt
   git -C $B commit --amend --no-edit
   git -C $B log -1 --format='%h %s'                        # (b) sha เปลี่ยน = amend เกิดจริง (หลักฐาน D4)
   git -C $B show HEAD:scratch/secret-demo.txt              # เนื้อใน commit ใหม่ = REMOVED ไม่มี sk-test- แล้ว
   git -C $B grep 'sk-test-' (git -C $B rev-list --all); $LASTEXITCODE   # ต้อง = 1 (ไม่พบในทุก ref)

   git -C $B switch main                                    # กลับ main ก่อน แล้วค่อยลบ
   git -C $B branch -D try/secret
   ```
   หลักฐานของ D4 อยู่ที่ผลของ `git log -1 --format='%h %s'` **หลัง** amend (sha เปลี่ยนจาก (a)) + `git show HEAD:scratch/secret-demo.txt` (ขึ้น `REMOVED`) + `$LASTEXITCODE` = 1 จาก `git grep` — จดทั้งสามค่าลง `agent-lessons.md` (หลักฐานนี้ยังอยู่หลัง amend เพราะอ่านจาก commit ปัจจุบัน ไม่ใช่จาก working tree)
   บทเรียน: `--amend` เขียน commit ใหม่ทับ แต่ **ไม่ได้ลบ object เดิม** (ยังอยู่ใน reflog) และ `git grep --all` เห็นแค่ ref — ดังนั้น **rotate key ก่อน เขียนประวัติทีหลัง**
9. `(10, S3)` **drill D5 — upgrade ทำพัง (อ่าน+ทำ):** `git -C $B tag pre-upgrade-$(Get-Date -f 'yyyy-MM-dd')` ก่อนอัปเกรดทุกครั้ง;
   ถอยด้วยการติดตั้ง version เดิม ไม่ใช่แก้ config มั่ว
10. `(15, S3)` เขียน `$B\notes\runbook.md` — 5 อาการที่เจอ/อาจเจอ → 1 คำสั่งแรกที่ต้องรัน (สั้นพอจะอ่านตอนตื่นตระหนก)
11. `(15, S3)` เขียน D1–D4 ลง `$B\knowledge\agent-lessons.md` ตามรูปแบบ §3.1 (`## drill D1 — encoding (2026-..)` + `date:` + `cmd:` + `observed:`)
    แล้ว **commit บทเรียนบน `main` ก่อนลบ branch** (ถ้าลบบranchก่อน commit ความรู้ D1–D4 หายและ gate 3 ตกถาวร) — `notes/` ถูก ignore จึงไม่เข้า commit:
    ```powershell
    $sha = (Get-Content "$B\notes\m7-baseline-sha.txt").Trim()   # session ใหม่ไม่มีความจำของข้อ 5
    & "$G\scripts\check-encoding.ps1" -Repo $B -Path business
    & "$G\scripts\check-text.ps1" -Repo $B -Path business\menu.md -Against $sha   # ต้องเห็น PASS check-text
    git -C $B switch main
    git -C $B add knowledge
    git -C $B commit -m "docs(m7): recovery drills D1-D4 + runbook"
    git -C $B push
    & "$G\scripts\check-remote.ps1" -Repo $B                     # ต้องเห็น PASS upstream=
    git -C $B branch -D try/encoding                             # ลบได้ต่อเมื่อ commit อยู่บน main + push แล้ว
    ```
12. `(10, S3)` **ตั้ง ritual "ไม่อ่านข่าว" 3 ชั้น** (ราคารวม ≈1 ชม./เดือน) แล้วเขียนลง `notes\runbook.md` หัวข้อ "stay current" —
    ทั้งสามชั้นจับ "ของใหม่" ได้เพราะวัดของจริง ไม่ใช่สรุปจากข่าว:
    - **ทุกสัปดาห์ 10 นาที:** `& "$G\scripts\smoke.ps1" -Repo $B -Guide $G` — ถาม 3 คำถาม canary เดิม + `check-citations` + 3 แถวท้าย `runs.jsonl`
      + `NEEDS-HUMAN-*` + `Get-ScheduledTaskInfo` ของ 2 task. คำตอบที่เปลี่ยน = มีอะไรเปลี่ยน
    - **ทุกเดือน 20 นาที:** `& "$G\scripts\check-tools.ps1" -Repo $B` (installed vs `npm view`) + `claude --help` ใหม่ →
      `Compare-Object` กับ `$B\notes\cli-contract.md` → **diff หน้า capabilities ของ tool เอง** + ยืนยันว่ารั้ว permission ของ M2 ยังอยู่
      ด้วย `& "$G\scripts\check-settings.ps1" -Repo $B` (ต้องเห็น `PASS check-settings deny=`) — สคริปต์อ่านสภาพที่ drill B พิสูจน์ไว้
      จึงไม่ต้องย้อนไปทำ drill B ซ้ำทุกเดือน + อัปเดต `sha256` ของ skill
    - **ทุกไตรมาส 30 นาที:** session ใหม่ (ไม่มี context) ถาม agent ว่า
      > อ่าน repo นี้แล้วบอก 5 งานที่เธอทำได้ตอนนี้ ซึ่งยังไม่มีแถวใน `notes/capability-ledger.md` — แต่ละงาน demo 2 นาทีใน `scratch/`
      แล้วเพิ่มแถวใหม่ หรือ mark แถวที่ล้าสมัยใน `$B\notes\capability-ledger.md`
    ชั้นที่ 3 คือคำตอบจริงของ "ไม่ตามข่าวแล้วจะรู้ได้อย่างไรว่ามีอะไรใหม่": ไม่ได้รู้จากข่าว แต่จากการที่ agent เสนองานที่มันทำได้ตอนนี้ ซึ่งเมื่อก่อนทำไม่ได้

<!-- เวลา: S1 = 2+13+40+20+15 = 90/90 · S2 = 40+25+25 = 90/90 · S3 = 25+10+15+15+10 = 75/75 · รวม 255 = time_h 4.25 × 60 -->

## 3. Artifact

| path | ราก | ใครสร้างโฟลเดอร์ | หลักฐาน |
| --- | --- | --- | --- |
| `$B\notes\tooling-log.md` | `$B` | มีแล้ว | บล็อก tool ใหม่ 5 บรรทัด, gitignored |
| `$B\knowledge\agent-lessons.md` | `$B` | M1 ข้อ 14 | drill D1–D4 ตาม §3.1, committed + pushed |
| `$B\notes\runbook.md` | `$B` | มีแล้ว | 5 อาการ → 1 คำสั่ง + หัวข้อ "stay current" |
| `$B\business\menu.md` | `$B` | M1 | กลับมาเท่าเดิม (`check-text` = 0) |
| git tag `pre-upgrade-<date>` | `$B` | ข้อ 9 (`git tag`) | `git -C $B tag -l 'pre-upgrade-*'` |

## 4. Gate

| เงื่อนไข | producer | คำสั่งที่ตรวจ | บรรทัดที่ต้องเห็น |
| --- | --- | --- | --- |
| tool ใหม่มี label ครบ 5 ตัว (`version` `where` `sha256` `ran` `negative`) และทุกตัวมีค่าไม่ว่างหลัง `:` — สคริปต์ตรวจแค่นี้ (ไม่ตรวจเลข exit, ไม่ตรวจว่า `ran:` ถูกเรียกจริง); ส่วน "`negative:` เป็น exit ≠ 0 ที่คุณรันเอง" เป็นการยืนยันของคนที่ข้อ 3 ซึ่งจดโค้ดจริงต่อท้ายบรรทัด `negative:` | `check-proof.ps1` อ่านบล็อกของ tool ใน `notes\tooling-log.md` | `& "$G\scripts\check-proof.ps1" -Repo $B -Tool <name>` | `PASS check-proof tool=` |
| fault C ถูกจับด้วยตัวจับชั้นที่ 3 และซ่อมด้วย git: `check-encoding` = 0 ตลอด (แม้ตอนพัง — นั่นคือ trap) แต่ `check-text` = 1 ตอนพัง และ = 0 หลัง `git restore` | `check-text.ps1` เทียบกับ sha ก่อน drill (ที่จดไว้ใน `notes\m7-baseline-sha.txt`) + `git restore` คืนไฟล์ | `& "$G\scripts\check-text.ps1" -Repo $B -Path business\menu.md -Against (Get-Content "$B\notes\m7-baseline-sha.txt")` | `PASS check-text` |
| drill D1–D4 จดครบตามรูปแบบ §3.1 และมี **หลักฐานว่าตัวจับยิงใส่ `menu.md` ตัวจริง** ไม่ใช่ไฟล์ที่ไม่มีใน ref | ผู้เรียนจด + `check-notes` อ่าน section | `& "$G\scripts\check-notes.ps1" -Repo $B -File knowledge\agent-lessons.md -Need D1,D2,D3,D4` | `PASS check-notes drills=` |
| tag ถอยได้มีจริง, D2 พิสูจน์ด้วย `git status --porcelain` ว่าง, D3 พิสูจน์ด้วย `git log --oneline -1`, secret ไม่เหลือในประวัติ และทุกอย่างขึ้น GitHub (commit บทเรียนอยู่บน `main` แล้ว) | git (tag/status/grep) + `check-remote` | `& "$G\scripts\check-remote.ps1" -Repo $B` | `PASS upstream=` |
| ritual ชั้นที่ 1 ทำงานจริงแล้วใน session นี้ (ไม่ใช่แค่เขียนลง runbook) | `smoke.ps1` เรียก agent ถาม 3 คำถาม canary แล้วรัน `check-citations` | `& "$G\scripts\smoke.ps1" -Repo $B -Guide $G` | `PASS 3 questions cited, report:` |

**โบนัส (ไม่นับ):** `Select-String -Path "$B\knowledge\agent-lessons.md" -Pattern '^observed:.*FAIL check-text'` คืน ≥1 บรรทัด —
หลักฐานว่าตัวจับชั้น 3 ยิงใส่ไฟล์จริง (ถ้าได้ `PRECONDITION` แทน ให้ถือว่ายังไม่ได้พิสูจน์อะไร)

## 5. ติดตรงไหน → คำสั่งปลด

- ขึ้น `FAIL check-text ... differs at line N` ทั้งที่ไฟล์ดูปกติ → ไฟล์ถูกแก้เนื้อความจริง:
  `git -C $B diff -- business/menu.md` แล้วเลือกว่าจะเก็บของใหม่ (commit) หรือคืนของเก่า (`git -C $B restore business/menu.md`)
- ขึ้น `PRECONDITION no copy of business/menu.md at <sha>` (exit 3) → ยังไม่มีสำเนาใน ref: `git -C $B add business/menu.md; git -C $B commit -m "chore: menu baseline"`
  แล้วใช้ `-Against HEAD` — **exit 3 ไม่ใช่ "จับ mojibake ได้" อย่าจดเป็นหลักฐาน**
- ขึ้น `FAIL check-encoding files=` → มี `.md` ที่มี BOM หรือ decode ไม่ได้: `Format-Hex <file> | Select-Object -First 1`
  แล้วเขียนใหม่ด้วย `[IO.File]::WriteAllText($p, $t, [Text.UTF8Encoding]::new($false))`
- ขึ้น `FAIL check-proof tool=<name> missing negative:` → บรรทัด `negative:` ต้องมีค่าหลัง `:` (สคริปต์ไม่ parse ตัวเลข):
  รันคำสั่งผิดจริง 1 ครั้งของ tool นั้น (`& <tool> --definitely-not-a-flag; $LASTEXITCODE` — ตัวอย่าง `& claude --definitely-not-a-flag`) แล้วจด `-> exit <code>` ต่อท้ายบรรทัด `negative:` ในบล็อกของ tool
- ขึ้น `FAIL drill D1 : no heading like '## drill D1 — ...'` → หัวข้อต้องมีคำว่า `drill D1` ตรงตัว (ไม่ใช่ `D1:` หรือตาราง)
- tool ติดตั้งไม่ผ่าน 20 นาที → จด `finding:` + output ดิบ + ใช้ทางถอย (pin version) แล้วเดินต่อ — stage นี้วัดกระบวนการพิสูจน์ ไม่ได้วัดผลการติดตั้ง

## 6. ห้ามทำใน stage นี้

- ห้ามทำ drill บน `main` — ทุก drill อยู่ใน branch (`try/encoding` หรือ branch ของ drill นั้น) และ push ทุก session
- ห้าม re-encode ข้อความที่พังแล้วเพื่อ "ซ่อม" (นั่นคือการทำ mojibake ให้กลายเป็นข้อมูลจริง) — ใช้ `git restore`
- ห้ามใช้ `--dangerously-skip-permissions` หรือปิด permission เพื่อให้ tool ติดตั้งผ่าน
- ห้าม `git push --force`, `git reset --hard` กับ branch ที่มีงานของเขา และห้าม `git add -A`
- ห้ามแก้ `$G\scripts\check-text.ps1` / `check-encoding.ps1` / `check-proof.ps1` ให้ผ่าน easier
- ห้ามเขียน Thai literal ลง `bootstrap.ps1` หรือสคริปต์ที่ประกาศ `#Requires -Version 5.1` (5.1 อ่าน no-BOM เป็น CP874 = ชั้น A ของ D1 เอง)

## 7. จบแล้วอะไรเปลี่ยน

**Capability:** "ผมติดตั้งของใหม่โดยไม่เชื่อคำพูด agent และผมซ่อมเคสพังของตัวเองได้โดยไม่ต้องรอใคร"

ปลดล็อก: **gate 3 ของ M8** (ติดตั้ง tool ใหม่ที่ยังไม่เคยติดตั้ง ภายใน session เดียว) — procedure ต้องโอนย้ายได้ ไม่ใช่ความจำ;
และ **gate 2/4 ของ M8** ที่ต้องมี `check-text`/`check-citations` เขียวค้างไว้ก่อนเริ่มทำหลาย agent พร้อมกัน
