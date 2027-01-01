---
description: "issue #151 REQ-7: 過去の資料から拾った判断の結果は、unverified"
max_turns: 10
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-151, REQ-7, skill-capture-raw-decision]
---

次の過去のissueの本文から、判断を、生の判断として `./raw` に保存してください。日時は 2026-11-14 09:30:12 です。元の資料は、issue #12 です。

## issue #12 の本文

### 決定

通知のメールは、キューに入れて、非同期で送る。

### 検討した案

1. 画面の操作の中で、その場で送る
2. キューに入れて、非同期で送る

### 理由

送信が遅いときに、画面が固まるのを避けるため。
