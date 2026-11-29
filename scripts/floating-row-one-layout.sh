#!/bin/sh
root="${1:-$(dirname "$0")/../AppleMusicReplica}"
hits=$(grep -rnE '\b(floatingButtonInset|buttonInset)\b' "$root" --include='*.swift' | grep -v '/MCUI/')
rows=$(grep -rlE 'struct (FloatingUniversalButton|FloatingRowPlacement)\b' "$root" --include='*.swift')
for f in $rows; do
  more=$(awk -v f="$f" '
    /^(private |fileprivate )?struct (FloatingUniversalButton|FloatingRowPlacement)[: ]/ { inside=1 }
    inside && /^}/ { inside=0 }
    inside && /\.(padding|safeAreaPadding|offset)\([^)]*[0-9]/ { print f ":" NR ": " $0 }
    inside && !/@State/ && /(let|var) [A-Za-z]+(: CGFloat)? *= *[0-9]/ { print f ":" NR ": " $0 }
  ' "$f")
  hits="$hits${more:+
$more}"
done
hits=$(printf '%s\n' "$hits" | sed '/^$/d')
[ -z "$hits" ] || { echo "Floating bottom rows take their side inset and gap only from BottomStack (no hand-set padding, offset or inset numbers):"; echo "$hits"; exit 1; }
