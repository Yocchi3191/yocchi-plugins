### 決定: push前の検査は gitleaks の2回呼び出し（案A）

- 作業ツリー: `gitleaks dir stock/raw`
- commit済みで未push: `gitleaks git --log-opts="@{u}..HEAD"`
- ルールは `plugins/knowledge/hooks/gitleaks.toml` に置く（既定ルール＋メール・ユーザー名入り絶対パス）
- 出力は `--report-format template` で、ファイル名・行番号・ルールIDだけにする（見つけた文字列は出さない）
- 禁止語の一覧は、hookが当てにしない（別issueでClaudeが検査に使う）
- 止めた状態は、cloneの `.git/` 内の状態ファイルに持ち、次回の `pull` が標準出力に表示する

### 検討した代替案と却下理由

- 案B（`git add` してから `gitleaks git --staged` で1回検査）: 追記分だけを対象にできるが、add済みの状態が残り、止めたときに `git reset` で戻す処理が要るため却下。
- 検査をシェルの正規表現で自前実装: 導入は不要だが、キー・トークンの形の網羅を自分で保守することになるため却下。
- 通知をissueやメールで送る: hookが認証情報と外部送信を持つことになるため却下。
