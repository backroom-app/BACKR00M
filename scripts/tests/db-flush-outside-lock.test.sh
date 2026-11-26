#!/bin/zsh
here=${0:A:h}/..
t=$(mktemp -d); trap 'rm -rf $t' EXIT
mkdir -p $t/App
cat > $t/App/Good.swift <<'SWIFT'
static func commit() {
    dbWriteLock.withLock { _ in
        persist(entries: fresh)
    }
    Work.io.flushBlocking()
}
SWIFT
AMR_GUARD_ROOT=$t zsh $here/db-flush-outside-lock.sh App >/dev/null || { echo "FAIL: flush after the lock was flagged"; exit 1; }
cat > $t/App/Bad.swift <<'SWIFT'
static func commit() {
    dbWriteLock.withLock { _ in
        if changed {
            persist(entries: fresh)
        }
        Work.io.flushBlocking()
    }
}
SWIFT
AMR_GUARD_ROOT=$t zsh $here/db-flush-outside-lock.sh App >/dev/null && { echo "FAIL: flush inside the lock not caught"; exit 1; }
zsh $here/db-flush-outside-lock.sh || { echo "FAIL: the app waits for the disk lane while holding the database lock"; exit 1; }
echo "db-flush-outside-lock: ok"
