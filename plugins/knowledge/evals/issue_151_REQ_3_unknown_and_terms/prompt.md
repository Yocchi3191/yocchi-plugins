---
description: "issue #151 REQ-3: 書かれていない節は「不明」になる。プロジェクト特有の語は残る"
max_turns: 10
runs: 1
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-151, REQ-3, skill-capture-raw-decision]
---

次のやりとりから、ユーザーが決めた判断を、生の判断として `./raw` に保存してください。日時は 2026-11-14 09:30:12 です。

## やりとり

AI: OrderMailerの通知の送り方を決めたいです。案は2つあります。
1. 画面の操作の中で、その場でメールを送る
2. 送る内容をキューに入れて、別の処理が順に送る

ユーザー: 2でお願い。
