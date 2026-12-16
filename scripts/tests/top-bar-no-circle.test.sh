#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
port="/Views/MC""UI/"
circles() {
  grep -rnE '(TopBarButton|TopBarMenu)\([^)]*systemName: *"[a-z0-9.]*\.circle(\.[a-z0-9.]*)?"' $1 --include='*.swift' | grep -vF "$port" | grep -vF '/Chroma/'
}
mkdir -p "$tmpdir"/App/Views/Stats
probe="$tmpdir/App/Views/Stats/RadioView.swift"
print -r -- 'TopBarMenu(systemName: "ellipsis", label: "Map Options") { }
TopBarButton(systemName: "clock.arrow.circlepath", label: "Library Changes", action: openHistory)' > $probe
[[ -z $(circles $tmpdir/App) ]] || { print "FAIL: ellipsis or clock.arrow.circlepath was taken for a circle variant"; exit 1 }
for symbol in ellipsis.circle questionmark.circle person.crop.circle ellipsis.circle.fill; do
  print -r -- "TopBarMenu(systemName: \"$symbol\", label: \"Options\") { }" > $probe
  [[ -n $(circles $tmpdir/App) ]] || { print "FAIL: the check let a top-bar menu with $symbol through"; exit 1 }
  print -r -- "TopBarButton(systemName: \"$symbol\", label: \"Help\") { show = true }" > $probe
  [[ -n $(circles $tmpdir/App) ]] || { print "FAIL: the check let a top-bar button with $symbol through"; exit 1 }
done
found=$(circles Backroom)
if [[ -n $found ]]; then
  print -r -- "FAIL a top-bar button or menu uses a symbol's circle variant (owner, Dec 16: ellipsis, not ellipsis.circle; clock.arrow.circlepath is fine):"
  print -r -- "$found"
  exit 1
fi
print "top-bar-no-circle: ok"
