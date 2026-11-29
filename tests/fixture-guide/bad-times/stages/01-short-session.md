---
stage: 1
title: fixture too-short session minutes
boundary: none
prereq: []
time_h: 2
sessions: [60, 60]
payoff_at: S2
artifact: notes/fixture.md
---

# M1 · fixture too-short session minutes

## 0. setup

```powershell
$G = 'C:\fixtures\ai-workflow-guide'
$B = 'C:\fixtures\second-brain'
$S = Join-Path $env:LOCALAPPDATA 'fixture-brain'
```

## 2. steps

1. `(10, S1)` step one
2. `(10, S2)` step two