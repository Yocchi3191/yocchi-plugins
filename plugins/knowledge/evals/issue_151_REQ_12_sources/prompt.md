---
description: "issue #151 REQ-12: 会話から作る生には、そのセッションが関わったissue、PR、作業メモの参照だけを付ける"
max_turns: 10
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-151, REQ-12, skill-capture-raw-decision]
---

次のやりとり（会話の記録）から、ユーザーが決めた判断を、生の判断として `./raw` に保存してください。日時は 2026-11-14 09:30:12 です。このセッションは、issue #42 の作業で、PR #57 を作っています。作業メモは `mydocument/work-log.md` です。

## やりとり

AI: 通知の送り方を決めたいです。案は2つあります。
1. 画面の操作の中で、その場でメールを送る
2. 送る内容をキューに入れて、別の処理が順に送る

ユーザー: 2でお願い。1だと、送信が遅いときに画面が固まるので。
