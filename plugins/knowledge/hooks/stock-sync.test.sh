#!/usr/bin/env bash
# stock-sync.sh のテスト。一時ディレクトリに、リモートと2つのcloneを作って確かめる。
set -eu
here=$(cd "$(dirname "$0")" && pwd)
sync="$here/stock-sync.sh"
t=$(mktemp -d); trap 'rm -rf "$t"' EXIT
export GIT_AUTHOR_NAME=t GIT_AUTHOR_EMAIL=t@t GIT_COMMITTER_NAME=t GIT_COMMITTER_EMAIL=t@t
git init -q --bare -b main "$t/remote.git"
git clone -q "$t/remote.git" "$t/a" 2>/dev/null; git clone -q "$t/remote.git" "$t/b" 2>/dev/null
mkdir -p "$t/a/stock/raw"; touch "$t/a/stock/raw/.gitkeep"
git -C "$t/a" add -A; git -C "$t/a" commit -q -m init; git -C "$t/a" push -q -u origin main
git -C "$t/b" pull -q origin main; git -C "$t/b" branch -q --set-upstream-to=origin/main main

fail() { echo "NG: $1" >&2; exit 1; }

# 追記が push され、別のcloneで pull すると届く
echo x > "$t/a/stock/raw/r1.md"
STOCK_DIR="$t/a" bash "$sync" push
STOCK_DIR="$t/b" bash "$sync" pull
[ -f "$t/b/stock/raw/r1.md" ] || fail "別のcloneにr1が届かない"
echo "OK: push してから pull で届く"

# 衝突: bが先に push 済みのとき、aの push は取り込んでから通る
echo y > "$t/b/stock/raw/r2.md"; STOCK_DIR="$t/b" bash "$sync" push
echo z > "$t/a/stock/raw/r3.md"; STOCK_DIR="$t/a" bash "$sync" push
git -C "$t/remote.git" ls-tree -r --name-only main | grep -q r2.md || fail "r2が無い"
git -C "$t/remote.git" ls-tree -r --name-only main | grep -q r3.md || fail "r3が無い"
echo "OK: 衝突しても取り込んで push される"

# 場所が無いときは何もしない（終了コード0）
CLAUDE_MD=/nonexistent STOCK_DIR= bash "$sync" push || fail "場所なしで失敗"
echo "OK: 場所が無ければ何もしない"

# 失敗しても commit が残り、次回に送られる
git -C "$t/a" remote set-url origin "$t/none.git"
echo w > "$t/a/stock/raw/r4.md"; STOCK_DIR="$t/a" bash "$sync" push 2>/dev/null || fail "失敗で非0"
[ -n "$(git -C "$t/a" log '@{u}..HEAD' --oneline)" ] || fail "commit が残っていない"
git -C "$t/a" remote set-url origin "$t/remote.git"
STOCK_DIR="$t/a" bash "$sync" push
git -C "$t/remote.git" ls-tree -r --name-only main | grep -q r4.md || fail "r4が送られない"
echo "OK: 失敗しても記録は残り、次回に送られる"

# ---- issue #246: push前の検査（gitleaks が入った環境で走らせる） ----
# REQ の中身は issue #246 の本文を参照。要約: REQ-1 未push分も検査 / REQ-2,3 キー・メール・パスの検出 /
# REQ-4,5,6 止めて場所を示し、文字列は出さず、ファイルは残す / REQ-7 問題なしなら push / REQ-8 検査できなければ push しない /
# REQ-9 終了コード0 / REQ-10 50秒以内（hook の timeout） / REQ-11,12,13 状態ファイルの書き込み・表示・削除
command -v gitleaks >/dev/null 2>&1 || fail "gitleaks が無いので検査のテストを走らせられない"
remote_has() { git -C "$t/remote.git" ls-tree -r --name-only main | grep -q "$1"; }
state="$t/a/.git/stock-scan-blocked"
# ダミーのキー。連番のような文字列は、gitleaks がダミーとみなして検出しないので、ばらつきのある文字列にする
tok="ghp_Xk9fQ2LmZpR7vT4nB8wYc1HdJ6sAeU3oGqVi"

