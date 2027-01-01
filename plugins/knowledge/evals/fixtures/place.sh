# 使い方: place <fixtures内の記録名> <作業ディレクトリでの置き先>
# scaffold.sh から source して使う。作業ディレクトリで実行される前提。
place() {
  mkdir -p "$(dirname "$2")" && cp "$(dirname "${BASH_SOURCE[0]}")/$1" "$2"
}
