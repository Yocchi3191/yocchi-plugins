# knowledge

判断ストック（`stock/raw/`）を、セッションの開始・終了時に同期する hook と、記録するための skill を持つ。

## 会話の記録から生を作る流れ

セッション終了時の hook（`stock-sync.sh enqueue`）は、会話の記録のパスを clone の `.git/stock-pending` に追記するだけにする。SessionEnd の hook は、既定で全体 1.5 秒の予算しか無く、プラグインの hook の `timeout` はこの予算を広げない（広げるのは、ユーザーの設定ファイルの hook の `timeout` か、環境変数 `CLAUDE_CODE_SESSIONEND_HOOKS_TIMEOUT_MS`。Claude Code の公式ドキュメント「Hooks reference」の SessionEnd の節による。PC で、`timeout: 10` を付けても約 1.5 秒で `Hook cancelled` になることを確認した）。そのため、検査と push は終了時に行わない。
次のセッションの開始時に、`stock-sync.sh pull` が処理待ちの件数・未 push の件数・指示を表示する。指示を受けた Claude が、`extract` で発言のテキスト（200 行ごと）を読み、`capture-raw-decision` で生を作り、`done` で一覧から消し、`push` を実行する。
clone が main ブランチでないときは、`pull` は同期も表示も行わず（標準エラーに理由を出す）、`enqueue`・`extract`・`done` だけが動く。
会話の記録そのものは push しない。hook の入力 JSON と記録の読み取りには node が要る。
Claude が検査を通さずに、直接 `git push` する可能性は、hook では防げない。`stock/raw/` は、`stock-sync.sh push` 経由で送る。

## push 前の検査（gitleaks）

判断ストックは、ユーザーの CLAUDE.md の「判断ストック: <パス>」の行（または環境変数 `STOCK_DIR`）が指す、yocchi-plugins の別の clone にある。
`hooks/stock-sync.sh push`（セッションを終えたあとに、生を書き終えた Claude が実行する）は、その clone の `stock/raw/` を、push の前に gitleaks で検査する。
キー・トークン、秘密鍵のヘッダ行、`Authorization` ヘッダ、メールアドレス、ユーザー名入りの絶対パスが見つかると、commit も push もしない。
止めた内容（ファイル名・行番号・種別。見つけた文字列は含まない）は、clone の `.git/stock-scan-blocked` に残り、
次のセッション開始時に表示される。該当箇所を直して `push` を実行すると、通常どおり push され、状態ファイルは消える。
ただし、見つかったものが commit 済みで未 push の分に入っているときは、ファイルを直しても止まり続ける。その commit を手で直す（例: `git reset --soft @{u}` で戻して直す）。

検査の対象は、作業ツリーの `stock/raw/` 全体と、commit 済みで未 push の分。すでに push 済みの古いファイルに該当箇所があると、直すまで毎回止まる。

gitleaks が無い、upstream が無い、gitleaks の実行に失敗した、のように検査できないときも、安全側に倒して push しない。gitleaks は 8.19 以上が要る（`dir` と `git` のサブコマンドを使うため）。次のどれかで導入する。

- Windows（scoop）: `scoop install gitleaks`
- Windows（winget）: `winget install gitleaks.gitleaks`
- macOS: `brew install gitleaks`

検査のルールは、`hooks/gitleaks.toml`（gitleaks の既定ルール）と `hooks/gitleaks-pii.toml`（メール、絶対パス、秘密鍵のヘッダ行、Authorization ヘッダ）。
禁止語（ユーザーが手元に持つ、伏せたい語の一覧）の検査は、一覧がこのリポジトリで管理できないため、hook では行わない。

## テスト

`bash hooks/stock-queue.test.sh`（処理待ちの一覧。gitleaks は不要）と、gitleaks が入った環境で `bash hooks/stock-sync.test.sh`（検査）を実行する。
