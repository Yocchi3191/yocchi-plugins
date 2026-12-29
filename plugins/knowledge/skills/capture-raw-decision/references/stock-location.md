# 判断ストックの出力先

出力先の指定がないときは、次の順で決める。

1. ユーザーの CLAUDE.md（`~/.claude/CLAUDE.md`）に `判断ストック: <パス>` の行があれば、聞かずに、その `<パス>/stock/raw/` を出力先にする。
2. 行がなければ、ストック専用の clone（yocchi-plugins の main。開発用の clone とは分ける）の場所をユーザーに聞く。
3. 聞いた場所をユーザーに確認し、了承を得てから、CLAUDE.md の末尾に `判断ストック: <パス>` を1行追記する。その後、1と同じに進む。

加工済みの置き場は `<パス>/stock/refined/`。同期は hook（`hooks/stock-sync.sh`）が行うので、skill は push しない。
