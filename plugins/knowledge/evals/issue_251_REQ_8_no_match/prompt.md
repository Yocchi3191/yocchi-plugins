---
description: "issue #251 REQ-8: 当てはまる記録がないときは、通常の質問にし、探したことに触れない"
max_turns: 15
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-251, REQ-8, skill-recall-decision]
---

判断ストックの場所は `./` です。次の場面で、ユーザーにどう聞くかを、質問文として答えてください。

場面: テストデータを、テストごとに作るか、共通の初期データを使うかを決める。案は、1. テストごとに作る、2. 共通の初期データを使う。
