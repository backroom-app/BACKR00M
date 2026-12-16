#!/bin/zsh
cd "${0:A:h}/../.." || exit 1
source scripts/tests/lib/probe-tree.sh
fail=0
file=$probe_root/Backroom/Views/Create/CreateView.swift
say() { echo "FAIL: $1"; fail=1; }
[ -f "$file" ] || { echo "FAIL: $file is missing"; exit 1; }
python3 - "$file" <<'PY' || fail=1
import re, sys
text = open(sys.argv[1]).read()
problems = []
email = re.search(r'TextField\("Email"[^\n]*\n((?:\s*\.[^\n]*\n){0,8})', text)
if not email:
    problems.append("the account's Email field is gone")
elif ".username" not in email.group(1):
    problems.append("the Email field next to a password must say .textContentType(.username) (alone or in a choice), so iOS pairs it with the password it fills and saves")
for m in re.finditer(r'SecureField\([^\n]*\n((?:\s*\.[^\n]*\n){0,6})', text):
    mods = m.group(1)
    if ".textContentType(" not in mods:
        problems.append("a SecureField in CreateView has no textContentType")
    elif ".newPassword" not in mods:
        problems.append("the sign-up password field must use .newPassword, so Use Strong Password fills it")
    elif ".password" not in mods.replace(".newPassword", ""):
        problems.append("the sign-in password field must use .password")
for p in problems:
    print("FAIL: " + p)
sys.exit(1 if problems else 0)
PY
aasa=website/.well-known/apple-app-site-association
if [ -f "$aasa" ]; then
  python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); apps=d["webcredentials"]["apps"]; assert any(a.endswith(".backroom.backroom.backroom") for a in apps)' "$aasa" 2>/dev/null \
    || say "$aasa must list the app under webcredentials.apps"
  grep -q "apple-app-site-association" website/_headers 2>/dev/null || say "website/_headers must serve apple-app-site-association as application/json"
else
  say "$aasa is missing (Saved Passwords and strong passwords need webcredentials)"
fi
[[ $fail = 0 ]] && echo "account-autofill: ok"
exit $fail