# REQ-1,2,4,5,6,9,11: キーの形が見つかると、commit も push もせず、文字列は出さず、ファイルは残り、終了コードは0
echo "token=$tok" > "$t/a/stock/raw/k1.md"
out=$(STOCK_DIR="$t/a" bash "$sync" push 2>&1) || fail "検査で止めたとき非0"
remote_has k1.md && fail "キー入りが push された"
echo "$out" | grep -q 'k1.md:1:キー' || fail "ファイル名・行・種別が出ない: $out"
echo "$out" | grep -q "$tok" && fail "見つかった文字列が出ている"
[ -f "$t/a/stock/raw/k1.md" ] || fail "追記分が消えた"
grep -q 'k1.md:1:キー' "$state" || fail "状態ファイルが無い"
grep -q "$tok" "$state" && fail "状態ファイルに文字列がある"
echo "OK: キーは検出して止める（REQ-1,2,4,5,6,9,11）"

# REQ-12: 開始時の pull が、状態ファイルの内容を標準出力に出す
STOCK_DIR="$t/a" bash "$sync" pull 2>/dev/null | grep -q 'k1.md:1:キー' || fail "pull が状態を表示しない"
echo "OK: 次の開始時に表示される（REQ-12）"

# REQ-13,7: 直すと通常どおり push され、状態ファイルが消える
echo "token=removed" > "$t/a/stock/raw/k1.md"
STOCK_DIR="$t/a" bash "$sync" push
remote_has k1.md || fail "直したのに push されない"
[ ! -f "$state" ] || fail "状態ファイルが消えない"
echo "OK: 直すと push され、状態が消える（REQ-7,13）"

# REQ-2,3: メール、ユーザー名入りの絶対パス、秘密鍵のヘッダ行、Authorization ヘッダ
printf 'mail me: someone@example.com\n' > "$t/a/stock/raw/m1.md"
out=$(STOCK_DIR="$t/a" bash "$sync" push 2>&1)
echo "$out" | grep -q 'm1.md:1:メール' || fail "メールを検出しない: $out"
rm "$t/a/stock/raw/m1.md"
for p in 'C:\Users\taro\x' '/home/taro/x' '/Users/taro/x'; do
  printf 'see %s\n' "$p" > "$t/a/stock/raw/p1.md"
  out=$(STOCK_DIR="$t/a" bash "$sync" push 2>&1)
  echo "$out" | grep -q 'p1.md:1:パス' || fail "パス $p を検出しない: $out"
done
rm "$t/a/stock/raw/p1.md"
printf -- '-----BEGIN RSA PRIVATE KEY-----\n' > "$t/a/stock/raw/h1.md"
out=$(STOCK_DIR="$t/a" bash "$sync" push 2>&1)
echo "$out" | grep -q 'h1.md:1:キー' || fail "秘密鍵のヘッダ行を検出しない: $out"
printf 'Authorization: Bearer abc123def456\n' > "$t/a/stock/raw/h1.md"
out=$(STOCK_DIR="$t/a" bash "$sync" push 2>&1)
echo "$out" | grep -q 'h1.md:1:キー' || fail "Authorization ヘッダを検出しない: $out"
rm "$t/a/stock/raw/h1.md"
echo "OK: メール・パス・秘密鍵のヘッダ行・Authorization ヘッダを検出する（REQ-2,3）"

# REQ-1: commit 済みで未pushの分も検査する
echo "token=$tok" > "$t/a/stock/raw/k2.md"
git -C "$t/a" add stock/raw/k2.md; git -C "$t/a" commit -q -m k2
git -C "$t/a" rm -q -f stock/raw/k2.md; git -C "$t/a" commit -q -m k2rm
out=$(STOCK_DIR="$t/a" bash "$sync" push 2>&1)
echo "$out" | grep -q 'k2.md:1:キー' || fail "未pushのcommitを検査しない: $out"
remote_has k2.md && fail "未pushのcommit内のキーが push された"
git -C "$t/a" reset -q --hard origin/main
echo "OK: commit 済み未pushの分も検査する（REQ-1）"

# REQ-8: 検査できないとき（gitleaks が無い）は push しない
echo ok > "$t/a/stock/raw/n1.md"
out=$(GITLEAKS=/nonexistent/gitleaks STOCK_DIR="$t/a" bash "$sync" push 2>&1) || fail "検査失敗で非0"
remote_has n1.md && fail "検査できないのに push された"
echo "$out" | grep -q 'gitleaks が見つからない' || fail "理由が出ない: $out"
echo "OK: 検査できなければ push しない（REQ-8）"

# REQ-7,10: 何も無ければ、これまでどおり push され、hook の timeout（50秒）に収まる
s=$(date +%s)
STOCK_DIR="$t/a" bash "$sync" push
[ $(( $(date +%s) - s )) -lt 50 ] || fail "検査が50秒を超えた"
remote_has n1.md || fail "問題が無いのに push されない"
echo "OK: 問題なしなら push され、50秒に収まる（REQ-7,10）"
