#!/usr/bin/env bash
# 加工で新しくできた加工済みの記録を確認し、不完全なものを消す。残ったものだけを、呼び出し側が commit する。
#
# 使い方: settle-refined.sh <生の置き場> <加工済みの置き場> <加工前の一覧>
#   <加工前の一覧>: 加工を始める前の `ls <加工済みの置き場>` の出力を保存したファイル。
#   これに載っていないファイルを、新しくできたものとして確認する。既存のファイルには触れない。
# 残す条件（すべて満たすもの）:
#   - フロントマターに `type: decision-record` がある
#   - フロントマターの `source:` の値が、生の置き場にあるファイル名である
#   - 本文に、見出し `## 場面`、`## 案`、`## 選択`、`## 理由`、`## 一般化した選び方` がそろっている
# 出力: 残したものは `kept: <ファイル名>`、消したものは `removed: <ファイル名> (<理由>)` を、1行ずつ。
# 終了コード: 0（成功。消したものがあってもよい）、2（引数の誤り、または置き場や一覧が無い）
set -eu

if [ "$#" -ne 3 ]; then
  echo "使い方: settle-refined.sh <生の置き場> <加工済みの置き場> <加工前の一覧>" >&2
  exit 2
fi
raw=$1
refined=$2
before=$3

for d in "$raw" "$refined"; do
  [ -d "$d" ] || { echo "置き場が見つからない: $d" >&2; exit 2; }
done
[ -f "$before" ] || { echo "加工前の一覧が見つからない: $before" >&2; exit 2; }

# フロントマター内の指定キーの値を返す（前後の空白と引用符を除く）
front_value() { # ファイル キー
  awk -v key="$2" '
    NR == 1 && $0 != "---" { exit }
    NR > 1 && $0 == "---" { exit }
    index($0, key ":") == 1 {
      v = substr($0, length(key) + 2)
      sub(/^[ \t]*/, "", v); sub(/[ \t\r]*$/, "", v)
      gsub(/^["\047]|["\047]$/, "", v)
      print v
      exit
    }
  ' "$1"
}

problem_of() { # ファイル → 問題があれば理由を出力
  f=$1
  [ "$(front_value "$f" type)" = "decision-record" ] || { echo "type が decision-record でない"; return; }
  src=$(front_value "$f" source)
  [ -n "$src" ] && [ -f "$raw/$src" ] || { echo "source が生のファイル名でない"; return; }
  for h in "場面" "案" "選択" "理由" "一般化した選び方"; do
    grep -qx "## $h" "$f" || { echo "見出し「$h」が無い"; return; }
  done
}

for f in "$refined"/*.md; do
  [ -e "$f" ] || continue
  name=$(basename "$f")
  grep -qxF -- "$name" "$before" && continue
  reason=$(problem_of "$f")
  if [ -n "$reason" ]; then
    rm -f -- "$f"
    echo "removed: $name ($reason)"
  else
    echo "kept: $name"
  fi
done
