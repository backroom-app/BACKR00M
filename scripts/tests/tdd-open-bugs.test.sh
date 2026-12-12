#!/bin/zsh
here=${0:A:h}/..
tmpdir=$(mktemp -d); trap 'rm -rf "$tmpdir"' EXIT
t=$(mktemp -d)
sid=tdd$$$RANDOM
trap 'rm -rf $t "$tmpdir"' EXIT
fail=0
day=1767225600
g() { GIT_AUTHOR_DATE="@$2 +0000" GIT_COMMITTER_DATE="@$2 +0000" git -C $t -c user.name=t -c user.email=t@t -c commit.gpgsign=false ${@:3} >/dev/null 2>&1 }
commit() { g x $1 add -A; g x $1 commit -q --allow-empty -m "$2" ${3:+-m} ${3:+"$3"} }
owner() { print -r -- "{\"type\":\"user\",\"timestamp\":\"$1\",\"message\":{\"content\":\"$2\"}}" }
hook() {
  print -r -- "{\"session_id\":\"$sid\",\"transcript_path\":\"$t/tr.jsonl\"}" | CLAUDE_PROJECT_DIR=$t python3 $here/hooks/tdd-open-bugs.py 2>/dev/null
}
bugs() { python3 -c 'import json,sys; d=json.load(open(sys.argv[1])); print(sum(1 for b in d if not b.get("closed")))' $t/.tdd/open-bugs.json 2>/dev/null }

g x $day init -q
commit $day start
owner 2026-01-01T00:01:00Z "the play button doesn't work on the album page" > $t/tr.jsonl
owner 2026-01-01T00:02:00Z "looks good, next" >> $t/tr.jsonl
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: expected 1 open bug, got '$(bugs)'"; fail=1 }
grep -q "play button doesn't work" $t/.tdd/open-bugs.json 2>/dev/null || { print "FAIL: bug text not saved"; fail=1 }
grep -q "looks good" $t/.tdd/open-bugs.json 2>/dev/null && { print "FAIL: praise saved as a bug"; fail=1 }
[[ -z $out ]] || { print -r -- "FAIL: reminded before any app fix landed: $out"; fail=1 }

mkdir -p $t/Backroom/Views/MCUI
print a > $t/Backroom/Views/MCUI/Port.swift
commit $((day+200)) "port change"
out=$(hook)
[[ -z $out ]] || { print -r -- "FAIL: reminded for an Apple port commit: $out"; fail=1 }

print a > $t/Backroom/Views/Album.swift
commit $((day+300)) "play button fix"
out=$(hook)
[[ $out == *"play button"* ]] || { print -r -- "FAIL: no reminder after an app fix without a red test: '$out'"; fail=1 }
out=$(hook)
[[ -z $out ]] || { print -r -- "FAIL: same reminder shown twice: $out"; fail=1 }
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: rerun changed open bugs to '$(bugs)'"; fail=1 }
print c > $t/Backroom/Views/Other.swift
commit $((day+350)) "another chat's app change"
out=$(hook)
[[ -z $out ]] || { print -r -- "FAIL: same bugs reminded again after another app commit: $out"; fail=1 }

mkdir -p $t/scripts/tests $t/.tdd/red
print -r -- 'exit 0' > $t/scripts/tests/play.test.sh
h=$(shasum -a 256 < $t/scripts/tests/play.test.sh | cut -d' ' -f1)
print proof > $t/.tdd/red/$h.txt
commit $((day+400)) "Album play test" "Closes-bug: play button doesn't work"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: red-proved test quoting the bug did not close it ('$(bugs)' open)"; fail=1 }

owner 2026-01-01T00:10:00Z "the lyrics are still too small" >> $t/tr.jsonl
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: new bug not added or old bug reopened ('$(bugs)' open)"; fail=1 }
print b > $t/Backroom/Views/Lyrics.swift
commit $((day+700)) "Bigger lyrics" "No-test: lyrics are still too small is a look"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: No-test trailer did not close the bug"; fail=1 }
[[ -z $out ]] || { print -r -- "FAIL: reminded after the bug was closed: $out"; fail=1 }

owner 2026-01-01T00:12:00Z "the queue order is wrong after a skip" >> $t/tr.jsonl
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: queue bug not added ('$(bugs)' open)"; fail=1 }
mkdir -p $t/Backroom/Core $t/Tests/BackroomCoreTests
print e > $t/Backroom/Core/Queue.swift
print -r -- 'struct QueueTests {}' > $t/Tests/BackroomCoreTests/QueueTests.swift
h=$(shasum -a 256 < $t/Tests/BackroomCoreTests/QueueTests.swift | cut -d' ' -f1)
print proof > $t/.tdd/red/$h.txt
commit $((day+800)) "Queue order test" "Closes-bug: queue order is wrong after a skip"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: a red-proved Core test quoting the bug did not close it ('$(bugs)' open)"; fail=1 }

