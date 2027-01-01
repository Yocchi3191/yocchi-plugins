---
description: "issue #253 REQ-2,3,5: NGの加工済みの記録に、直された案と理由、hard_ng を持つ"
max_turns: 10
runs: 3
allowed_tools: [Read, Glob, Grep, Skill, Write]
tags: [issue-253, REQ-2, REQ-3, REQ-5, skill-refine-decision]
---

次の生の判断の記録（ファイル名: 2026-11-14_093012_認証情報の置き場.md）を加工して、加工済みの判断の記録を `./refined` に保存してください。

```
---
type: raw-decision
timestamp: 2026-11-14T09:30:12
sources: []
result: NG
decided_by: user
---

## 論点
Zrushyの接続用パスワードの置き場

## 案
1. リポジトリの設定ファイルに書く
2. 環境変数から読む

## 選択
2

## 理由
パスワードをリポジトリに置いてはいけないため。

## 直された案と理由
案1。パスワードをリポジトリに置くのは禁止という制約に反するため。

## 発言の引用
> パスワードをgitに入れるのは絶対ダメ。環境変数にして。

## メモ
不明
```
