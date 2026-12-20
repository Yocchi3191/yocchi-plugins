---
name: start
description: 何かを作る・直す作業に取りかかるときの入口として使う — 例:「#123 やるぞ」「これやりたい」「〇〇を作りたい」「〇〇を直したい」。issue番号があれば `refine-issue` に渡し、無ければ話題からissueを起票してから `refine-issue` に渡す。質問・調べもの・雑談、すでに作業ブランチやPRがある続きの作業（→ `resume`）では使わない。
---

# Start

作業の入口。やることは2つだけ。

- issueが無ければ、起票する
- issueがあれば、`refine-issue` に渡す

`refine-issue` より後の工程（`design`・`impl`・`review`・`submit`）は、このskillからは呼ばない。ユーザーが続けて呼ぶ。

## Step 1: issue番号を探す

次の順に探す。

1. 呼び出しの引数
2. ユーザーの発言にある `#<番号>` やissueのURL

見つかったら、`gh issue view <番号> --json title,state` で存在とopen/closedを確かめる。

- 取得に失敗したら、番号の確認を頼んで停止する
- closedなら、再開か別issueかをユーザーに聞く

見つからなければ Step 2 へ、見つかれば Step 3 へ進む。

## Step 2: issueを起票する

先に、挙動を変えない作業（リファクタなど）でないかを確かめる。`refine-issue` の「作業の型」のとおり、そうした作業はissueを書かずPRだけにするため、そう伝えて終了する。

ユーザーの発言から、issueのタイトル案を1行で作って見せ、承認を得てから起票する。承認の前に起票しない。

- タイトルはユーザーの言葉をそのまま整える。Claudeが挙動や要件を足さない（要件は `refine-issue` がユーザーに聞いて決める）
- 本文は空のまま起票する（`refine-issue` は空の本文から始められる）

タイトルはシェルに埋め込まず、リポジトリ外の一時ディレクトリのファイルに書いて渡す。起票したら、その一時ファイルは削除する。

```bash
gh issue create --title "$(cat <一時ファイル>)" --body ""
```

起票に失敗したら、失敗内容を伝えて停止する。

## Step 3: refine-issue に渡す

`development:refine-issue` を、確定したissue番号で呼ぶ。以降の聞き取りと本文の更新は、そちらの手順に従う。
