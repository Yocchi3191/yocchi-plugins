#!/usr/bin/env bash
# 判断ストックのclone（yocchi-plugins の main）を、リモートと同期する。
#
# 使い方: stock-sync.sh pull|push|enqueue|extract <識別子> <番号>|done <識別子>
#   enqueue: セッション終了時。会話の記録のパスとセッション識別子を、.git/stock-pending に追記するだけ（検査も push もしない。
#            SessionEnd の hook は 1.5 秒で打ち切られ、プラグインの hook の timeout はこれを広げないため）。標準入力の JSON を node で読む。
#   pull: セッション開始時。cloneを最新にし、処理待ちの件数と未 push の件数、Claude への指示を標準出力に出す。
#   extract: 会話の記録から発言のテキストだけを、200行ごとの n 番目（1から）出す。done: 全抜粋の処理後に、一覧から消す。
#   push: Claude が、生を書いたあとに実行する。stock/raw/ を gitleaks で検査し、問題が無ければ追加分を commit し、push する。
#         検査で引っかかった、または検査できなかったときは、commit も push もせず、
#         clone の .git/stock-scan-blocked に、ファイル名・行番号・種別だけを書く（見つけた文字列は書かない）。
#   pull（開始時）は、その状態ファイルがあれば、標準出力に表示する（Claude の文脈に入る）。
# cloneの場所: ユーザーの CLAUDE.md（~/.claude/CLAUDE.md）の「判断ストック: <パス>」の行。
#   環境変数 STOCK_DIR があれば、それを優先する。CLAUDE_MD で CLAUDE.md の場所を、GITLEAKS で gitleaks の実行ファイルを差し替えられる（テスト用）。
#   場所が無い、フォルダが無い、main でない、のときは何もしない。
# push が拒否されたら、pull --rebase してから再度 push する（最大3回）。
#   それでも失敗したら、commit をcloneに残す（次回の push で一緒に送る）。
# 終了コード: 常に 0（同期の失敗でセッションを止めない。失敗は標準エラーに出す）
set -u

mode=${1:-}
case "$mode" in pull|push|enqueue|extract|done) ;; *) echo "使い方: stock-sync.sh pull|push|enqueue|extract <識別子> <番号>|done <識別子>" >&2; exit 0 ;; esac

dir=${STOCK_DIR:-}
if [ -z "$dir" ]; then
  claude_md=${CLAUDE_MD:-$HOME/.claude/CLAUDE.md}
  [ -f "$claude_md" ] && dir=$(sed -n 's/^判断ストック: *//p' "$claude_md" | head -n 1 | tr -d '\r')
fi
[ -n "$dir" ] && [ -d "$dir/.git" ] || exit 0
g() { git -C "$dir" "$@"; }

here=$(cd "$(dirname "$0")" && pwd)
state="$dir/.git/stock-scan-blocked"
queue="$dir/.git/stock-pending"
q() { node "$here/stock-queue.js" "$1" "$queue" "${@:2}"; }

case "$mode" in
  enqueue) q enqueue || echo "判断ストック: 処理待ちの一覧に追記できなかった" >&2; exit 0 ;;
  extract) q extract "${2:-}" "${3:-1}" || true; exit 0 ;;
  done)    q done "${2:-}" || true; exit 0 ;;
esac

[ "$(g rev-parse --abbrev-ref HEAD 2>/dev/null)" = "main" ] || { echo "判断ストック: main ではないので同期しない" >&2; exit 0; }

