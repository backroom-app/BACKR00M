#!/bin/zsh
cd "${0:A:h}/.."
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
export TMPDIR=$tmpdir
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
head_subj=$(git -C .. log -1 --format=%s)
for prev in $(git -C .. rev-list --abbrev-commit --skip=1 --max-count=50 HEAD); do
  subj=$(git -C .. log -1 --format=%s $prev)
  [[ $subj != $head_subj ]] && break
done
out=$(python3 -c 'import json,sys; print(json.dumps({"tool_input":{"command":"scripts/install-commit.sh "+sys.argv[1]},"tool_response":{"stdout":"Installing %s (Dec 1 1:00PM)\n" % sys.argv[1]}}))' $prev | CLAUDE_PROJECT_DIR=$PWD/.. hooks/after-install.py | python3 -c 'import json,sys; print(json.load(sys.stdin)["hookSpecificOutput"]["additionalContext"])')
[[ $out == *"latest change: $subj)"* ]] || { print -r -- "after-install: named the wrong commit for $prev: $out"; fail=1 }
out=$(print -r -- '{"tool_input":{"command":"scripts/install-commit.sh","run_in_background":true}}' | CLAUDE_PROJECT_DIR=$PWD/.. hooks/after-install.py)
[[ $out == *"not on the phone yet"* && $out != *"Build "*"is on your phone (latest change:"* ]] || { print -r -- "after-install: claimed a landed build for an install still running: $out"; fail=1 }
out=$(print -r -- '{"tool_input":{"command":"ls"}}' | hooks/after-install.py)
[[ -z $out ]] || { print -r -- "after-install: spoke on a non-install command"; fail=1 }
payload() {
  python3 -c 'import json,sys; print(json.dumps({"session_id":sys.argv[2],"transcript_path":sys.argv[3],"tool_input":{"command":sys.argv[1]}}))' "$1" "$2" "$3"
}
used() {
  python3 -c 'import json,sys; print(json.dumps({"type":"assistant","message":{"content":[{"type":"tool_use","name":"Bash","input":{"command":sys.argv[1]}}]}}))' "$1"
}
notice() {
  payload "$1" x x | CLAUDE_PROJECT_DIR=$PWD/.. hooks/after-install.py
}

n=0
mentions=(
  "pgrep -fl 'sign-install|install-commit|app-typecheck'"
  "date && pgrep -fl 'sign-install|xcodebuild' | cut -c1-200; true"
  "cat scripts/install-commit.sh"
  "cat < scripts/sign-install.sh"
  "grep -n sign-install gate.sh"
  "git add scripts/sign-install.sh && git commit -m 'sign-install.sh retries; install-commit.sh waits'"
  "zsh -n scripts/sign-install.sh"
  $'cat > note.md <<\'EOF\'\nscripts/install-commit.sh\nEOF'
  "ls # scripts/sign-install.sh"
)
for c in $mentions; do
  [[ -z $(notice $c) ]] || { print -r -- "after-install: spoke on a command that only mentions an install: $c"; fail=1 }
  print -r -- "$owner"$'\n'"$(used $c)"$'\n'"$toolres" > $t/tr.jsonl
  (( n += 1 ))
  payload "scripts/sign-install.sh" "$sid-m$n" $t/tr.jsonl | hooks/one-install-per-batch.py 2>/dev/null
  [[ $? -eq 0 ]] || { print -r -- "install: counted a mention as an install: $c"; fail=1 }
  print -r -- "$owner"$'\n'"$install"$'\n'"$toolres" > $t/tr.jsonl
  (( n += 1 ))
  payload $c "$sid-n$n" $t/tr.jsonl | hooks/one-install-per-batch.py 2>/dev/null
  [[ $? -eq 0 ]] || { print -r -- "install: stopped a command that only mentions an install: $c"; fail=1 }
done

runs=(
  "scripts/sign-install.sh"
  "cd $tmpdir/x && scripts/install-commit.sh abc123"
  "cd $tmpdir/x"$'\nscripts/install-commit.sh'
  "AMR_DD=$tmpdir/dd ./scripts/sign-install.sh 2>&1 | tail -20"
  'zsh "$clean/scripts/sign-install.sh"'
  "nohup scripts/install-commit.sh > log &"
  'bash -c "scripts/install-commit.sh"'
  "caffeinate -i scripts/install-commit.sh"
  "/usr/bin/lockf -k -t 60 $tmpdir/some.lockfile scripts/sign-install.sh"
  "for i in 1; do scripts/sign-install.sh; done"
  "AMR_DD=$tmpdir/dd "$'\\\n  scripts/sign-install.sh'
  "until scripts/sign-install.sh; do true; done"
  "while ! scripts/install-commit.sh; do true; done"
  "timeout 900 scripts/sign-install.sh"
  "zsh -lc 'scripts/install-commit.sh abc123'"
)
for c in $runs; do
  [[ $(notice $c) == *"is on your phone (latest change:"* ]] || { print -r -- "after-install: silent on a real install: $c"; fail=1 }
  print -r -- "$owner"$'\n'"$(used $c)"$'\n'"$toolres" > $t/tr.jsonl
  (( n += 1 ))
  payload "scripts/sign-install.sh" "$sid-r$n" $t/tr.jsonl | hooks/one-install-per-batch.py 2>/dev/null
  [[ $? -eq 2 ]] || { print -r -- "install: missed a real earlier install: $c"; fail=1 }
done

named=(${(f)"$(grep -lE 'sign-install|install-commit' hooks/*.py)"})
[[ "$named" == "hooks/workflow_transcript.py" ]] || { print -r -- "install scripts are recognised only in hooks/workflow_transcript.py, also found in: $named"; fail=1 }

rm -rf $t
exit $fail
