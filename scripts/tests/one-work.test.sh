#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
for snippet in 'func probe() { Task.detached(priority: .utility) { } }' \
  'let probeQueue = DispatchQueue(label: "probe")' \
  'func probe() { DispatchQueue.global(qos: .utility).async { } }' \
  'let probeOps = OperationQueue()' \
  'func probe() { Thread.detachNewThread { } }' \
  'let probeLock = NSLock()' \
  'var probeLock = os_unfair_lock()' \
  'let probeLock = OSAllocatedUnfairLock()' \
  'let probeLock = NSRecursiveLock()' \
  'let probeLock = NSCondition()' \
  'var probeLock = pthread_mutex_t()' \
  'let probeLock = Mutex(0)'; do
  probe_run scripts/one-work.sh ZZWorkProbe.swift "$snippet"
  [[ $code -ne 0 ]] || { print -r -- "one-work guard missed: $snippet"; exit 1 }
done
probe_run scripts/one-work.sh ZZWorkFine.swift 'func probe() async -> Int { await Work.background(.utility) { 1 } }'
[[ $code -eq 0 ]] || { print "one-work guard flagged Work.background"; exit 1 }
scripts/one-work.sh || exit 1
