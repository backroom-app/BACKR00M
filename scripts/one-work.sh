#!/bin/zsh
here=${0:A:h}
mode=check
if [[ "$1" == "--write-baseline" ]]; then mode=write; shift; fi
baseline=${ONE_WORK_BASELINE:-$here/one-work.baseline}
[[ "$baseline" == /* ]] || baseline=$PWD/$baseline
cd "${AMR_GUARD_ROOT:-$here/..}"
root=${1:-Backroom}
current=$(find "$root" -name '*.swift' ! -path '*/Backend/Store/*' ! -path '*/Views/MCUI/*' ! -path '*/Backend/Work/*' ! -path '*/Backend/Artwork/ImageStore.swift' -exec grep -HE 'Task\.detached|DispatchQueue\(label|DispatchQueue\.global|Thread\.detachNewThread|os_unfair_lock|OSAllocatedUnfairLock|pthread_mutex|(^|[^A-Za-z0-9_])Mutex[<(]' {} + \
  | awk '{ i = index($0, ":"); f = substr($0, 1, i - 1); s = substr($0, i + 1); gsub(/^[ \t]+|[ \t]+$/, "", s); print f "\t" s }' | sort -u)
if [[ "$mode" == write ]]; then
  print -r -- "$current" > "$baseline"; exit 0
fi
new=$(comm -13 <(sort -u "$baseline") <(print -r -- "$current") | grep -v '^$')
if [[ -n "$new" ]]; then
  print -r -- "Background work goes through Work.background / Work.later (Backend/Work/Work.swift): no new Task.detached, DispatchQueue, threads or locks outside Backend/Store/ (use Locked; NSLock, NSRecursiveLock, NSCondition and OperationQueue are stopped by the compiler)."
  print -r -- "$new"; exit 1
fi
