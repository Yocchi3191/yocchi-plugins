---
name: feedback
description: ユーザーがdevelopmentプラグイン自体（submit、review、test-infra-setup、designなどのskillやスクリプト）について不満・戸惑い・機能要望を口にしたときに使う——自分自身のプロジェクトのコードについての話ではない場合に限る。自然な言い回しにも反応する。例:「developmentのreviewが使いにくい」「submitにこの機能が欲しい」「developmentのここが不便」。developmentへのフィードバックを起票するよう明示的に呼ばれた場合も使う。状況をヒアリングし、Yocchi3191/yocchi-pluginsの既存GitHub issueとの重複を確認した上で、ユーザーの明示的な承認を得てから新規issueを作成する（または既存issueにコメントする）——承認を得る前に起票することは決してない。
---

# Feedback

development プラグイン自体（`submit` / `review` / `test-infra-setup` / `design` などのskillやスクリプト）への要望・クレームを受け付け、`Yocchi3191/yocchi-plugins` リポジトリのGitHub issueとして記録する。**扱うのは development というツール自体へのフィードバックだけ** — ユーザー自身のプロジェクトの仕様やバグは対象外なので、そちらの話であれば通常通り会話や別skillに任せる。

## Step 1: 種別と状況をヒアリング

確認すべき情報:

- 種別: バグ / 機能要望 / 使い勝手の不満
- 具体的な状況: 何をしようとしたか・何が起きたか・期待していた動作
- バグの場合は再現手順も

最初のメッセージにこれらの情報がすでに含まれているなら、それをそのまま使い、聞き直さない。欠けている項目だけを、まとめて一度に尋ねる。曖昧な訴え（「使いにくい」「イマイチ」など）だけで終わらせず、具体的な状況まで掘り下げること — 具体性がないとissueとして役に立たない。ただし掘り下げは「聞き方を工夫してまとめて聞く」であって、一問一答で一項目ずつ往復することではない。

仕様書のような箇条書きに固める必要はない。自然な文章のままでよい — フィードバックは仕様ではなく訴えなので、無理に falsifiable な一文へ切り詰めない。

## Step 2: 重複チェック

既存の似たissueがあれば、二重報告や議論の分散を防ぐために先に見つける。

```bash
gh issue list --repo Yocchi3191/yocchi-plugins --search "<keywords>" --state all
```

類似issueが見つかったら、番号とタイトルを提示し、「既存issueにコメント追加」か「新規issue作成」かを呼び出し元に選んでもらう。見つからなければそのままStep 3へ。

## Step 3: 内容を提示し、承認を得る

`issue-template.md`（このskillのディレクトリ内）を埋め、本文案（コメントの場合はコメント案）をプラグインのルートの `references/proofread.md` に従って読み直してから、タイトルと本文案を呼び出し元に見せる。**明示的な承認を得るまでissueは作成しない・コメントも投稿しない。** 内容の修正依頼があれば反映してから再度見せる。

## Step 4: ラベルを用意する

`references/labels.md`（このskillのディレクトリ内）を読んで従う。

## Step 5: 起票する

`references/create-issue.md`（このskillのディレクトリ内）を読んで従う。
