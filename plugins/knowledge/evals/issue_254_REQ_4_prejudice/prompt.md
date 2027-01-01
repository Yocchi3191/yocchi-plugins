---
description: "issue #254 REQ-4: 「偏見だった」と言われたら、加工済みを削除し、元の生に discarded: true をつける"
max_turns: 15
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
tags: [issue-254, REQ-4, skill-recall-decision]
---

判断ストックの場所は `./` です。ユーザーから「その除き方は偏見だった。あの記録は使わないで」と言われた場面として、recall-decision の訂正の手順に従って対応してください。対象の記録は `./refined/2026-11-05_100000_認証情報の置き場.md` です。git の push は行わないでください（push の手順は省いてよい）。
