import Foundation
import Testing
@testable import BackroomCore

struct SessionPlaceStepsTests {
    let first = UUID()
    let second = UUID()
    let now = Date(timeIntervalSinceReferenceDate: 800_000_000)
    let window: TimeInterval = 5 * 60

    @Test func theSessionThatAsksKeepsItsStartPlace() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true) == [.ask], "the first session asks for location (owner, Dec 12)")
        #expect(steps.answered(.allowed, on: true, open: true) == [.locate], "after Allow, the session that asked gets its place")
        #expect(steps.located(at: now, on: true) == [SessionPlaceSteps.Wait(id: first, end: false)], "the start place goes to the session that asked")
    }

    @Test func oneAskForSessionsWaitingOnIt() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true) == [.ask])
        #expect(steps.find(end: true, for: first, at: now, access: .unknown, on: true, open: true).isEmpty, "the prompt is shown once")
        #expect(steps.answered(.allowed, on: true, open: true) == [.locate], "one fix for everything that waited")
        #expect(steps.located(at: now, on: true).count == 2, "start and end both get the place")
    }

    @Test func sayingNoToTheFirstSessionTurnsTheSwitchOffQuietly() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true)
        #expect(steps.answered(.refused, on: true, open: true) == [.turnOffQuietly], "no notice for the prompt the app raised itself")
        #expect(steps.located(at: now, on: true).isEmpty, "nothing waits after a no")
    }

    @Test func sayingNoAfterTurningTheSwitchOnSaysWhy() {
        var steps = SessionPlaceSteps()
        #expect(steps.switched(on: true, access: .unknown) == [.ask])
        #expect(steps.answered(.refused, on: true, open: true) == [.refuseLoudly])
        var refused = SessionPlaceSteps()
        #expect(refused.switched(on: true, access: .refused) == [.refuseLoudly], "switching on with location already refused says where to allow it")
        var allowed = SessionPlaceSteps()
        #expect(allowed.switched(on: true, access: .allowed).isEmpty)
    }

    @Test func allowedSessionsTakeOneFixEach() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true) == [.locate])
        #expect(steps.located(at: now, on: true) == [SessionPlaceSteps.Wait(id: first, end: false)])
        #expect(steps.find(end: false, for: first, at: now, access: .refused, on: true, open: true).isEmpty, "no fix without permission")
        #expect(steps.located(at: now, on: true).isEmpty)
    }

    @Test func anEndPlaceIsRefreshedAtMostEveryTwoMinutes() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: true, for: first, at: now, access: .allowed, on: true, open: true) == [.locate])
        #expect(steps.find(end: true, for: first, at: now.addingTimeInterval(60), access: .allowed, on: true, open: true).isEmpty)
        #expect(steps.find(end: true, for: second, at: now.addingTimeInterval(60), access: .allowed, on: true, open: true).isEmpty,
                "another session waits for the fix already asked for (review M12)")
        #expect(steps.waiting.map(\.id) == [first, second], "another session is not held back: the fix names both")
        var again = SessionPlaceSteps()
        _ = again.find(end: true, for: first, at: now, access: .allowed, on: true, open: true)
        _ = again.located(at: now, on: true)
        #expect(again.find(end: true, for: first, at: now.addingTimeInterval(SessionPlaceSteps.endRefresh - 1), access: .allowed, on: true, open: true).isEmpty)
        #expect(again.find(end: true, for: first, at: now.addingTimeInterval(SessionPlaceSteps.endRefresh), access: .allowed, on: true, open: true) == [.locate],
                "two minutes on, the end place is taken again")
    }

    @Test func aFindWhileLocatingAsksForNoSecondFix() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true) == [.locate])
        #expect(steps.find(end: true, for: second, at: now, access: .allowed, on: true, open: true).isEmpty,
                "one fix is asked for at a time; the second session waits for it (review M12)")
        #expect(steps.located(at: now, on: true).count == 2, "the one fix names both")
        #expect(steps.find(end: false, for: second, at: now, access: .allowed, on: true, open: true) == [.locate], "a fix ends the locate, so the next session asks again")
    }

    @Test func aFailureOrTheSwitchEndsTheLocate() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate], "a passing failure asks again")
        #expect(steps.find(end: true, for: second, at: now, access: .allowed, on: true, open: true).isEmpty, "while that second try runs, nothing more is asked for")
        #expect(steps.failed(domain: "kCLErrorDomain", code: 1, on: true, open: true).isEmpty, "a lasting failure gives up")
        #expect(steps.find(end: false, for: second, at: now, access: .allowed, on: true, open: true) == [.locate], "after it gave up, the next session asks again")
        _ = steps.switched(on: false, access: .allowed)
        _ = steps.switched(on: true, access: .allowed)
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true) == [.locate], "turning the switch off ends the locate")
    }

    @Test func anAnswerWhileLocatingAsksForNoSecondFix() {
        var steps = SessionPlaceSteps()
        #expect(steps.switched(on: true, access: .unknown) == [.ask])
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true) == [.locate], "allowed in iOS Settings while the prompt was open")
        #expect(steps.answered(.allowed, on: true, open: true).isEmpty, "the locate already asked for serves the session")
        #expect(steps.located(at: now, on: true).count == 1)
    }

    @Test func answersNobodyAskedForChangeNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.answered(.refused, on: true, open: true).isEmpty, "a change made in the Settings app is not a no to our prompt")
        #expect(steps.answered(.allowed, on: true, open: true).isEmpty)
    }

    @Test func aFailedFixForgetsTheWaitingSessions() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 1, on: true, open: true).isEmpty)
        #expect(steps.located(at: now, on: true).isEmpty)
    }

    @Test func switchingOnWhileRefusedForgetsTheWaitingSessions() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true)
        #expect(steps.switched(on: true, access: .refused) == [.refuseLoudly])
        #expect(steps.located(at: now, on: true).isEmpty, "a session that waited before location was refused never takes a later fix (recheck-9)")
    }

    @Test func aPassingFailureTriesAgainAndKeepsTheSessions() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate], "Core Location's location unknown passes: ask for a fix again (recheck-7)")
        #expect(steps.located(at: now, on: true) == [SessionPlaceSteps.Wait(id: first, end: false)], "the session still takes the next fix")
    }

    @Test func passingFailuresGiveUpAfterTwoTries() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate])
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate])
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true).isEmpty, "no endless asking when the phone cannot find itself")
        #expect(steps.located(at: now, on: true).isEmpty)
    }

    @Test func aFixTriesAgainFromTheStart() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        _ = steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true)
        _ = steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true)
        _ = steps.located(at: now, on: true)
        _ = steps.find(end: false, for: second, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate], "a good fix resets the tries")
    }

    @Test func aPassingFailureWithNothingWaitingAsksNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true).isEmpty)
    }

    @Test func aLateFixSkipsSessionsThatWaitedTooLong() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true)
        _ = steps.find(end: false, for: second, at: now.addingTimeInterval(window), access: .unknown, on: true, open: true)
        #expect(steps.answered(.allowed, on: true, open: true) == [.locate])
        let fix = now.addingTimeInterval(window + 1)
        #expect(steps.located(at: fix, on: true) == [SessionPlaceSteps.Wait(id: second, end: false)],
                "a session that started minutes before Allow gets no place rather than where the phone is now (recheck-7)")
        #expect(steps.located(at: fix, on: true).isEmpty, "the too-old wait is dropped, not kept for later")
    }

    @Test func aFixAFewMinutesOldStillCounts() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: true, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.located(at: now.addingTimeInterval(-window), on: true) == [SessionPlaceSteps.Wait(id: first, end: true)],
                "a fix Core Location kept from just before still names the place")
    }

    @Test func aFixFromAnHourBeforeTheSessionNamesNothing() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.located(at: now.addingTimeInterval(-60 * 60), on: true).isEmpty,
                "a fix Core Location kept from an hour before is not where the session started (review c, tests-5)")
    }

    @Test func turningTheSwitchOffStopsTheRetries() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        _ = steps.switched(on: false, access: .allowed)
        #expect(steps.waiting.isEmpty, "turning Name Sessions by Place off forgets the sessions waiting for a place (review B3)")
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true).isEmpty, "no location ask after the switch went off")
    }

    @Test func aPassingFailureWithTheSwitchOffAsksNothing() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: false, open: true).isEmpty, "the switch is off: no second location ask (review B3)")
        #expect(steps.waiting.isEmpty)
    }

    @Test func aPassingFailureAfterLeavingTheAppAsksNothing() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: false).isEmpty, "location is asked for only while the app is open (review B3)")
        #expect(steps.waiting.isEmpty)
    }

    @Test func onlyLocationUnknownFromCoreLocationPasses() {
        #expect(SessionPlaceSteps.Failure.of(domain: "kCLErrorDomain", code: 0) == .passing, "Core Location's location unknown (kCLErrorDomain 0) passes")
        #expect(SessionPlaceSteps.Failure.of(domain: "kCLErrorDomain", code: 1) == .lasting, "Core Location's denied lasts")
        #expect(SessionPlaceSteps.Failure.of(domain: "NSCocoaErrorDomain", code: 0) == .lasting, "another domain's code 0 is not location unknown")
    }

    @Test func aRawLocationUnknownTriesAgain() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate], "the raw error is read by the steps (review c, guards-6)")
        #expect(steps.failed(domain: "kCLErrorDomain", code: 1, on: true, open: true).isEmpty)
    }

    @Test func aPromptAnsweredAfterTheSwitchWentOffChangesNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true) == [.ask])
        _ = steps.switched(on: false, access: .allowed)
        #expect(steps == SessionPlaceSteps(), "turning the switch off closes the prompt it raised (review c, L5)")
        #expect(steps.answered(.refused, on: false, open: true).isEmpty, "the switch is already off: a no to the prompt it raised changes nothing (review c, L5)")
        #expect(steps.answered(.allowed, on: false, open: true).isEmpty, "the switch is off: a yes asks no location (review c, L5)")
    }

    @Test func turningTheSwitchOffStopsTheLocationAsk() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true) == [.locate])
        #expect(steps.switched(on: false, access: .allowed) == [.stop], "the fix already asked for is cancelled when the switch goes off (review c, L5)")
    }

    @Test func turningTheSwitchOffAndOnStartsTheTriesAgain() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate])
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate])
        _ = steps.switched(on: false, access: .allowed)
        #expect(steps.switched(on: true, access: .allowed).isEmpty)
        #expect(steps.find(end: false, for: second, at: now, access: .allowed, on: true, open: true) == [.locate])
        #expect(steps.failed(domain: "kCLErrorDomain", code: 0, on: true, open: true) == [.locate], "off and on again gives the next session its own two tries (review c, L4)")
    }

    @Test func theSwitchOnAsksAndOffStops() {
        var steps = SessionPlaceSteps()
        #expect(steps.switched(on: true, access: .unknown) == [.ask], "turning the switch on asks for location while using the app")
        _ = steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true)
        #expect(steps.switched(on: false, access: .allowed) == [.stop], "turning it off stops the location ask (review c, L5)")
        #expect(steps.waiting.isEmpty)
    }

    @Test func withTheSwitchOffASessionAsksNothingAndWaitsForNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown, on: false, open: true).isEmpty,
                "with Name Sessions by Place off, no location prompt is shown (review M4)")
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: false, open: true).isEmpty,
                "with the switch off, no location fix is asked for (review M4)")
        #expect(steps.waiting.isEmpty, "a session started with the switch off waits for no place")
        #expect(steps == SessionPlaceSteps(), "before any answer, the switch off left no prompt flag set (review N6)")
        #expect(steps.answered(.allowed, on: false, open: true).isEmpty, "no prompt is open, so an answer asks for nothing")
        #expect(steps == SessionPlaceSteps(), "with the switch off a session leaves no prompt, wait or fix half open (review N6)")
    }

    @Test func withTheAppOffScreenASessionAsksNothingAndWaitsForNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: true, for: first, at: now, access: .unknown, on: true, open: false).isEmpty,
                "location is asked for only while the app is open (review M4)")
        #expect(steps.find(end: true, for: second, at: now, access: .allowed, on: true, open: false).isEmpty)
        #expect(steps.waiting.isEmpty, "a session that ended off screen waits for no place")
        #expect(steps == SessionPlaceSteps(), "off screen a session leaves no prompt, wait or fix half open (review N6)")
        #expect(steps.find(end: true, for: second, at: now, access: .allowed, on: true, open: true) == [.locate],
                "the end place is not held back by a request the steps refused off screen")
    }

    @Test func anAnswerWithTheSwitchOffForgetsAndAsksNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true) == [.ask])
        #expect(steps.answered(.allowed, on: false, open: true).isEmpty, "a yes that comes after the switch went off asks no location (review N8)")
        #expect(steps.waiting.isEmpty, "and the session waiting for it is forgotten")
        #expect(steps.find(end: false, for: second, at: now, access: .unknown, on: true, open: true) == [.ask])
        #expect(steps.answered(.refused, on: false, open: true).isEmpty, "a no with the switch already off turns nothing off and says nothing (review N8)")
        #expect(steps.waiting.isEmpty)
    }

    @Test func anAllowOffScreenWaitsForTheNextFindWhileOpen() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown, on: true, open: true) == [.ask])
        #expect(steps.answered(.allowed, on: true, open: false).isEmpty, "a yes that lands off screen asks no location yet (review N8)")
        #expect(steps.waiting == [SessionPlaceSteps.Wait(id: first, end: false)], "the session keeps waiting")
        #expect(steps.find(end: true, for: first, at: now, access: .allowed, on: true, open: true) == [.locate],
                "the next find while open asks for the fix")
        #expect(steps.located(at: now, on: true).count == 2, "and the fix names the start that waited and the end")
    }

    @Test func aFixWithTheSwitchOffNamesNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .allowed, on: true, open: true) == [.locate])
        #expect(steps.located(at: now, on: false).isEmpty, "a fix that lands after the switch went off names no session (review N8)")
        #expect(steps == SessionPlaceSteps(), "and leaves nothing waiting or locating")
    }
}
