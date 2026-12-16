import Foundation
import Testing
@testable import BackroomCore

struct DownloadHandoffTests {
    @Test func aBatchYouStartedKeepsGoingAfterYouLeaveTheApp() {
        #expect(DownloadHandoff.keep(songs: 12, userStarted: true) == .continuedTask, "an album you started stops seconds after Backroom leaves the screen")
        #expect(DownloadHandoff.keep(songs: 200, userStarted: true) == .continuedTask, "a 200-song import stops seconds after Backroom leaves the screen")
        #expect(DownloadHandoff.keep(songs: 1, userStarted: true) == .backgroundTime, "one song asks the system for a long task with its own progress card")
        #expect(DownloadHandoff.keep(songs: 30, userStarted: false) == .backgroundTime, "a download the app started by itself puts a progress card on the screen")
    }

    @Test func theSystemCardSaysWhatIsDownloadingAndHowFar() {
        #expect(DownloadHandoff.title(label: "Blonde") == "Downloading Blonde", "the system card does not say what is downloading")
        #expect(DownloadHandoff.subtitle(done: 3, of: 12) == "3 of 12", "the system card does not say how many songs are done")
        #expect(DownloadHandoff.subtitle(done: 12, of: 12) == "12 of 12", "the system card does not count the last song")
    }

    @Test func everyRunAsksUnderOnePermittedName() {
        let one = DownloadHandoff.identifier(bundle: "backroom.backroom.backroom", run: UUID())
        let two = DownloadHandoff.identifier(bundle: "backroom.backroom.backroom", run: UUID())
        #expect(one.hasPrefix("backroom.backroom.backroom.downloads."), "a run's task name is not under the name Info.plist permits (<bundle>.downloads.*)")
        #expect(one != two, "two runs share a task name, and the second registration stops the app")
    }
}
