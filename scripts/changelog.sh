#!/bin/zsh
# The in-app changelog (Settings > Changelog) lives in Backroom/Resources/Changelog.tsv:
#   version  area  key  plan  text
# version is a released number (1.0) or Unreleased; plan is yes for a line that comes with a paid plan.
# Every key names a shipped feature in scripts/changelog-features.tsv (key, file, proof text): each proof
# text must be in its file on a line Release builds compile (not under Backroom/Debug/, not in an
# #if DEBUG branch or the #else of #if !DEBUG). A commit trailer "Changelog: <key>" needs a line with that key.
#   scripts/changelog.sh check          checks all of that (gate: scripts/tests/changelog.test.sh)
#   scripts/changelog.sh list           prints the Unreleased lines
#   scripts/changelog.sh stamp <ver>    gives every Unreleased line the version <ver> at release
cd "${AMR_CHANGELOG_ROOT:-${0:A:h}/..}" || exit 1
data=Backroom/Resources/Changelog.tsv
registry=scripts/changelog-features.tsv
tab=$'\t'
[[ -f $data ]] || { print -r -- "changelog: $data is missing"; exit 1 }

case $1 in
  list)
    awk -F'\t' 'NR > 1 && $1 == "Unreleased" { printf "%s · %s%s\n", $2, $5, ($4 == "yes" ? " (plan)" : "") }' $data
    exit 0 ;;
  stamp)
    ver=$2
    [[ $ver =~ '^[0-9]+(\.[0-9]+)*$' ]] || { print -r -- "usage: scripts/changelog.sh stamp <version, like 1.1>"; exit 2 }
    cut -f1 $data | grep -qxF -- "$ver" && { print -r -- "changelog: $ver already has lines; pick a new version"; exit 1 }
    awk -F'\t' -v OFS='\t' -v ver=$ver 'NR > 1 && $1 == "Unreleased" { $1 = ver } { print }' $data > $data.new && mv $data.new $data
    print -r -- "changelog: Unreleased lines are now $ver"
    exit 0 ;;
  check) ;;
  *) print -r -- "usage: scripts/changelog.sh check | list | stamp <version>"; exit 2 ;;
esac

problems=()
[[ -f $registry ]] || { print -r -- "changelog: $registry is missing"; exit 1 }

release_lines() {
  awk '
    function cond(s) { if (s ~ /!DEBUG/) return "n"; if (s ~ /(^|[^A-Za-z_])DEBUG([^A-Za-z_]|$)/) return "d"; return "o" }
    /^[ \t]*#if[ \t(!]/ { depth++; kind[depth] = cond($0); other[depth] = 0; next }
    /^[ \t]*#elseif[ \t(!]/ { if (kind[depth] == "o" && cond($0) == "d") kind[depth] = "d"; else other[depth] = 1; next }
    /^[ \t]*#else/ { other[depth] = 1; next }
    /^[ \t]*#endif/ { if (depth > 0) depth--; next }
    {
      debug = 0
      for (i = 1; i <= depth; i++) if ((kind[i] == "d" && !other[i]) || (kind[i] == "n" && other[i])) debug = 1
      if (!debug) print
    }' $1
}

typeset -A known
n=0
while IFS=$tab read -r key file proof rest; do
  (( n++ == 0 )) && continue
  [[ -z $key ]] && continue
  if [[ -z $file || -z $proof || -n $rest ]]; then problems+=("$registry: '$key' needs exactly three columns: key, file, proof text"); continue; fi
  known[$key]=1
  if [[ ! -f $file ]]; then problems+=("$registry: '$key' is proven by $file, which is gone"); continue; fi
  if [[ $file == Backroom/Debug/* ]]; then problems+=("$registry: '$key' is proven by $file, which only Debug builds compile"); continue; fi
  if ! grep -qF -- "$proof" $file; then problems+=("$registry: '$key' is proven by '$proof' in $file, which is gone"); continue; fi
  release_lines $file | grep -qF -- "$proof" || problems+=("$registry: '$key' is proven by '$proof' in $file only inside a Debug-only branch (#if DEBUG, or the #else of #if !DEBUG): Release builds don't have it")
done < $registry

typeset -A lines seen
n=0
while IFS= read -r row; do
  (( n++ == 0 )) && continue
  [[ -z $row ]] && continue
  cols=("${(@ps:\t:)row}")
  if (( ${#cols} != 5 )); then problems+=("$data line $n: needs 5 columns (version, area, key, plan, text), has ${#cols}: $row"); continue; fi
  ver=$cols[1] area=$cols[2] key=$cols[3] plan=$cols[4] text=$cols[5]
  [[ $ver == Unreleased || $ver =~ '^[0-9]+(\.[0-9]+)*$' ]] || problems+=("$data line $n: version '$ver' is neither a number like 1.0 nor Unreleased")
  [[ $plan == yes || $plan == no ]] || problems+=("$data line $n: plan '$plan' must be yes or no")
  [[ -n $area && -n $text ]] || problems+=("$data line $n: area and text must not be empty")
  [[ -n ${known[$key]} ]] || problems+=("$data line $n: key '$key' is not a shipped feature in $registry (add it there with the file and text that prove it)")
  word=$(print -r -- "$text" | grep -oiE '(^|[^a-z])(pro|premium|paid|purchases?|purchased|subscriptions?|subscribers?|subscribed|tiers?|trials?|entitlements?)([^a-z]|$)' | head -1)
  [[ -n $word ]] && problems+=("$data line $n: '${word//[^A-Za-z]/}' names the paid plan in words, and the app bundle must not; set plan to yes instead")
  [[ -n ${seen[$row]} ]] && problems+=("$data line $n: the same line is there twice")
  seen[$row]=1
  lines[$key]=1
done < $data

if git rev-parse --git-dir >/dev/null 2>&1; then
  for key in ${(u)${(f)"$(git log --format='%(trailers:key=Changelog,valueonly,separator=%x0A)' 2>/dev/null | sed -nE 's/^[[:space:]]*([^[:space:]]+).*/\1/p')"}}; do
    [[ -n ${lines[$key]} ]] || problems+=("a commit says 'Changelog: $key' but $data has no line with key $key")
  done
fi

if (( ${#problems} )); then
  print -rl -- $problems
  exit 1
fi
print -r -- "changelog: ok"
