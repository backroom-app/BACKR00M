#!/bin/zsh
cd "${0:A:h}/.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
fail=0
t=$(mktemp -d)
sid=test$$$RANDOM
owner='{"type":"user","message":{"content":"looks good, next"}}'
install='{"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":"scripts/sign-install.sh"}}]}}'
toolres='{"type":"user","message":{"content":[{"type":"tool_result","content":"ok"}]}}'
seventy='{"type":"assistant","message":{"content":[],"usage":{"input_tokens":10,"cache_read_input_tokens":355000}}}'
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
stop_hook block "$owner"$'\n'"$seventy" "chat 70% full, no handoff" b
stop_hook pass "$owner"$'\n'"$seventy" "first reminder shows only once" b
stop_hook block "$owner"$'\n'"$full" "chat 80% full, second reminder" b
stop_hook pass "$owner"$'\n'"$full" "second reminder shows only once" b
mkdir -p $t/docs && touch $t/docs/HANDOFF-2026-11-24-test.md
stop_hook pass "$owner"$'\n'"$full" "chat full, handoff written" c

out=$(print -r -- '{"tool_input":{"command":"scripts/sign-install.sh"}}' | CLAUDE_PROJECT_DIR=$PWD/.. hooks/after-install.py)
[[ $out == *"is on your phone (latest change:"* && $out == *"check list"* ]] || { print -r -- "after-install: missing stamp or check list: $out"; fail=1 }
out=$(print -r -- '{"tool_input":{"command":"scripts/install-commit.sh"}}' | CLAUDE_PROJECT_DIR=$PWD/.. hooks/after-install.py)
[[ $out == *"is on your phone (latest change:"* ]] || { print -r -- "after-install: silent after install-commit: $out"; fail=1 }
out=$(print -r -- '{"tool_input":{"command":"ls"}}' | hooks/after-install.py)
[[ -z $out ]] || { print -r -- "after-install: spoke on a non-install command"; fail=1 }
rm -rf $t $tmpdir/amr-warned-$sid*(N)
exit $fail
