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
