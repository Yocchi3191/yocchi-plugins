Step 2（コミット）とStep 3（base決定・push）の手順。

### コミット


pathspecはリポジトリルート基準（`:/`・`:(top,...)`）で書く。`<adr-path>` が無ければ除外を省く。

```bash
git status --porcelain -- ':/' ':(top,exclude)<adr-path>'
```

- **出力なし:** コミット対象なし。Step 3へ進む。**空コミットは絶対に作らない。**
- **出力あり:** ADRメモ以外をすべてstageし、変更内容から推定したメッセージでコミットする。**メッセージをユーザーに尋ねない。**

```bash
git add -A -- ':/' ':(top,exclude)<adr-path>'
git diff --cached
git commit -m "<推定したメッセージ>"
```

`--stat` ではなくdiff全体を読む（大きすぎるときだけ `--stat`）。書くのは「何が変わったか」で、なぜ変えたかはPR本文の役割。


### base決定とpush


baseは次の順で決める。

1. ユーザーが明示したブランチ
2. stacked PRの積み上げ元の親ブランチ（ユーザーが親PR・親ブランチに触れたとき。親をユーザーに確認する。分からなければ3へ）
3. リポジトリのデフォルトブランチ（`gh repo view --json defaultBranchRef -q .defaultBranchRef.name`）

headがbaseそのものなら、submitする対象が無いと伝えて停止する。

pushの前に、送るものがあるか確かめる: `git rev-list --count '@{u}' 2>/dev/null && git rev-list --count '@{u}..HEAD'`。最初のコマンドが失敗（upstream未設定）ならpushする。2番目が `0` ならpushしない。それ以外はpushする。

```bash
git push -u origin <head-branch>
```

