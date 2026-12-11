#!/bin/zsh
cd "${0:A:h}/.."
root=${1:-Backroom}
fail=0
for f in ${(f)"$(grep -rl --include='*.swift' 'navigationBarDrawer(displayMode: .always)' $root)"}; do
  [[ -n $f ]] || continue
  hits=$(grep -nE '\.opacity\([^)]*[Ss]crolled|sharedBackgroundVisibility\([^)]*[Ss]crolled' $f)
  [[ -z $hits ]] && continue
  print -r -- "$f: this screen's search field always shows, but its top bar fades out on scroll and leaves the field alone. Keep the bar (owner, Dec 11):"
  print -r -- "$hits"
  fail=1
done
exit $fail
