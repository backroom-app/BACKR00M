import Foundation

enum PlaybackCoordinator { enum RepeatMode: Equatable { case off, all, one } }

var failed = false
@MainActor func check(_ ok: Bool, _ message: String) {
    if !ok { print("FAIL \(message)"); failed = true }
}

let tapped = LoadingSong(id: "catalog:42", key: "blinding lights|the weeknd")
check(tapped.shows(rowID: "catalog:42", rowKey: nil), "the tapped song's row shows no loading ring while it loads")
check(!tapped.shows(rowID: "catalog:43", rowKey: nil), "another song's row shows the loading ring")
check(!tapped.shows(rowID: nil, rowKey: nil), "a row with no song shows the loading ring")
check(tapped.shows(rowID: nil, rowKey: "blinding lights|the weeknd"), "a Social card of the loading song shows no ring while its stream loads")
check(!tapped.shows(rowID: nil, rowKey: "save your tears|the weeknd"), "a Social card of another song shows the ring")

let lookingUp = LoadingSong(id: nil, key: "blinding lights|the weeknd")
check(lookingUp.shows(rowID: nil, rowKey: "blinding lights|the weeknd"), "a tapped Social card shows no ring while the song is looked up")
check(!lookingUp.shows(rowID: "catalog:42", rowKey: nil), "a row with an id shows the ring for a song that is only being looked up")

check(LoadingSong.barShows(tapped, rowsShowing: 0), "the music bar shows no loading ring when no row or card on screen draws one")
check(!LoadingSong.barShows(tapped, rowsShowing: 1), "two loading rings show for one song: the tapped row's and the music bar's")
check(!LoadingSong.barShows(tapped, rowsShowing: 2), "the music bar draws a second ring while rows show the loading song")
check(!LoadingSong.barShows(nil, rowsShowing: 0), "the music bar shows a loading ring with nothing loading")
check(!LoadingSong.barShows(lookingUp, rowsShowing: 0), "the music bar shows a loading ring for a song that is only being looked up")

if failed { exit(1) }
print("song loading: ok")