owner 2026-01-01T00:14:00Z "I will come back in a month and tell you how many times I said we fixed this, I can't think up on the fly" >> $t/tr.jsonl
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: the owner's measure was not logged as a report ('$(bugs)' open)"; fail=1 }
commit $((day+850)) "Hand-off draft: tell you how many times I said" "Not-a-bug: unrelated words only"
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: a report quoted only outside the trailer line was closed ('$(bugs)' open)"; fail=1 }
commit $((day+900)) "Hand-off" "Not-a-bug: tell you how many times I said, the owner's measure for the work"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: Not-a-bug did not close the report ('$(bugs)' open)"; fail=1 }
grep -q '"not a bug"' $t/.tdd/open-bugs.json || { print "FAIL: the report is not marked as not a bug"; fail=1 }

speed=("opening the album page is laggy" "scrolling the Library list stutters" "the app froze opening the Stats page" "the queue opens very slowly now" "the album swipe hitches a lot" "even on low power mode app should be smooth")
for s in $speed; do owner 2026-01-01T00:15:30Z "$s" >> $t/tr.jsonl; done
out=$(hook)
[[ $(bugs) == 6 ]] || { print -r -- "FAIL: lag, stutter, freeze, slow, hitch and smooth reports are not logged ('$(bugs)' of 6 open)"; fail=1 }
notes=(); for s in $speed; do notes+=("Not-a-bug: $s, a test message"); done
commit $((day+950)) "Speed notes" "${(F)notes}"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: the speed reports did not close ('$(bugs)' open)"; fail=1 }

calm=("make the title slide in smooth like Apple Music" "slow the spring down a little when the sheet opens" "add a freeze frame button to the video" "looks great, so smooth" "it went without a hitch")
for s in $calm; do owner 2026-01-01T00:15:51Z "$s" >> $t/tr.jsonl; done
out=$(hook)
[[ $(bugs) == 5 ]] || { print -r -- "FAIL: requests and praise that use speed words are not logged; when unsure the hook counts (review c, L1) ('$(bugs)' of 5 open)"; fail=1 }
notes=(); for s in $calm; do notes+=("Not-a-bug: $s, a request or praise"); done
commit $((day+975)) "Calm notes" "${(F)notes}"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: Not-a-bug did not close the requests and praise ('$(bugs)' open)"; fail=1 }

owner 2026-01-01T00:16:00Z "Swiping between inbox social lags" >> $t/tr.jsonl
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: the inbox lag report was not logged ('$(bugs)' open)"; fail=1 }
print f > $t/Backroom/Views/Inbox.swift
commit $((day+1000)) "Inbox speed" "No-test: Swiping between inbox social lags, speed on the phone"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: No-test did not close the inbox lag report ('$(bugs)' open)"; fail=1 }
commit $((day+1050)) "Reopen the lag report" "Reopens-bug: Swiping between inbox social lags, no numbers from the phone yet"
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: Reopens-bug did not outrank the earlier No-test ('$(bugs)' open)"; fail=1 }
[[ $out == *"inbox social lags"* ]] || { print -r -- "FAIL: a reopened report after an app change gives no reminder: '$out'"; fail=1 }
out=$(hook)
[[ $(bugs) == 1 ]] || { print -r -- "FAIL: a rerun closed the reopened report again ('$(bugs)' open)"; fail=1 }
print -r -- 'struct InboxSwipeTests {}' > $t/Tests/BackroomCoreTests/InboxSwipeTests.swift
h=$(shasum -a 256 < $t/Tests/BackroomCoreTests/InboxSwipeTests.swift | cut -d' ' -f1)
print proof > $t/.tdd/red/$h.txt
commit $((day+1100)) "Inbox swipe test" "Closes-bug: Swiping between inbox social lags"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: a red-proved test did not close the reopened report ('$(bugs)' open)"; fail=1 }
grep -q '"red test"' $t/.tdd/open-bugs.json || { print "FAIL: the reopened report is not closed by its red test"; fail=1 }

reopened=("even on low power mode app should be smooth" "Swiping between inbox social lags" "When in a album from a artist page from search results is laggy" "Swiping to close search is laggy" "some of the text, like the name and how many times they played, is pixelated in that view too")
for s in $reopened; do owner 2026-01-01T00:18:40Z "$s" >> $t/tr.jsonl; done
out=$(hook)
[[ $(bugs) == 5 ]] || { print -r -- "FAIL: the owner's five reopened reports (Dec 12) are not all logged ('$(bugs)' of 5 open)"; fail=1 }
notes=(); for s in $reopened; do notes+=("Not-a-bug: $s, a test message"); done
commit $((day+1130)) "Reopened notes" "${(F)notes}"
out=$(hook)
[[ $(bugs) == 0 ]] || { print -r -- "FAIL: the five reports did not close ('$(bugs)' open)"; fail=1 }

other=tdo$$$RANDOM
trap 'rm -rf $t "$tmpdir"' EXIT
owner 2026-01-01T00:20:00Z "the ladder doesn't look real" > $t/other.jsonl
print -r -- "{\"session_id\":\"$other\",\"transcript_path\":\"$t/other.jsonl\"}" | CLAUDE_PROJECT_DIR=$t python3 $here/hooks/tdd-open-bugs.py >/dev/null 2>&1
print d > $t/Backroom/Views/Stats.swift
commit $((day+1500)) "Stats swipe"
out=$(hook)
[[ -z $out ]] || { print -r -- "FAIL: reminded about another chat's report: $out"; fail=1 }

[[ $fail -eq 0 ]] && echo "tdd-open-bugs: ok"
exit $fail