if [ "$mode" = pull ]; then
  g pull --rebase --autostash -q || echo "判断ストック: pull に失敗した" >&2
  if [ -f "$state" ]; then
    echo "判断ストック: 前回の終了時、検査で止まったため push していない。直して push を実行すると送られる。"
    cat "$state"
  fi
  waiting=$(q count 2>/dev/null || echo 0)
  unpushed=$(( $(g log '@{u}..HEAD' --oneline 2>/dev/null | wc -l) + $(g status --porcelain -- stock/raw 2>/dev/null | wc -l) ))
  if [ "$waiting" != 0 ] || [ "$unpushed" != 0 ]; then
    echo "判断ストック: 処理待ちの会話の記録が ${waiting} 件、未 push の生が ${unpushed} 件ある。"
    q list | sed 's/^/  処理待ち: /'
    echo "指示: 処理待ちの記録ごとに、確認せずに、bash \"$here/stock-sync.sh\" extract <識別子> <番号> を読み（番号は 1 から。先頭の「# 抜粋 n/N」で総数が分かる）、capture-raw-decision に渡して生を作る。全抜粋のあとに、判断が無かった記録も含めて、bash \"$here/stock-sync.sh\" done <識別子> を実行する（実行しないと、毎回再び処理される）。生を書いたら bash \"$here/stock-sync.sh\" push を実行する（検査を通ったものだけが push される）。"
  fi
  exit 0
fi

# 検査（scan の戻り値）。0=問題なし 1=見つかった 2=検査できなかった。gitleaks の終了コードとは別の値で、
# gitleaks 側は --exit-code 2 で「見つかった」を表す（失敗は 1 になるので区別できる）。結果は $found に「ファイル:行:種別」で入る。
scan() {
  local gl=${GITLEAKS:-gitleaks} tmp rc raw
  command -v "$gl" >/dev/null 2>&1 || { found="gitleaks が見つからない"; return 2; }
  g rev-parse '@{u}' >/dev/null 2>&1 || { found="upstream が無いので、未pushの範囲を決められない"; return 2; }
  tmp=$(mktemp -d) || { found="一時フォルダを作れない"; return 2; }
  printf '%s' '{{ range . }}{{ .File }}:{{ .StartLine }}:{{ .RuleID }}{{ "\n" }}{{ end }}' > "$tmp/t.tmpl" || { rm -rf "$tmp"; found="検査用の一時ファイルを書けない"; return 2; }
  local cfg i=0 opts
  for cfg in gitleaks.toml gitleaks-pii.toml; do
    opts=(--no-banner --exit-code 2 --config "$here/$cfg" --report-format template --report-template "$tmp/t.tmpl")
    if [ -d "$dir/stock/raw" ]; then
      "$gl" dir "$dir/stock/raw" "${opts[@]}" --report-path "$tmp/r$((i+=1))" >/dev/null 2>&1; rc=$?
      [ "$rc" = 0 ] || [ "$rc" = 2 ] || { rm -rf "$tmp"; found="gitleaks dir が失敗した（終了コード $rc）"; return 2; }
    fi
    "$gl" git "$dir" "${opts[@]}" --log-opts="@{u}..HEAD -- stock/raw" --report-path "$tmp/r$((i+=1))" >/dev/null 2>&1; rc=$?
    [ "$rc" = 0 ] || [ "$rc" = 2 ] || { rm -rf "$tmp"; found="gitleaks git が失敗した（終了コード $rc）"; return 2; }
  done
  raw=$(cat "$tmp"/r? 2>/dev/null | tr '\\' '/' | sed 's#^.*stock/raw/#stock/raw/#' | sort -u)
  rm -rf "$tmp"
  [ -n "$raw" ] || { found=; return 0; }
  # メール・パス以外のルール（キー・トークン・秘密鍵・Authorization ヘッダ）は、すべて「キー」と表示する
  found=$(printf '%s\n' "$raw" | sed -e 's#:stock-email$#:メール#' -e 's#:stock-abs-path$#:パス#' -e '/:\(メール\|パス\)$/!s#:[^:]*$#:キー#')
  return 1
}

found=
scan; rc=$?
if [ "$rc" != 0 ]; then
  if [ "$rc" = 1 ]; then echo "判断ストック: 危ない情報が見つかったので push しない（ファイル:行:種別）" >&2
  else echo "判断ストック: 検査できなかったので push しない" >&2; fi
  printf '%s\n' "$found" >&2
  [ "$rc" = 1 ] && echo "（commit 済みで未 push の分に入っている場合は、ファイルを直しても止まり続ける。その commit を手で直す）" >&2
  printf '%s\n' "$found" > "$state"
  exit 0
fi
rm -f "$state"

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
echo "判断ストック: push に失敗した。commit は残してあり、次に push を実行したときに再び送る" >&2
exit 0
