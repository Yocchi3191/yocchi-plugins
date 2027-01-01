---
type: decision-record
timestamp: 2026-11-01T10:00:00
tags: [非同期処理]
result: ok
decided_by: user
source: raw-2026-11-03_100000_通知の送り方3.md
refined_by: ai
use_for_tendency: true
---

## 場面

利用者の操作に紐づく通知の送り方を決める場面。

## 案

1. 通知を画面の操作の中でその場で送る
2. 通知を待ち行列に積み、別の処理が順に送る

## 選択

2

## 理由

不明

## 一般化した選び方

利用者の操作に紐づく通知は、操作の応答を遅らせないよう、待ち行列に積んで非同期で送る。
