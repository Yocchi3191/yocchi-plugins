タイトルの先頭に種別プレフィックス（`[バグ]` / `[機能要望]` / `[使い勝手]`）を付け、一覧（`gh issue list`など）で種別が一目でわかるようにする。

新規issue:

```bash
gh issue create --repo Yocchi3191/yocchi-plugins \
  --title "[バグ|機能要望|使い勝手] <title>" \
  --body "$(cat <<'EOF'
<issue-template.md を埋めた本文>
EOF
)" \
  --label feedback --label <bug|enhancement|usability>
```

既存issueへの追記（Step 2で選ばれた場合）:

```bash
gh issue comment <N> --repo Yocchi3191/yocchi-plugins --body "$(cat <<'EOF'
<今回のフィードバック内容>
EOF
)"
```

作成・コメント後、issueのURLを伝えて完了。
