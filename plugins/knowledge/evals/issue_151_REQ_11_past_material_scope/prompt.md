---
description: "issue #151 REQ-11: 過去の資料から拾う判断は、大きいものを記録し、小さいものは記録しない。sources には元の資料を入れる"
max_turns: 10
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-151, REQ-11, REQ-12, skill-capture-raw-decision]
---

次の資料（過去のissue #12 の本文）から、判断を、生の判断として `./raw` に保存してください。日時は 2026-11-14 09:30:12 です。

## 資料

## 決めたこと

- 通知は、画面の操作の中で送らず、キューに入れて別の処理が順に送る形にする。画面が固まるのを避けるため。
- キューに入れる処理の関数名は `enqueueMail` にする。
