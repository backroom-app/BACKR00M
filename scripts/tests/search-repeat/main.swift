import Foundation
var failures = 0
func check(_ ok: Bool, _ name: String) {
    if !ok { print("FAIL \(name)"); failures += 1 }
}

var r = SearchRepeat()
check(r.begin("drake"), "a first search runs")
r.finish("drake", answered: true)
check(!r.begin("drake"), "reopening Search on a finished search keeps its results instead of searching again")
check(r.begin("drak"), "a different query searches")
check(r.begin("drake"), "coming back to a query after another one started searches again")
r.finish("drake", answered: true)
check(r.begin(""), "clearing the field runs")
check(r.begin("drake"), "after clearing, the same query searches again")
var unfinished = SearchRepeat()
check(unfinished.begin("drake"), "a search runs")
check(unfinished.begin("drake"), "a search that never finished runs again on reopen")
var offline = SearchRepeat()
check(offline.begin("drake"), "a search runs offline")
offline.finish("drake", answered: false)
check(offline.begin("drake"), "a search no source answered runs again on reopen or the Search key")
check(SearchRepeat.reuses(finished: true, age: 60), "a finished round is reused when the query comes back within minutes")
check(!SearchRepeat.reuses(finished: false, age: 1), "a round cut short (no albums yet, or padded from an older copy) is searched again")
check(!SearchRepeat.reuses(finished: true, age: SearchRepeat.reuseFor), "a finished round is searched again after five minutes")
check(SearchRepeat.reuseFor == 5 * 60, "finished rounds are reused for five minutes")
check(SearchRepeat.finished(complete: true, albums: true, spotifyWanted: false, spotifyAnswered: false),
      "a round where every source answered is finished when Spotify is off")
check(SearchRepeat.finished(complete: true, albums: true, spotifyWanted: true, spotifyAnswered: true),
      "a round with Spotify's order is finished when Spotify is on")
check(!SearchRepeat.finished(complete: true, albums: true, spotifyWanted: true, spotifyAnswered: false),
      "a round whose Spotify call failed is searched again, so a repeat can pick up Spotify's order")
check(!SearchRepeat.finished(complete: false, albums: true, spotifyWanted: false, spotifyAnswered: false),
      "a round a source did not answer is not finished")
check(!SearchRepeat.finished(complete: true, albums: false, spotifyWanted: false, spotifyAnswered: false),
      "a round without the album search is not finished")
if failures > 0 { exit(1) }
print("search-repeat ok")
