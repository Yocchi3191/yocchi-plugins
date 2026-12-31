#!/usr/bin/env bash
# issue #147 のテスト（処理待ちの一覧: enqueue / pull の表示 / extract / done）。gitleaks は要らない。
# REQ-8（push は #246 の検査を通る）は stock-sync.test.sh が確かめる。
set -eu
here=$(cd "$(dirname "$0")" && pwd)
sync="$here/stock-sync.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
git init -q --bare -b main "$t/remote.git"
git clone -q "$t/remote.git" "$t/a" 2>/dev/null
mkdir -p "$t/a/stock/raw"; touch "$t/a/stock/raw/.gitkeep"
git -C "$t/a" add -A; git -C "$t/a" commit -q -m init; git -C "$t/a" push -q -u origin main
q="$t/a/.git/stock-pending"
fail() { echo "NG: $1" >&2; exit 1; }
enq() { printf '{"session_id":"%s","transcript_path":"%s","hook_event_name":"SessionEnd","reason":"other"}' "$1" "$2" | STOCK_DIR="$t/a" bash "$sync" enqueue; }

# 会話の記録（jsonl）。発言2件、ツール結果1件、システム注入1件
tr1="$t/s1.jsonl"
{
  echo '{"type":"user","message":{"role":"user","content":"名前はAにして"}}'
  echo '{"type":"assistant","message":{"role":"assistant","content":[{"type":"text","text":"はい。\n2行目"},{"type":"tool_use","name":"Bash","input":{}}]}}'
  echo '{"type":"user","message":{"role":"user","content":[{"type":"tool_result","content":"TOOLOUT"}]}}'
  echo '{"type":"user","isMeta":true,"message":{"role":"user","content":"<system-reminder>SYS</system-reminder>"}}'
} > "$tr1"

issue_147_REQ_1_enqueue_appends_and_dedups() {
  enq s1 "$tr1"; enq s1 "$tr1"; enq s2 "$t/none.jsonl"
  [ "$(wc -l < "$q")" = 2 ] || fail "REQ-1 同じセッションが二重に追記された、または追記されない: $(cat "$q")"
  grep -q "^s1	$tr1	" "$q" || fail "REQ-1 識別子とパスが書かれない"
  # 失敗しても終了コード0（入力が壊れている）
  echo 'not json' | STOCK_DIR="$t/a" bash "$sync" enqueue 2>/dev/null || fail "REQ-1 壊れた入力で非0"
  echo "OK: REQ-1"
}
issue_147_REQ_2_enqueue_is_fast_and_does_not_push() {
  echo "x" > "$t/a/stock/raw/new.md"
  git -C "$t/a" remote set-url origin "$t/none.git"
  s=$(date +%s%N)
  GITLEAKS=/nonexistent enq s3 "$tr1" 2>/dev/null || fail "REQ-2 非0"
  ms=$(( ($(date +%s%N) - s) / 1000000 ))
  [ "$ms" -lt 1500 ] || fail "REQ-2 ${ms}ms かかった"
  [ -z "$(git -C "$t/a" log '@{u}..HEAD' --oneline)" ] || fail "REQ-2 commit された"
  git -C "$t/a" remote set-url origin "$t/remote.git"; rm "$t/a/stock/raw/new.md"
  echo "OK: REQ-2 (${ms}ms)"
}
issue_147_REQ_3_transcript_is_not_copied() {
  git -C "$t/a" status --porcelain | grep -q . && fail "REQ-3 作業ツリーが変わった: $(git -C "$t/a" status --porcelain)"
  echo "OK: REQ-3"
}
issue_147_REQ_4_pull_shows_counts_and_instruction() {
  out=$(STOCK_DIR="$t/a" bash "$sync" pull 2>/dev/null)
  echo "$out" | grep -q '処理待ち.*3' || fail "REQ-4 件数が出ない: $out"
  echo "$out" | grep -q 'extract' && echo "$out" | grep -q 'done' && echo "$out" | grep -q 'push' || fail "REQ-4 指示が出ない: $out"
  echo "$out" | grep -q 's1' || fail "REQ-4 識別子が出ない"
  echo "r" > "$t/a/stock/raw/unpushed.md"
  out=$(STOCK_DIR="$t/a" bash "$sync" pull 2>/dev/null)
  echo "$out" | grep -q '未 push.*1' || fail "REQ-4 未pushの件数が出ない: $out"
  rm "$t/a/stock/raw/unpushed.md"
  # どちらも 0 件なら何も出ない
  : > "$q"
  [ -z "$(STOCK_DIR="$t/a" bash "$sync" pull 2>/dev/null)" ] || fail "REQ-4 0件なのに出力がある"
  echo "OK: REQ-4"
}
issue_147_REQ_5_extract_text_only_in_chunks() {
  enq s1 "$tr1"; enq gone "$t/missing.jsonl"
  out=$(STOCK_DIR="$t/a" bash "$sync" extract s1 1)
  echo "$out" | grep -q '名前はAにして' && echo "$out" | grep -q '2行目' || fail "REQ-5 発言が出ない: $out"
  echo "$out" | grep -q 'TOOLOUT\|SYS\|tool_use' && fail "REQ-5 発言以外が混ざる: $out"
  echo "$out" | head -n 1 | grep -q '^# 抜粋 1/1' || fail "REQ-5 先頭に抜粋の番号がない: $out"
  # 200行で区切る（450行 → 3抜粋）
  big="$t/big.jsonl"; for i in $(seq 1 450); do echo "{\"type\":\"user\",\"message\":{\"role\":\"user\",\"content\":\"行$i\"}}"; done > "$big"
  enq big "$big"
  for n in 1 2 3; do
    c=$(STOCK_DIR="$t/a" bash "$sync" extract big $n | tail -n +2 | wc -l)
    [ "$c" -le 200 ] || fail "REQ-5 抜粋 $n が 200 行を超える: $c"
  done
  STOCK_DIR="$t/a" bash "$sync" extract big 1 | head -n 1 | grep -q '^# 抜粋 1/3' || fail "REQ-5 総数が違う"
  STOCK_DIR="$t/a" bash "$sync" extract big 3 | grep -q '行450' || fail "REQ-5 末尾が出ない"
  # パスが無いときは行を消す
  STOCK_DIR="$t/a" bash "$sync" extract gone 1 >/dev/null 2>&1 || true
  grep -q '^gone	' "$q" && fail "REQ-5 欠けたパスの行が残る"
  echo "OK: REQ-5"
}
issue_147_REQ_7_done_removes_and_unfinished_stays() {
  STOCK_DIR="$t/a" bash "$sync" done big
  grep -q '^big	' "$q" && fail "REQ-7 done で消えない"
  grep -q '^s1	' "$q" || fail "REQ-7 done 前の記録が消えた"
  STOCK_DIR="$t/a" bash "$sync" done nonexistent || fail "REQ-7 無い識別子で非0"
  echo "OK: REQ-7"
}

issue_147_REQ_1_enqueue_appends_and_dedups
issue_147_REQ_2_enqueue_is_fast_and_does_not_push
issue_147_REQ_3_transcript_is_not_copied
issue_147_REQ_4_pull_shows_counts_and_instruction
issue_147_REQ_5_extract_text_only_in_chunks
issue_147_REQ_7_done_removes_and_unfinished_stays
echo "全部 OK"
