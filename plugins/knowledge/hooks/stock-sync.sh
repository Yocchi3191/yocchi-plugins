#!/usr/bin/env bash
# 判断ストックのclone（yocchi-plugins の main）を、リモートと同期する。
#
# 使い方: stock-sync.sh pull|push
#   pull: セッション開始時。cloneを最新にする。
#   push: セッション終了時。stock/raw/ の追加分を commit し、push する。
# cloneの場所: ユーザーの CLAUDE.md（~/.claude/CLAUDE.md）の「判断ストック: <パス>」の行。
#   環境変数 STOCK_DIR があれば、それを優先する。
#   場所が無い、フォルダが無い、main でない、のときは何もしない。
# push が拒否されたら、pull --rebase してから再度 push する（最大3回）。
#   それでも失敗したら、commit をcloneに残す（次回の push で一緒に送る）。
# 終了コード: 常に 0（同期の失敗でセッションを止めない。失敗は標準エラーに出す）
set -u

mode=${1:-}
case "$mode" in pull|push) ;; *) echo "使い方: stock-sync.sh pull|push" >&2; exit 0 ;; esac

dir=${STOCK_DIR:-}
if [ -z "$dir" ]; then
  claude_md=${CLAUDE_MD:-$HOME/.claude/CLAUDE.md}
  [ -f "$claude_md" ] && dir=$(sed -n 's/^判断ストック: *//p' "$claude_md" | head -n 1 | tr -d '\r')
fi
[ -n "$dir" ] && [ -d "$dir/.git" ] || exit 0
g() { git -C "$dir" "$@"; }

[ "$(g rev-parse --abbrev-ref HEAD 2>/dev/null)" = "main" ] || { echo "判断ストック: main ではないので同期しない" >&2; exit 0; }

if [ "$mode" = pull ]; then
  g pull --rebase --autostash -q || echo "判断ストック: pull に失敗した" >&2
  exit 0
fi

if [ -n "$(g status --porcelain -- stock/raw)" ]; then
  g add stock/raw
  n=$(g diff --cached --name-only --diff-filter=A -- stock/raw | grep -vc '\.gitkeep$')
  g commit -q -m "feat: 判断の生を${n}件追加する" -- stock/raw || { echo "判断ストック: commit に失敗した" >&2; exit 0; }
fi

[ -n "$(g log '@{u}..HEAD' --oneline 2>/dev/null)" ] || exit 0
for _ in 1 2 3; do
  g push -q && exit 0
  g pull --rebase --autostash -q || break
done
echo "判断ストック: push に失敗した。commit は残してあり、次回の終了時に再び push する" >&2
exit 0
