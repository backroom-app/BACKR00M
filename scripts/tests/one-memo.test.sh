#!/bin/zsh
cd "${0:A:h}/../.."
source scripts/tests/lib/probe-tree.sh
probe_run scripts/one-memo.sh ZZMemoProbe.swift 'func probe() { let stamp = Stamp(count: source.count, first: source.first?.id, last: source.last?.id) }'
[[ $code -ne 0 ]] || { print "one-memo guard missed a count/first/last key"; exit 1 }
probe_run scripts/one-memo.sh ZZMemoStructProbe.swift 'struct ListStamp: Equatable { let count: Int }'
[[ $code -ne 0 ]] || { print "one-memo guard missed a Stamp struct"; exit 1 }
scripts/one-memo.sh || exit 1
