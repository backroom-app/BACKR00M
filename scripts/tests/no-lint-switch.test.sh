#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/Backroom/Views $t/Tests/BackroomCoreTests
print -r -- 'let fine = 1' > $t/Backroom/Views/A.swift
AMR_GUARD_ROOT=$t zsh $here/no-lint-switch.sh >/dev/null || { echo "FAIL: a clean tree was refused"; exit 1 }
for line in '// swiftlint:disable:next no_raw_color' '// swiftlint:disable all' '/* swiftlint:enable no_task_sleep */' '// swiftlint:disable:this one_toast'; do
  print -r -- "$line" > $t/Backroom/Views/B.swift
  out=$(AMR_GUARD_ROOT=$t zsh $here/no-lint-switch.sh) && { echo "FAIL: '$line' in Backroom passed"; exit 1 }
  [[ $out == *B.swift* ]] || { echo "FAIL: the file is not named: $out"; exit 1 }
  rm $t/Backroom/Views/B.swift
done
print -r -- '// swiftlint:disable:next no_comments_in_cleaned_files' > $t/Tests/BackroomCoreTests/C.swift
AMR_GUARD_ROOT=$t zsh $here/no-lint-switch.sh >/dev/null && { echo "FAIL: a switch in Tests passed"; exit 1 }
rm $t/Tests/BackroomCoreTests/C.swift
zsh $here/no-lint-switch.sh || { echo "FAIL: the real tree switches lint off somewhere"; exit 1 }
echo "no-lint-switch: ok"
