#!/usr/bin/env bash
# 未加工の生（対応する加工済みの記録がない生）のファイル名を、1行ずつ出力する。
# 生は capture-raw-decision が作る raw-decision の `.md`、加工済みは refine-decision が作る decision-record の `.md`。
#
# 使い方: list-unrefined.sh <生の置き場> <加工済みの置き場>
# 判定: 加工済みのフロントマターの `source:`（元の生のファイル名）に載っていない生を、未加工とする。
#   加工済みの置き場が無い、または空のときは、すべての生を未加工とする。
#   フロントマターに `discarded: true` がある生（偏見と訂正された生）は、未加工に含めない。
# 出力: 生のファイル名（ディレクトリ抜き）を、名前順に1行ずつ。未加工が無ければ何も出力しない。
# 終了コード: 0（成功。出力が空でもよい）、2（引数の誤り、または生の置き場が無い）
set -eu

if [ "$#" -ne 2 ]; then
  echo "使い方: list-unrefined.sh <生の置き場> <加工済みの置き場>" >&2
  exit 2
fi
raw=$1
refined=$2

if [ ! -d "$raw" ]; then
  echo "生の置き場が見つからない: $raw" >&2
  exit 2
fi

# 加工済みの `source:` の値（クォートと前後の空白を除く）を集める
sources=""
if [ -d "$refined" ]; then
  sources=$(
    for f in "$refined"/*.md; do
      [ -e "$f" ] || continue
      awk '
        NR == 1 && $0 != "---" { exit }
        NR > 1 && $0 == "---" { exit }
        /^source:/ {
          v = $0
          sub(/^source:[ \t]*/, "", v)
          sub(/[ \t\r]*$/, "", v)
          gsub(/^["\047]|["\047]$/, "", v)
          print v
          exit
        }
      ' "$f"
    done
  )
fi

for f in "$raw"/*.md; do
  [ -e "$f" ] || continue
  name=$(basename "$f")
  # discarded: true の生は加工しない
  if awk '
    NR == 1 && $0 != "---" { exit 1 }
    NR > 1 && $0 == "---" { exit 1 }
    /^discarded:[ \t]*true[ \t\r]*$/ { found = 1; exit 0 }
    END { if (!found) exit 1 }
  ' "$f"; then
    continue
  fi
  if ! printf '%s\n' "$sources" | grep -qxF -- "$name"; then
    printf '%s\n' "$name"
  fi
done | LC_ALL=C sort
