#!/bin/sh
root=${1:-.}
label=$(git -C "$root" rev-parse --short HEAD 2>/dev/null || echo unknown)
if [ -n "$(git -C "$root" status --porcelain --untracked-files=no 2>/dev/null)" ] ||
  [ -n "$(git -C "$root" ls-files --others --exclude-standard -- Backroom docs/legal 2>/dev/null)" ]; then
  label="$label+dirty"
fi
echo "$label"
