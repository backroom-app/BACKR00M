#!/bin/zsh
cd "${0:A:h}/../.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
app=$PWD/AppleMusicReplica
fail=0
view=$app/Views/Create/CreateView.swift
helper=$app/Backend/Create/EmailCode.swift
sheet=$(sed -n '/^private struct CodeSheet/,/^}/p' $view)
[[ -n $sheet ]] || { print -r -- "FAIL CreateView.swift has no CodeSheet"; exit 1 }
print -r -- "$sheet" | grep -qE 'prefix\(6\)|0\.\.<6|count == 6|of 6 digits' && { print -r -- "FAIL the code sheet keeps, shows or sends only 6 digits; Supabase codes can be 6 to 10"; fail=1 }
for use in 'EmailCode.digits(in:' 'EmailCode.submits(from:' 'EmailCode.boxes(for:' 'EmailCode.canSubmit('; do
  print -r -- "$sheet" | grep -qF "$use" || { print -r -- "FAIL the code sheet does not use $use"; fail=1 }
done
print -r -- "$sheet" | grep -qF '.textContentType(.oneTimeCode)' || { print -r -- "FAIL the code sheet lost the one-time-code autofill"; fail=1 }
[[ -f $helper ]] || { print -r -- "FAIL no EmailCode helper at Backend/Create/EmailCode.swift"; exit 1 }
grep -vE '^import Foundation$|^$' $helper | grep -q '^import ' && { print -r -- "FAIL EmailCode.swift imports more than Foundation"; fail=1 }
out=$tmpdir/email-code-test
if ! swiftc -swift-version 6 -o "$out" "$helper" scripts/tests/email-code/main.swift >$tmpdir/build.log 2>&1; then
  echo "FAIL the email code test does not build:"; grep -m3 'error:' $tmpdir/build.log; exit 1
fi
SWIFT_BACKTRACE=enable=no "$out" || fail=1
exit $fail
