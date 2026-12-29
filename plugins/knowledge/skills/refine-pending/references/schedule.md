# クラウドのスケジュール済みタスクへの登録

昼に1回、PCが起動していなくても動かすため、クラウドのスケジュール済みタスクとして登録する。

## 設定

- 時刻: 毎日12時（日本時間）
- リポジトリ: yocchi-plugins（判断のストックは `stock/`。#149）。push権限つきで指定する
- 登録場所: claude.ai のスケジュール済みタスク（Claude Code on the web）
- プラグイン: `knowledge` を有効にする
- 実行を逃しても、次の実行が生と加工済みの差を計算して追い付く

## 本文の例

```
yocchi-plugins のリポジトリで、knowledge プラグインの refine-pending を、
生の置き場=stock/raw/、加工済みの置き場=stock/refined/ で実行してください。
実行後、stock/refined/ に増えたファイルがあれば（途中で切れたものは skill が消します）、まとめて1回、main に commit して push してください。
push が拒否されたら、取り込んで（pull --rebase）から再度 push してください。3回失敗したら、そこで終えて失敗を報告してください。
コミットメッセージは「feat: 加工済みの判断をN件追加する」（N は refine-pending が報告した成功件数）とします。
```

## 注意

- 既定では `claude/` の枝にしか push しない。main への push は、本文で指示する
- 加工済みが1件も増えなかったときは、commit しない
