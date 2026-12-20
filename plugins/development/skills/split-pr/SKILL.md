---
name: split-pr
description: 大きすぎるPRを、GitHubのstacked PRに分割したいときに使う — 例:「PR #40を分割して」「split-pr 40」。元のPRのコミットを、レビュー規約（review-rules.md）の目安に収まる区切りで分け、元のPRを一番下にしたstack（A ← B ← C）にする。元のブランチは履歴を書き換えてforce pushし、新しいPRはDraftで作ってレビューにはかけない。コミットの区切りで分けられなければ、分け方をユーザーに聞く。
---

# Split PR

問題解決をさらに細かい問題解決に分けたいPR（見るべき差分が目安を超えたものなど）を、stacked PRに分割する。分割するかどうかは、ユーザーが決める。元のPRをA、新しいPRをB・Cと呼び、A ← B ← C と積む（Aのbaseは変えない。Bのbase = Aのhead、Cのbase = Bのhead）。

**一番大事な規則: 分け方に設計判断が要るときは、分割を始める前に、必ずユーザーに聞く。** 失敗時の戻し方とstackの途中のPRの扱いは `references/recovery.md`、PR本文の書き方は `references/body.md` を読む。

## Step 1: PR番号と呼び出し元

PR番号は必須（無ければ求める。ブランチから推測しない）。

## Step 2: 手元の状態と道具を確かめる

```bash
gh pr view <N> --json number,title,body,baseRefName,headRefName,headRefOid
git fetch origin <baseRefName> <headRefName>
git branch --show-current && git rev-parse HEAD && git status --porcelain
gh stack --version
```

次のどれかなら、停止して伝える: 今いるブランチが `headRefName` でない、またはHEADが `headRefOid` と違う（勝手にcheckoutしない）／未コミットの変更がある（Step 5で `git reset --hard` するため）／`gh stack` が無い（`gh extension install github/gh-stack`）。すでにstackの途中のPRなら、上下のPRをたどって形を調べる（`references/recovery.md`）。

## Step 3: 分け方を決める

分岐点（`git merge-base origin/<baseRefName> HEAD`）より後のコミットを、下から順に、目安に収まるだけまとめて区切る。**目安は、プラグインのルートの `review-rules.md` を読み、測り方は `review` の `references/prepare.md` の手順（`diff-size.sh`）に従う**（書き写さない）。数えないテストのファイルは、`review` と同じ手順（`git -c core.quotepath=false diff --name-status -M`。リネームは新旧両方のパス）で全体で1回決め、区切りの測定にも同じものを渡す。分け方を示すときは、数えなかったファイルと、判断できなかったファイル（テストかを聞く）を添える。

測れなければ、2回までリトライし、それでも駄目ならブランチもPRも変えずに停止して理由を伝える（目安内か分からないまま分けない）。

次の場合は、コミットの区切りでは分けられない。**分割の前に、コミットの一覧と大きさを添えてユーザーに聞く**: 1つのコミットだけで目安を超える／分岐点より後にマージコミットがある／区切りが1つにしかならない。ユーザーが分け方を示したら従い、やめると決めたら、何も変えずに終える。区切りで分けられたときは、ユーザーに見せず進む。

## Step 4〜7: ブランチ作成・組み替え・stack化・PR本文

`references/stack-steps.md`を読んで従う（中の `references/` はこのskillのもの）。**Aを書き換える前に**、B・C…を作ってpushすること。

## Step 8: 次に進む

`development:review` をAの番号で呼ぶ。新しいPRはレビューにかけず、Draftのまま置く。新しいPRの番号とURLを伝え、レビューは別に頼むよう添える。
