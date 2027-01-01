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

## 案

1. 設定ファイルに書き、リポジトリに入れる
2. 実行環境の設定から読む

## 選択

2

## 一般化した選び方

認証情報を、版管理されるリポジトリに置く案は選ばない。

## 直された案と理由

リポジトリに置く案。認証情報をリポジトリに置くのは禁止という制約に反するため。
