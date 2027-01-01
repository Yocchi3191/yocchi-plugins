#!/usr/bin/env bash
# list-unrefined.sh の動作確認。使い方: bash list-unrefined.test.sh
set -u
here=$(cd "$(dirname "$0")" && pwd)
script="$here/list-unrefined.sh"
tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT
fail=0

check() { # 名前 期待 実際
  if [ "$2" = "$3" ]; then echo "ok: $1"; else echo "NG: $1"; echo "  期待: $2"; echo "  実際: $3"; fail=1; fi
}

A=2026-01-01_000001_a.md
B=2026-01-01_000002_b.md
C=2026-01-01_000003_c.md
mkdir -p "$tmp/raw" "$tmp/refined"
for n in "$A" "$B" "$C"; do printf -- '---\ntype: raw-decision\n---\n' > "$tmp/raw/$n"; done
# a と b は加工済みあり（b はクォート付き）。c は未加工
printf -- '---\ntype: decision-record\nsource: %s\n---\n' "$A" > "$tmp/refined/x1.md"
printf -- '---\ntype: decision-record\nsource: "%s"\n---\n' "$B" > "$tmp/refined/x2.md"

check "issue_152_REQ_2_未加工だけ出る" "$C" "$(bash "$script" "$tmp/raw" "$tmp/refined")"

# REQ-3: 未加工が無ければ出力が空
printf -- '---\nsource: %s\n---\n' "$C" > "$tmp/refined/x3.md"
check "issue_152_REQ_3_未加工なしは出力が空" "" "$(bash "$script" "$tmp/raw" "$tmp/refined")"

# REQ-5: 失敗した生（加工済みが残らない）は、再び未加工になる
rm "$tmp/refined/x3.md"
check "issue_152_REQ_5_加工済みが無い生は再び未加工" "$C" "$(bash "$script" "$tmp/raw" "$tmp/refined")"

check "加工済みの置き場なしは全件" "$(printf '%s\n%s\n%s' "$A" "$B" "$C")" "$(bash "$script" "$tmp/raw" "$tmp/none")"

bash "$script" "$tmp/none" "$tmp/refined" >/dev/null 2>&1; check "生の置き場なしは終了コード2" "2" "$?"

# issue_254_REQ_5: discarded: true の生は、加工済みが無くても未加工に出ない
D=2026-01-01_000004_d.md
E=2026-01-01_000005_e.md
printf -- '---\ntype: raw-decision\ndiscarded: true\n---\n' > "$tmp/raw/$D"
printf -- '---\ntype: raw-decision\ndiscarded: false\n---\n' > "$tmp/raw/$E"
check "issue_254_REQ_5_discarded の生は出ない" "$(printf '%s\n%s' "$C" "$E")" "$(bash "$script" "$tmp/raw" "$tmp/refined")"

exit "$fail"
