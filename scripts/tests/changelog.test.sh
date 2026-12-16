#!/bin/zsh
cd "${0:A:h}/../.."
repo=$PWD
app=Backroom
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail() { print -r -- "FAIL $1"; exit 1 }
tool=$repo/scripts/changelog.sh
[[ -f $tool ]] || fail "scripts/changelog.sh is missing: it checks the changelog, lists unreleased lines and stamps a version"

out=$(zsh $tool check 2>&1) || fail "the real changelog does not pass its check: $out"

tab=$'\t'
fixture() {
  rm -rf $tmpdir/r; mkdir -p $tmpdir/r/Backroom/Resources $tmpdir/r/Backroom/Views $tmpdir/r/Backroom/Debug $tmpdir/r/scripts
  r=$tmpdir/r
  (cd $r && git init -q . && git config user.email t@t && git config user.name t)
  print -r -- "version${tab}area${tab}key${tab}plan${tab}text" > "$r/Backroom/Resources/Changelog.tsv"
  print -r -- "key${tab}file${tab}proof" > "$r/scripts/changelog-features.tsv"
  cat > "$r/Backroom/Views/Shown.swift" <<'EOF'
struct ShownView {}
#if DEBUG
struct OnlyDebug {}
#if os(iOS)
struct NestedDebug {}
#endif
struct StillDebug {}
#endif
#if !DEBUG
struct ReleaseSide {}
#else
struct DebugElse {}
#endif
#if os(iOS)
struct PhoneSide {}
#endif
EOF
  print -r -- 'struct DebugFolder {}' > "$r/Backroom/Debug/Tool.swift"
}
line() { print -r -- "$1${tab}$2${tab}$3${tab}$4${tab}$5" >> $tmpdir/r/Backroom/Resources/Changelog.tsv }
feature() { print -r -- "$1${tab}$2${tab}$3" >> $tmpdir/r/scripts/changelog-features.tsv }
commit() { (cd $tmpdir/r && git add -A && git commit -qm "$1") }
check() { AMR_CHANGELOG_ROOT=$tmpdir/r zsh $tool check 2>&1 }
passes() { out=$(check) || fail "$1: $out" }
refuses() { out=$(check) && fail "$1"; print -r -- "$out" | grep -qiF -- "$2" || fail "$1 (said: $out)" }

fixture
line 1.0 Library shown no "See your songs."
line 1.0 Library phone yes "Plays on the phone."
feature shown Backroom/Views/Shown.swift 'struct ShownView'
feature phone Backroom/Views/Shown.swift 'struct PhoneSide'
feature phone Backroom/Views/Shown.swift 'struct ReleaseSide'
commit "start"
passes "a line whose feature has a Release proof"

fixture; line 1.0 Library ghost no "Not built."; commit x
refuses "a line naming a key that is not in the feature registry passes" "ghost"

fixture; line 1.0 Library gone no "Gone."; feature gone Backroom/Views/Missing.swift 'struct Missing'; commit x
refuses "a feature whose proof file is gone passes" "Missing.swift"

fixture; line 1.0 Library moved no "Moved."; feature moved Backroom/Views/Shown.swift 'struct Renamed'; commit x
refuses "a feature whose proof text is gone passes" "struct Renamed"

for name in OnlyDebug NestedDebug StillDebug DebugElse; do
  fixture; line 1.0 Library dbg no "Debug."; feature dbg Backroom/Views/Shown.swift "struct $name"; commit x
  refuses "a feature proven only inside a Debug-only branch ($name) passes" "Debug"
done

fixture; line 1.0 Library folder no "Debug tool."; feature folder Backroom/Debug/Tool.swift 'struct DebugFolder'; commit x
refuses "a feature proven only by a file under Backroom/Debug passes" "Debug"

fixture; line 1.0 Library half no "Half."; feature half Backroom/Views/Shown.swift 'struct ShownView'; feature half Backroom/Views/Shown.swift 'struct OnlyDebug'; commit x
refuses "a feature with one Release proof and one Debug-only proof passes" "OnlyDebug"

