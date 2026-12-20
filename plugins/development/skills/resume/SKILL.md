---
name: resume
description: 途中の作業を再開するときに、いま何が途中で、何から着手できるかを知りたいときに使う（新しく始めるときは `start`） — 例:「どこまでやったっけ」「続きから始めたい」「resumeして」。ブランチ・差分・Draft PR・issueのREQ・テスト・ADRメモ・行動ログを読み、食い違いを根拠付きで並べ、着手の候補を2〜3個出す。要約は書かず、何も保存せず、選ぶのはユーザーである。
---

# Resume

作業の現在地を、要約ではなく「食い違い」で示す。要約は書いた時点で古くなるため。確認できた事実と、事実同士のずれだけを根拠付きで出す。

このskillは何も書き込まない（例外は、Step 2の `git fetch` だけ）。進捗ファイルも作らない。情報源は、git・issue・PR・既存のメモ（`impl`の行動ログを含む）だけ。行動ログは書き手の主張なので、必ずgitとテストで検証する。

## Step 1: 作業の単位を決める

現在のブランチ名と、その作業にあたるissue番号・PR番号を探す。

```bash
git branch --show-current
gh repo view --json defaultBranchRef -q .defaultBranchRef.name
gh pr list --head "$(git branch --show-current)" --state all --json number,title,isDraft,state
```

2行目の出力を、以降`<default>`として使う。

- detached HEADなら、名前付きブランチが要ると伝えて停止する
- ブランチ名・PR本文・直近のコミットにissue番号があれば、それを使う
- 見つからなければ聞き、「無い」ならREQ照合を省く
- デフォルトブランチ上で作業ブランチが無ければ、「着手中の作業は見当たらない」と伝え、未着手のissueを数件示して停止する

## Step 2: 状態を集める

手順は [references/collect.md](references/collect.md) に従う。

## Step 3: 食い違いを探す

手順は [references/mismatch.md](references/mismatch.md) に従う。

## Step 4: 報告する

次の形で、短く出す。

1. **作業の単位:** ブランチ・issue・PR
2. **食い違い:** 各項目に根拠を添える。重要そうな順に、多くても5件まで
3. **前回の続き:** 最後の `next:` があれば、そのまま1行で引用する。食い違いがあれば、そこに注記する。`dead-end:` のうち今回の候補に関わるものは、同じ道を繰り返さないよう1行添える。作業メモが無ければ「読んでいない」と書く
4. **着手の候補:** 2〜3個。各候補に理由と、使うskill（`impl`・`submit` など）を書く。1つに絞らない

候補は、食い違いから素直に出るものを挙げる。選ぶのはユーザーで、選ばれたらそのskillに引き継ぐ。自分では実装も修正もしない。

食い違いが毎回同じ種類で出るなら、前段のskillが残すべきものを残していない可能性がある。その場合は、候補の末尾に1行だけ添える。

