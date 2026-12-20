---
name: submit
description: 現在の作業ツリーの変更をコミットしてDraft PRを開きたいときに使う — 例:「submitして」「今の変更をPRにして」。未コミットの変更を推定メッセージでコミットし、head/baseを自動検出してpushし、pr-template.mdからDraft PRを作成する。designのADRメモはPR本文に展開して削除し、implの作業メモは本文の材料にする。PRを作成したら、確認せずに続けてreviewでレビューする。PRをready for reviewにはしない（人間が行う）。
---

# Submit

作業ツリーの内容をDraft PRに変換する。ADRメモと作業メモの細則は `references/memo.md` を読む。

## Step 1: headブランチとメモを検出する

headは現在のブランチ（`git branch --show-current`）。空（detached HEAD）なら、名前付きブランチが要ると伝えて停止する。

`design` が残したADRメモを探す: リポジトリルート（`git rev-parse --show-toplevel`）の `docs/adr/<head-branch>.md`、`doc/adr/<head-branch>.md` の順に見て、最初に見つかったものを `<adr-path>`（ルートからの相対）とする。無ければADRメモ無し（エラーではない）。内容は読み込み、Step 4でPR本文に使う。**このメモは削除する一時ファイルなので、コミットしない。**

`impl` の作業メモも読む（置き場の決め方と使い方は `references/memo.md`）。

## Step 2: 未コミットの変更をコミットする

`references/commit-push.md` の「コミット」を読んで従う。

## Step 3: baseブランチを決めてpushする

`references/commit-push.md` の「base決定とpush」を読んで従う。

## Step 4: テンプレートを埋めてDraft PRを作成する

`references/pr-create.md` の「Draft PR作成」を読んで従う。

## Step 5: ADRメモを削除する（PR作成に成功した場合のみ）

`references/pr-create.md` の「ADRメモ削除」を読んで従う。

## Step 6: レビューへ引き継ぐ

Step 5のコミットやpushが失敗したら、ユーザーに伝えて停止する（手元とPRのheadがずれたままレビューを始めると、`review` が止まるため）。

成功したら、**ユーザーに確認せず**、続けて `development:review` を作成したPRの番号で呼ぶ。この引き継ぎは省かない。
