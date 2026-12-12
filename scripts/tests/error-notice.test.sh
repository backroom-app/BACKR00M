#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
dir=scripts/tests/error-notice
views=$tmpdir/Backroom/Views/Settings
mkdir -p $views
cp $dir/bad/*.swift $dir/good/*.swift $views/
count() { swiftlint lint --quiet --no-cache --config .swiftlint.yml --only-rule $1 $2 2>&1 | grep -c "($1)" }
fail=0
[[ $(count one_error_notice $views/RawDescription.swift) -ge 1 ]] || { print -r -- "FAIL: a screen that shows error.localizedDescription passed: notice text comes from ErrorNotice.text, which gives nothing for a cancelled request (owner, Dec 12: a toast that just says cancelled)"; fail=1 }
[[ $(count one_cancellation_check $views/HandCancel.swift) -ge 1 ]] || { print -r -- "FAIL: a screen with a hand-written cancellation check passed: screens use error.isCancellation too"; fail=1 }
[[ $(count one_error_notice $views/NoticeText.swift) -eq 0 && $(count one_cancellation_check $views/NoticeText.swift) -eq 0 ]] || { print -r -- "FAIL: the shared way (ErrorNotice.text, error.isCancellation) was flagged"; fail=1 }
for rule in one_error_notice one_cancellation_check; do
  out=$(swiftlint lint --quiet --strict --only-rule $rule --baseline .swiftlint-baseline.json 2>&1) || { print -r -- "FAIL: the app breaks $rule:"; print -r -- "$out"; fail=1 }
done
[[ -f Backroom/Core/Shared/ToastText.swift ]] && { print -r -- "FAIL: the toast still filters notices by their text (ToastText): screens give no notice for a cancelled request instead"; fail=1 }
[[ $fail -eq 0 ]] && print "error-notice: ok"
exit $fail
