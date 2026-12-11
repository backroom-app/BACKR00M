#!/bin/sh
cd "${AMR_GATE_DIR:-$(dirname "$0")}" || exit 1
if [ -z "$AMR_GATE_COPY" ]; then
  AMR_GATE_COPY=$(mktemp) && cp gate.sh "$AMR_GATE_COPY" || exit 1
  AMR_GATE_DIR=$PWD AMR_GATE_COPY=$AMR_GATE_COPY exec /bin/sh "$AMR_GATE_COPY" "$@"
fi
work=$(mktemp -d) || exit 1
trap 'rm -rf "$work" "$AMR_GATE_COPY"' EXIT
portable=scripts/gate/portable.txt
mac=scripts/gate/mac.txt
twice=$(cat "$portable" "$mac" | sort | uniq -d)
[ -z "$twice" ] || { echo "gate: steps listed more than once:"; echo "$twice"; exit 1; }
lists=$portable
[ "$(uname)" = Darwin ] && lists="$portable $mac"
[ $# -eq 0 ] || lists=$*
cat $lists > "$work/steps" || exit 1
export AMR_GATE_LISTS="$lists"
awk -v dir="$work" 'NF { n++; file = sprintf("%s/%04d.step", dir, n); print > file; close(file) }' "$work/steps"
ls "$work"/*.step | xargs -P "$(getconf _NPROCESSORS_ONLN)" -n 1 \
  sh -c '/bin/sh "$0" < /dev/null > "${0%.step}.log" 2>&1; echo $? > "${0%.step}.code"'
ran=0
failed=0
for step in "$work"/*.step; do
  ran=$((ran + 1))
  code=$(cat "${step%.step}.code" 2>/dev/null)
  [ "$code" = 0 ] && continue
  failed=$((failed + 1))
  echo "FAILED (exit ${code:-none}): $(cat "$step")"
  cat "${step%.step}.log"
  echo
done
echo "gate: $ran steps ran, $failed failed"
[ "$failed" = 0 ] || exit 1
[ $# -gt 0 ] || touch .gate-passed
