#!/bin/zsh
cd "${AMR_GUARD_ROOT:-${0:A:h}/..}" || exit 1
hits=$(grep -rnE 'swiftlint:(disable|enable)' Backroom Tests --include='*.swift' 2>/dev/null)
[[ -z $hits ]] && exit 0
print -r -- "no-lint-switch: SwiftLint rules are never switched off inline (swiftlint:disable / swiftlint:enable). Fix the code, or change the rule in .swiftlint.yml where the gate and the review see it:"
print -r -- "$hits"
exit 1
