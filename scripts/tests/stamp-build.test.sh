#!/bin/zsh
cd ${0:A:h}/../.. || exit 1
tmpdir=$(mktemp -d) || exit 1
trap 'rm -rf $tmpdir' EXIT
mkdir -p $tmpdir/bin $tmpdir/build
cat > $tmpdir/bin/buddy <<EOF
#!/bin/sh
printf '%s\n' "\$*" >> $tmpdir/calls
EOF
cat > $tmpdir/bin/git <<'EOF'
#!/bin/sh
case "$*" in
  *"rev-parse --short HEAD"*) echo f4ce123 ;;
  *"status --porcelain"*) [ -n "$FAKE_DIRTY" ] && echo " M Backroom/App/BuildStamp.swift" ;;
esac
exit 0
EOF
chmod +x $tmpdir/bin/buddy $tmpdir/bin/git
fail=0
stamp() {
  rm -f $tmpdir/calls
  env PATH=$tmpdir/bin:$PATH AMR_PLISTBUDDY=$tmpdir/bin/buddy SRCROOT=$PWD TARGET_BUILD_DIR=$tmpdir/build INFOPLIST_PATH=Info.plist "$@" \
    bash scripts/stamp-build.sh > $tmpdir/out 2>&1
  added=$(grep '^-c Add' $tmpdir/calls 2>/dev/null)
}
want() {
  [[ $added == *"-c Add :AMRCommit string $1 $tmpdir/build/Info.plist"* ]] || { print -r -- "FAIL: $3: AMRCommit is not '$1' (Add lines: ${added:-none})"; fail=1 }
  [[ $added == *"-c Add :AMRBuiltAt string "${~2}" $tmpdir/build/Info.plist"* ]] || { print -r -- "FAIL: $3: AMRBuiltAt is not '$2' (Add lines: ${added:-none})"; fail=1 }
}
stamp
want f4ce123 "$(date '+%b %-d ')*" "no stamp settings: the real commit and time"
[[ $added != *screens* ]] || { print -r -- "FAIL: no stamp settings, yet 'screens' was stamped"; fail=1 }
stamp FAKE_DIRTY=1
want f4ce123+dirty "*" "a changed file: the commit is marked dirty"
stamp AMR_STAMP_COMMIT=screens AMR_STAMP_BUILT_AT=screens FAKE_DIRTY=1
want screens screens "AMR_STAMP_COMMIT and AMR_STAMP_BUILT_AT set: both are stamped as given"
(( fail )) || print -r -- "stamp-build: ok"
exit $fail
