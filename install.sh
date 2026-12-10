#!/bin/sh
set -e
dir=$(cd "$(dirname "$0")" && pwd)
line="source \"$dir/tabsplash.zsh\""
grep -qF "$line" ~/.zshrc 2>/dev/null || echo "$line" >> ~/.zshrc
echo "tabsplash installed. Open a new Terminal tab and click Allow if macOS asks."
