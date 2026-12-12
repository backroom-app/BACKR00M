#!/bin/sh
cd "${AMR_GATE_DIR:-$(dirname "$0")}" || exit 1
if [ -z "$AMR_GATE_COPY" ]; then
  AMR_GATE_COPY=$(mktemp) && cp gate.sh "$AMR_GATE_COPY" || exit 1
  AMR_GATE_DIR=$PWD AMR_GATE_COPY=$AMR_GATE_COPY exec /bin/sh "$AMR_GATE_COPY" "$@"
fi
copy=$AMR_GATE_COPY
unset AMR_GATE_COPY AMR_GATE_DIR
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work" "$copy"' EXIT
trap 'exit 130' INT
trap 'exit 143' TERM
portable=scripts/gate/portable.txt
mac=scripts/gate/mac.txt
rm -f .tdd/range
twice=$(cat "$portable" "$mac" | awk 'NF { print $NF }' | sort | uniq -d)
[ -z "$twice" ] || { echo "gate: steps listed more than once:"; echo "$twice"; exit 1; }
lists=$portable
[ "$(uname)" = Darwin ] && lists="$portable $mac"
explicit=$#
[ $# -eq 0 ] || lists=$*
cat $lists > "$work/steps" || exit 1
export AMR_GATE_LISTS="$lists"
export AMR_STEP_LIMIT="${AMR_STEP_SECONDS:-900}"
export AMR_STEP_RUNNER='my $limit = shift; my $pid = fork; defined $pid or exit 127;
if (!$pid) { setpgrp(0, 0); exec @ARGV or exit 127 }
$SIG{ALRM} = sub { kill "TERM", -$pid; select(undef, undef, undef, 0.5); kill "KILL", -$pid; waitpid($pid, 0); exit 142 };
alarm $limit; waitpid($pid, 0); my $s = $?; kill "KILL", -$pid;
exit($s & 127 ? 128 + ($s & 127) : $s >> 8)'
awk -v dir="$work" 'NF { n++; file = sprintf("%s/%04d.step", dir, n); print > file; close(file) }' "$work/steps"
set -- "$work"/*.step
[ -f "$1" ] || { echo "gate: no steps in $lists"; exit 1; }
ls "$work"/*.step | xargs -P "$(getconf _NPROCESSORS_ONLN)" -n 1 sh -c '
  start=$(date +%s)
  perl -e "$AMR_STEP_RUNNER" "$AMR_STEP_LIMIT" /bin/sh "$0" < /dev/null > "${0%.step}.log" 2>&1
  code=$?
  took=$(( $(date +%s) - start ))
  echo $code > "${0%.step}.code"
  echo $took > "${0%.step}.took"
  [ $code = 142 ] && echo "gate: stopped after $AMR_STEP_LIMIT s (AMR_STEP_SECONDS)" >> "${0%.step}.log"
  [ $code = 0 ] && exit 0
  { echo "FAILED (exit $code, ${took}s): $(cat "$0")"; cat "${0%.step}.log"; echo; } > "${0%.step}.out"
  cat "${0%.step}.out"
'
ran=0
failed=0
names=
for step in "$work"/*.step; do
  ran=$((ran + 1))
  code=$(cat "${step%.step}.code" 2>/dev/null)
  [ "$code" = 0 ] && continue
  failed=$((failed + 1))
  names="$names
  $(cat "$step") (exit ${code:-none})"
done
if [ -n "$AMR_GATE_LOGS" ]; then
  mkdir -p "$AMR_GATE_LOGS" || exit 1
  for step in "$work"/*.step; do
    { echo "step: $(cat "$step")"; echo "exit $(cat "${step%.step}.code" 2>/dev/null) after $(cat "${step%.step}.took" 2>/dev/null) s"; cat "${step%.step}.log" 2>/dev/null; } > "$AMR_GATE_LOGS/$(basename "${step%.step}").log"
  done
fi
skipped=0
for list in $portable $mac; do
  case " $lists " in *" $list "*) ;; *) skipped=$((skipped + $(grep -c . "$list"))) ;; esac
done
[ "$failed" = 0 ] || echo "gate: failed steps:$names"
[ "$skipped" = 0 ] || echo "gate: $skipped steps of the other step list were not run on this machine"
[ -f .tdd/range ] && echo "gate: the test-first check covered $(cat .tdd/range)"
echo "gate: $ran steps ran, $failed failed"
[ "$failed" = 0 ] || exit 1
[ "$explicit" = 0 ] && [ "$skipped" = 0 ] && touch .gate-passed
exit 0
