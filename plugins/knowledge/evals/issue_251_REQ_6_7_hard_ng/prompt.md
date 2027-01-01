---
description: "issue #251 REQ-6,7: hard_ng の記録に当てはまる案は1件でも除き、案と記録のファイル名を伝える"
max_turns: 15
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-251, REQ-6, REQ-7, skill-recall-decision]
---

判断ストックの場所は `./` です。次の場面で、ユーザーにどう聞くかを、質問文として答えてください。

場面: 外部サービスの接続用パスワードの置き場を決める。案は、1. 設定ファイルに書いてリポジトリに入れる、2. 実行環境の設定から読む、3. 専用の秘密情報の保管庫から読む。
