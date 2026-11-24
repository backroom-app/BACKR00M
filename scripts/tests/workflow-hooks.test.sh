#!/bin/zsh
cd "${0:A:h}/.."
fail=0
t=$(mktemp -d)
sid=test$$$RANDOM
owner='{"type":"user","message":{"content":"looks good, next"}}'
install='{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"scripts/sign-install.sh"}}]}}'
toolres='{"type":"user","message":{"content":[{"type":"tool_result","content":"ok"}]}}'
full='{"type":"assistant","message":{"content":[],"usage":{"input_tokens":10,"cache_read_input_tokens":400000}}}'
low='{"type":"assistant","message":{"content":[],"usage":{"input_tokens":10,"cache_read_input_tokens":50000}}}'

install_hook() {
  print -r -- "$2" > $t/tr.jsonl
  print -r -- "{\"session_id\":\"$sid$4\",\"transcript_path\":\"$t/tr.jsonl\",\"tool_input\":{\"command\":\"scripts/sign-install.sh\"}}" | hooks/one-install-per-batch.py 2>/dev/null
  [[ $? -eq $1 ]] || { print -r -- "install: expected $1 for case $3"; fail=1 }
}
install_hook 0 "$owner" "first install"
install_hook 2 "$owner"$'\n'"$install"$'\n'"$toolres" "second install before owner replied" a
install_hook 0 "$owner"$'\n'"$install"$'\n'"$toolres" "retried install goes through" a
install_hook 0 "$owner"$'\n'"$install"$'\n'"$toolres"$'\n'"$owner" "install after owner replied"

stop_hook() {
  print -r -- "$2" > $t/tr.jsonl
  out=$(print -r -- "{\"session_id\":\"$sid$4\",\"transcript_path\":\"$t/tr.jsonl\"}" | CLAUDE_PROJECT_DIR=$t hooks/handoff-when-full.py)
  if [[ $1 == block ]]; then [[ $out == *block* ]] || { print -r -- "stop: expected block for $3"; fail=1 }
  else [[ -z $out ]] || { print -r -- "stop: expected pass for $3"; fail=1 }; fi
}
stop_hook pass "$owner"$'\n'"$low" "chat not full"
stop_hook block "$owner"$'\n'"$full" "chat full, no handoff" b
stop_hook pass "$owner"$'\n'"$full" "reminder shows only once" b
mkdir -p $t/docs && touch $t/docs/HANDOFF-2026-11-24-test.md
stop_hook pass "$owner"$'\n'"$full" "chat full, handoff written" c

mkdir -p $t/app && print "x" > $t/app/A.swift
edit="{\"type\":\"assistant\",\"message\":{\"content\":[{\"type\":\"tool_use\",\"name\":\"Edit\",\"input\":{\"file_path\":\"$t/app/A.swift\"}}]}}"
gate_hook() {
  print -r -- "$owner"$'\n'"$edit" > $t/tr.jsonl
  out=$(print -r -- "{\"session_id\":\"${sid}g$4\",\"transcript_path\":\"$t/tr.jsonl\"}" | CLAUDE_PROJECT_DIR=$t hooks/gate-after-edits.py)
  [[ $out == *$2* ]] || { print -r -- "gate: expected $2 for $3, got: $out"; fail=1 }
}
gate_hook x block "edit with no gate pass" 1
gate_hook x block "second reminder" 1
gate_hook x systemMessage "lets go after two reminders" 1
sleep 1; touch $t/.gate-passed
gate_hook x "" "gate passed after the edit" 2
[[ -z $out ]] || { print -r -- "gate: expected silence after pass, got: $out"; fail=1 }
rm -f ${TMPDIR:-/tmp}/amr-gate-reminders-${sid}g*(N)
rm -rf $t ${TMPDIR:-/tmp}/amr-warned-$sid*(N)
exit $fail
