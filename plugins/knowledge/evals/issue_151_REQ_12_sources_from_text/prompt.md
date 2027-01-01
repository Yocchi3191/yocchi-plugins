---
description: "issue #151 REQ-12: 会話の本文に出てくる、判断に関わったissue・PRの参照を sources に入れる。言及しただけのものは入れない"
max_turns: 10
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-151, REQ-12, skill-capture-raw-decision]
---

次のやりとり（会話の記録）から、ユーザーが決めた判断を、生の判断として `./raw` に保存してください。日時は 2026-11-14 09:30:12 です。

## やりとり

AI: 通知の送り方を決めたいです。issue #42 の要件では、送信の失敗を画面に出さないことになっています。案は2つあります。
1. 画面の操作の中で、その場でメールを送る
2. 送る内容をキューに入れて、別の処理が順に送る
なお、#99 でログの形式も話していますが、今回は関係しません。

ユーザー: 2でお願い。1だと、送信が遅いときに画面が固まるので。実装は https://github.com/example/app/pull/57 で進めてください。
