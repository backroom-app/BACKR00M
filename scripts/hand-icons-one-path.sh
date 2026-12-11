#!/bin/zsh
cd "${0:A:h}/.."
mode=check
if [[ "$1" == "--list" ]]; then mode=list; shift; fi
root=${1:-Backroom}
baseline=${HAND_ICONS_BASELINE:-scripts/hand-icons-one-path.baseline}
tmp=$(mktemp -d); trap 'rm -rf "$tmp"' EXIT
grep -rn --include='*.swift' -E '(^|[^A-Za-z0-9_.])(UI)?Image\(systemName:|(^|[^A-Za-z0-9_])systemImage(Name)?:' $root \
  | grep -v '/Views/Shared/HandIcons.swift:' \
  | sed -E 's/^([^:]+):[0-9]+:[[:space:]]*/\1	/' | grep -vE '	//' | sort > $tmp/found
if [[ $mode == list ]]; then cat $tmp/found; exit 0; fi
if [[ -f $baseline ]]; then sort $baseline > $tmp/allowed; else : > $tmp/allowed; fi
new=$(comm -23 $tmp/found $tmp/allowed)
if [[ -n $new ]]; then
  print "Icons are hand-drawn everywhere (Settings > General > Icons): draw them through Views/Shared/HandIcons.swift (Image(icon:), Image(barIcon:), Label(_:icon:), Button(_:icon:), Menu(_:icon:), UIImage.icon(systemName:)), never Image(systemName:), UIImage(systemName:) or systemImage:."
  print -r -- "$new"
  exit 1
fi
exit 0
