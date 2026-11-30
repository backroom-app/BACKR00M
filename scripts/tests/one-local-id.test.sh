#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/App/Backend/Library $t/App/Views
print -r -- 'let id = "local.\(url.path)"' > $t/App/Backend/Library/DatabaseStore.swift
print -r -- 'let ok = DatabaseStore.localID(url)' > $t/App/Views/Good.swift
AMR_GUARD_ROOT=$t zsh $here/one-local-id.sh App >/dev/null || { echo "FAIL: allowed builder flagged"; exit 1; }
print -r -- 'let id = "local.\(fileURL.path)"' > $t/App/Views/Bad.swift
AMR_GUARD_ROOT=$t zsh $here/one-local-id.sh App >/dev/null && { echo "FAIL: hand-built id not caught"; exit 1; }
echo "one-local-id: ok"
