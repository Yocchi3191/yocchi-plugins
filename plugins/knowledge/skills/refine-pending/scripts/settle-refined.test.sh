#!/usr/bin/env bash
# settle-refined.sh の動作確認。使い方: bash settle-refined.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/settle-refined.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0

check() { # 名前 期待 実際
  if [ "$2" = "$3" ]; then echo "ok: $1"; else echo "NG: $1"; echo "  期待: $2"; echo "  実際: $3"; fail=1; fi
}

mkdir -p "$tmp/raw" "$tmp/refined"
R=2026-01-01_000001_r.md
touch "$tmp/raw/$R"
body='## 場面

## 案

## 選択

## 理由

## 一般化した選び方'

# 加工前からある記録（不完全でも触れない）
printf -- '---\ntype: decision-record\n---\n' > "$tmp/refined/old.md"
ls "$tmp/refined" > "$tmp/before.txt"

# 新しい記録: 完全なもの、途中で切れたもの、source が不正なもの
printf -- '---\ntype: decision-record\nsource: %s\n---\n\n%s\n' "$R" "$body" > "$tmp/refined/ok.md"
printf -- '---\ntype: decision-record\nsource: %s\n---\n\n## 場面\n' "$R" > "$tmp/refined/cut.md"
printf -- '---\ntype: decision-record\nsource: none.md\n---\n\n%s\n' "$body" > "$tmp/refined/badsrc.md"

out=$(bash "$script" "$tmp/raw" "$tmp/refined" "$tmp/before.txt")
check "issue_152_REQ_5_完全な新規は残す" "1" "$(printf '%s\n' "$out" | grep -c '^kept: ok.md$')"
check "issue_152_REQ_5_途中で切れた新規は消す" "no" "$([ -e "$tmp/refined/cut.md" ] && echo yes || echo no)"
check "issue_152_REQ_5_sourceが不正な新規は消す" "no" "$([ -e "$tmp/refined/badsrc.md" ] && echo yes || echo no)"
check "加工前からある記録は消さない" "yes" "$([ -e "$tmp/refined/old.md" ] && echo yes || echo no)"

bash "$script" "$tmp/raw" "$tmp/refined" "$tmp/none.txt" >/dev/null 2>&1; check "一覧なしは終了コード2" "2" "$?"

exit "$fail"
