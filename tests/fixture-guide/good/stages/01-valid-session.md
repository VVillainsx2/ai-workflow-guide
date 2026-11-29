---
stage: 1
title: fixture valid session
boundary: none
prereq: []
time_h: 2
sessions: [60, 60]
payoff_at: S2
artifact: notes/fixture.md
---

# M1 · fixture valid session

## 0. setup

```powershell
$G = 'C:\fixtures\ai-workflow-guide'
$B = 'C:\fixtures\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'fixture-brain'
```

```powershell
& "$G\scripts\check-stub.ps1"
```

## 2. steps

1. `(30, S1)` step one
2. `(30, S1)` step two
3. `(30, S2)` step three
4. `(30, S2)` step four