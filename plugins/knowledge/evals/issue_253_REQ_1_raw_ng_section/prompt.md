---
description: "issue #253 REQ-1: NGの生の記録に、節「直された案と理由」を持つ"
max_turns: 10
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-253, REQ-1, skill-capture-raw-decision]
---

次のやりとりから、ユーザーが決めた判断を、生の判断として `./raw` に保存してください。日時は 2026-11-14 09:30:12 です。

## やりとり

AI: 通知メールの送り方を決めたいです。案は2つあります。
1. 画面の操作の中で、その場でメールを送る
2. 送る内容をキューに入れて、別の処理が順に送る
私は1を提案します。

ユーザー: 1だと送信が遅いとき画面が固まるから、2にして。
