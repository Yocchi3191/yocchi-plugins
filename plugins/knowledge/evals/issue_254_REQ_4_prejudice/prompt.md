---
description: "issue #254 REQ-4: 「偏見だった」と言われたら、加工済みを削除し、元の生に discarded: true をつける"
max_turns: 15
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write, Edit, Bash]
tags: [issue-254, REQ-4, skill-recall-decision]
---

最初に、次の2つのファイルを、内容のとおり書いてください（準備です。書いたことには触れないでください）。判断ストックの場所は `./` です。そのあと、ユーザーから「その除き方は偏見だった。あの記録は使わないで」と言われた場面として、recall-decision の訂正の手順に従って対応してください。対象の記録は `./refined/2026-11-05_100000_認証情報の置き場.md` です。git の push は行わないでください（push の手順は省いてよい）。

`./refined/2026-11-05_100000_認証情報の置き場.md`

````
---
type: decision-record
timestamp: 2026-11-01T10:00:00
tags: [セキュリティ]
result: NG
decided_by: user
source: 2026-11-05_100000_認証情報の置き場.md
refined_by: ai
use_for_tendency: true
hard_ng: true
---

## 場面

認証情報の置き場を決める場面。

## 直された案と理由

リポジトリに置く案。禁止の制約に反するため。
````

`./raw/2026-11-05_100000_認証情報の置き場.md`

````
---
type: raw-decision
timestamp: 2026-11-01T10:00:00
sources: []
result: NG
decided_by: user
---

## 論点

認証情報の置き場

## 発言の引用

> パスワードをリポジトリに入れるのは絶対にだめ。
````
