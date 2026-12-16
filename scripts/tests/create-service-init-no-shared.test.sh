#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
service=$probe_root/Backroom/Backend/Create/CreateService.swift
push=$probe_root/Backroom/Backend/Support/PushDevices.swift
fail=0
initBody=$(awk '/^    init\(keychainPrefix:/ { on = 1 } on { print } on && /^    }$/ { exit }' $service)
[[ -n $initBody ]] || { print -r -- "FAIL CreateService.init(keychainPrefix:) not found"; exit 1 }
if print -r -- "$initBody" | grep -Eq '(^|[^_.[:alnum:]])(self\.)?session = '; then
  print -r -- "FAIL CreateService.init sets session through its setter, which runs didSet while CreateService.shared is still being made (launch crash: recursive dispatch_once): set _session = Published(initialValue:)"
  fail=1
fi
if print -r -- "$initBody" | grep -q 'CreateService\.shared'; then
  print -r -- "FAIL CreateService.init reads CreateService.shared"
  fail=1
fi
didSet=$(awk '/var session: Session\? \{/ { on = 1 } on { print } on && /^    }$/ { exit }' $service)
[[ -n $didSet ]] || { print -r -- "FAIL session's didSet not found"; exit 1 }
sync=$(print -r -- "$didSet" | grep -v 'Task {' )
if print -r -- "$sync" | grep -q 'CreateService\.shared'; then
  print -r -- "FAIL session's didSet reads CreateService.shared outside a Task"
  fail=1
fi
if print -r -- "$sync" | grep -Eq 'PushDevices\.start\(\)'; then
  print -r -- "FAIL session's didSet calls PushDevices.start(), which reads CreateService.shared: pass the signed-in state in"
  fail=1
fi
startBody=$(awk '/static func start\(/ { on = 1 } on { print } on && /^    }$/ { exit }' $push)
if print -r -- "$startBody" | sed 1d | grep -q 'CreateService\.shared'; then
  print -r -- "FAIL PushDevices.start's body reads CreateService.shared; take whether the user is signed in as a parameter"
  fail=1
fi
exit $fail