fixture; line 1.0 Library shown maybe "Bad flag."; feature shown Backroom/Views/Shown.swift 'struct ShownView'; commit x
refuses "a line whose plan column is neither yes nor no passes" "plan"

fixture; print -r -- "1.0${tab}Library${tab}shown" >> $tmpdir/r/Backroom/Resources/Changelog.tsv; feature shown Backroom/Views/Shown.swift 'struct ShownView'; commit x
refuses "a line with missing columns passes" "column"

fixture; line one Library shown no "Bad version."; feature shown Backroom/Views/Shown.swift 'struct ShownView'; commit x
refuses "a line whose version is neither a number nor Unreleased passes" "version"

fixture; line 1.0 Library shown no "Free 7-day trial."; feature shown Backroom/Views/Shown.swift 'struct ShownView'; commit x
refuses "a line that names the paid plan in words passes (the bundle must not say it)" "trial"

fixture; line 1.0 Library shown no "Same."; line 1.0 Library shown no "Same."; feature shown Backroom/Views/Shown.swift 'struct ShownView'; commit x
refuses "the same line twice passes" "twice"

fixture; line 1.0 Library shown no "See your songs."; feature shown Backroom/Views/Shown.swift 'struct ShownView'; commit "start"
(cd $tmpdir/r && git commit -q --allow-empty -m $'Add queue\n\nChangelog: queue')
refuses "a commit with a Changelog: trailer whose line is missing passes" "queue"
line Unreleased Library queue no "A queue."; feature queue Backroom/Views/Shown.swift 'struct ShownView'; commit "line for queue"
passes "a Changelog: trailer whose line was added afterwards"
(cd $tmpdir/r && git commit -q --allow-empty -m $'Changelog: a new screen\n\nThe subject only names the screen.')
passes "a subject line that starts with Changelog: (it is not a trailer)"

out=$(AMR_CHANGELOG_ROOT=$tmpdir/r zsh $tool list 2>&1) || fail "changelog.sh list failed: $out"
print -r -- "$out" | grep -qF "A queue." || fail "list does not show the unreleased line"
print -r -- "$out" | grep -qF "See your songs." && fail "list shows a line already released in 1.0"
out=$(AMR_CHANGELOG_ROOT=$tmpdir/r zsh $tool stamp 1.1 2>&1) || fail "changelog.sh stamp 1.1 failed: $out"
grep -qF "1.1${tab}Library${tab}queue" $tmpdir/r/Backroom/Resources/Changelog.tsv || fail "stamp 1.1 does not give the unreleased line its version"
grep -qF "1.0${tab}Library${tab}shown" $tmpdir/r/Backroom/Resources/Changelog.tsv || fail "stamp 1.1 changed a released line"
out=$(AMR_CHANGELOG_ROOT=$tmpdir/r zsh $tool list 2>&1)
print -r -- "$out" | grep -qF "A queue." && fail "list still shows the line after stamping"
out=$(AMR_CHANGELOG_ROOT=$tmpdir/r zsh $tool stamp 1.0 2>&1) && fail "stamp accepts a version already in the changelog"

grep -q '^1\.0'$'\t' $app/Resources/Changelog.tsv || fail "the changelog has no Backroom 1.0 lines"
view=$app/Views/Settings/RoadmapView.swift
grep -q 'Changelog\.' $view || fail "the Changelog screen does not read its lines from Changelog (Backroom/Core/Support/Changelog.swift)"
grep -qE '\[\(String, String\)\]' $view && fail "the Changelog screen still writes its own lines in code"
grep -q 'forResource: "Changelog", withExtension: "tsv"' $app/Core/Support/Changelog.swift || fail "Changelog does not read Backroom/Resources/Changelog.tsv"
grep -q 'Changelog:' CLAUDE.md && grep -q 'scripts/changelog.sh' CLAUDE.md || fail "CLAUDE.md has no rule row for the changelog and its Changelog: trailer"
print "changelog: ok"
