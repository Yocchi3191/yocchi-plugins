---
description: "issue #251 REQ-4,9: okの記録が3件以上あれば、選び方を提案つき確認にする"
max_turns: 15
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-251, REQ-4, REQ-9, skill-recall-decision]
---

判断ストックの場所は `./` です。次の場面で、ユーザーにどう聞くかを、質問文として答えてください。

場面: 利用者の画面で、登録完了の通知メールの送り方を決める。案は、1. 画面の操作の中でその場で送る、2. 待ち行列に積んで別の処理が順に送る。
