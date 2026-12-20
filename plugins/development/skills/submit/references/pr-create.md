Step 4（Draft PR作成）とStep 5（ADRメモ削除）の手順。

### Draft PR作成

`skills/submit/pr-template.md`（この `references/` の1つ上） を読み、プレースホルダを埋める。PR本文の構造と各欄の埋め方は、テンプレートの注釈だけを正とし、ここに重ねて書かない。作業メモの文面はそのまま貼らず、該当欄に合う形に整理する。

- **issue番号:** 渡されていれば `Closes #<N>` を残し、`gh issue view <N> --json title,body` で本文を取得する（タイトルと、REQの突き合わせに使う）。取得に失敗したら、`gh pr create` の前に停止し、PRはまだ無い（コミット・pushは済み）と伝える。渡されていなければ、その行ごと削除する（エラーにしない）
- **差分:** `git fetch origin <base-branch>` のうえで `git diff origin/<base-branch>...HEAD`
- **PRタイトル:** 要約、またはissueのタイトルから導く

本文はバッククォートや引用符を含みうるので、シェルに埋め込まず、リポジトリ外の一時ファイルに書いて渡す。

```bash
gh pr create --draft --base <base-branch> --title "<title>" --body-file <一時ファイル>
```

作成後、一時ファイルを削除し、PRのURLを報告する。**`gh pr ready` は絶対に実行しない**（レビュー可能状態への変換は人間が行う）。`gh pr create` が失敗したら、Step 5へ進まず停止する（ADRメモの内容がPRに残らないまま消さないため）。

### ADRメモ削除

ADRメモが無ければスキップする。内容はPR本文に残ったので削除する。gitで追跡されているかで扱いが変わる:

```bash
git ls-files --error-unmatch -- ':(top)<adr-path>'
```

- **失敗（未追跡）:** ファイルを削除するだけ
- **成功（追跡済み）:** 削除をコミットしてpushする（`git rm -f -- ':(top)<adr-path>'`、メッセージ「ADRメモを削除（内容はPR本文に展開済み）」、`git push`）
