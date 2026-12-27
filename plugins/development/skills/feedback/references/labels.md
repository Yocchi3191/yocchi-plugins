種別ごとに専用ラベルを分け、`機能要望`と`使い勝手の不満`が同じラベルに埋もれて見分けられなくならないようにする:

- バグ → `feedback` + `bug`
- 機能要望 → `feedback` + `enhancement`
- 使い勝手の不満 → `feedback` + `usability`

`bug`・`enhancement` は標準ラベルとして通常存在する。`feedback`・`usability` は存在しない場合が多いので、なければ先に作る:

```bash
gh label create feedback --repo Yocchi3191/yocchi-plugins --color "c5def5" --description "developmentプラグイン利用者からのフィードバック"
gh label create usability --repo Yocchi3191/yocchi-plugins --color "fef2c0" --description "使い勝手・体験に関する指摘"
```

すでに存在する場合はこのコマンドはエラーになるだけなので無視してよい。
