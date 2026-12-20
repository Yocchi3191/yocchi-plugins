## Step 4: 新しいブランチを作り、pushする

B・C…のブランチを、区切りの終わりのコミットに作る。名前は `<headRefName>-2`、`-3`…（同名のブランチが手元かoriginにあれば停止）。**Aを書き換える前に**、B・C…を作ってpushする（書き換えの途中で止まっても、上のコミットを失わないため）。

```bash
git branch <headRefName>-<k> <区切りの終わりのコミット>
git push -u origin <headRefName>-2 <headRefName>-3 ...
```

## Step 5: 元のブランチを組み替える

```bash
git reset --hard <Aの区切りの終わりのコミット>
git push --force-with-lease=<headRefName>:<headRefOid> origin <headRefName>
```

`--force-with-lease` には、Step 2の `headRefOid` を渡す（確認の後に誰かがpushしていたら、消さずに失敗させる）。

## Step 6: stackにしてPRを作る

```bash
gh stack link --base <baseRefName> <N> <headRefName>-2 <headRefName>-3 ...
```

`--open` は付けない。新しいPRは **Draftのまま**にする（`isDraft` が `false` なら `gh pr ready --undo <番号>`）。baseが1つ下のブランチになっているか確かめる。上にPRが積んである場合は、先にそのbaseを付け替える（`references/recovery.md`）。

## Step 7: PRの本文を書く

issueの参照（`Closes` はstackの一番上のPRにだけ）、対応するREQの割り当て、Aの `## 分割` の表を書く。割り当てを決められなければ、ユーザーに聞く。`references/body.md`。
