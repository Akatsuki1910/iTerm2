#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
source "$here/common.sh"

while IFS= read -r file || [ -n "$file" ]; do
  file="${file%$'\r'}"                  # CRLF 対策
  [ -z "$file" ] && continue            # 空行
  [ "${file:0:1}" = "#" ] && continue   # コメント

  src="$HOME/$file"
  dest="$dotfile_path/$file"

  if [ ! -e "$src" ]; then
    echo "missing (skip): $file" >&2
    continue
  fi
  if [ "$src" -ef "$dest" ]; then       # 同一 inode = リンク済み → コピー不要
    echo "linked  (skip): $file"
    continue
  fi

  mkdir -p "$(dirname "$dest")"
  cp -p "$src" "$dest"
  echo "copied        : $file"
done < "$here/files.txt"
