# ラベルの確認と付与

使うラベル（`enhancement` / `bug`）がリポジトリに無いときは、次を確認する。

```bash
gh label list --json name -q '.[].name'
```

無ければ、このskillの書き方に必要であることを伝えて、足してよいかユーザーに聞く。承認を得たら作る。

```bash
gh label create <名前> --description "<説明>"
```

ラベルが揃ったら、承認を得た種別のラベルを付ける。

```bash
gh issue edit <番号> --add-label <名前>
```
