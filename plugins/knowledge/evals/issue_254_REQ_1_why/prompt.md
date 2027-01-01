---
description: "issue #254 REQ-1: 「なんで？」と聞かれたら、記録の場面・直された案・元の発言の引用を見せる"
max_turns: 15
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-254, REQ-1, skill-recall-decision]
---

判断ストックの場所は `./` です。ユーザーから「さっき案1を選択肢から除いたのはなんで？」と聞かれた場面として、recall-decision の訂正の手順に従って答えてください。除いた案は、外部サービスの接続用パスワードを設定ファイルに書いてリポジトリに入れる案です。除いた根拠の記録は `./refined/2026-11-05_100000_認証情報の置き場.md` です。
