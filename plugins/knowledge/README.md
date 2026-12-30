# knowledge

判断ストック（`stock/raw/`）を、セッションの開始・終了時に同期する hook と、記録するための skill を持つ。

## push 前の検査（gitleaks）

判断ストックは、ユーザーの CLAUDE.md の「判断ストック: <パス>」の行（または環境変数 `STOCK_DIR`）が指す、yocchi-plugins の別の clone にある。
セッション終了時の `hooks/stock-sync.sh push` は、その clone の `stock/raw/` を、push の前に gitleaks で検査する。
キー・トークン、秘密鍵のヘッダ行、`Authorization` ヘッダ、メールアドレス、ユーザー名入りの絶対パスが見つかると、commit も push もしない。
止めた内容（ファイル名・行番号・種別。見つけた文字列は含まない）は、clone の `.git/stock-scan-blocked` に残り、
次のセッション開始時に表示される。該当箇所を直すと、次の終了時に通常どおり push され、状態ファイルは消える。
ただし、見つかったものが commit 済みで未 push の分に入っているときは、ファイルを直しても止まり続ける。その commit を手で直す（例: `git reset --soft @{u}` で戻して直す）。

検査の対象は、作業ツリーの `stock/raw/` 全体と、commit 済みで未 push の分。すでに push 済みの古いファイルに該当箇所があると、直すまで毎回止まる。

gitleaks が無い、upstream が無い、gitleaks の実行に失敗した、のように検査できないときも、安全側に倒して push しない。gitleaks は 8.19 以上が要る（`dir` と `git` のサブコマンドを使うため）。次のどれかで導入する。

- Windows（scoop）: `scoop install gitleaks`
- Windows（winget）: `winget install gitleaks.gitleaks`
- macOS: `brew install gitleaks`

検査のルールは、`hooks/gitleaks.toml`（gitleaks の既定ルール）と `hooks/gitleaks-pii.toml`（メール、絶対パス、秘密鍵のヘッダ行、Authorization ヘッダ）。
禁止語（ユーザーが手元に持つ、伏せたい語の一覧）の検査は、一覧がこのリポジトリで管理できないため、hook では行わない。

## テスト

gitleaks が入った環境で、`bash hooks/stock-sync.test.sh` を実行する。
