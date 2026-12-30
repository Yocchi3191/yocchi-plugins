# knowledge

判断ストック（`stock/raw/`）を、セッションの開始・終了時に同期する hook と、記録するための skill を持つ。

## push 前の検査（gitleaks）

セッション終了時の `hooks/stock-sync.sh push` は、push の前に `stock/raw/` を gitleaks で検査する。
キー・トークン、メールアドレス、ユーザー名入りの絶対パスが見つかると、commit も push もしない。
止めた内容（ファイル名・行番号・種別。見つけた文字列は含まない）は、clone の `.git/stock-scan-blocked` に残り、
次のセッション開始時に表示される。直すと、次の終了時に通常どおり push され、状態ファイルは消える。

gitleaks が無いときも、安全側に倒して push しない。次のどれかで導入する。

- Windows（scoop）: `scoop install gitleaks`
- Windows（winget）: `winget install gitleaks.gitleaks`
- macOS: `brew install gitleaks`

検査のルールは、`hooks/gitleaks.toml`（gitleaks の既定ルール）と `hooks/gitleaks-pii.toml`（メールと絶対パス）。
禁止語の検査は、hook では行わない。

## テスト

gitleaks が入った環境で、`bash hooks/stock-sync.test.sh` を実行する。
