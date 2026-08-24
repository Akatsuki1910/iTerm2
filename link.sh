#!/usr/bin/env bash
set -euo pipefail

here="$(cd "$(dirname "${BASH_SOURCE[0]:-$0}")" && pwd)"
source "$here/common.sh"

while IFS= read -r file || [ -n "$file" ]; do
  file="${file%$'\r'}"
  [ -z "$file" ] && continue
  [ "${file:0:1}" = "#" ] && continue

  src="$dotfile_path/$file"
  dest="$HOME/$file"

  if [ ! -e "$src" ]; then
    echo "no repo file (skip): $file" >&2
    continue
  fi
  if [ "$src" -ef "$dest" ]; then
    echo "already linked    : $file"
    continue
  fi

  mkdir -p "$(dirname "$dest")"      # $HOME 側の親ディレクトリを作る
  ln -f "$src" "$dest"
  echo "linked            : $file"
done < "$here/files.txt"
