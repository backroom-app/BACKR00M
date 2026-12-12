import Foundation
import Testing
@testable import BackroomCore

struct SessionPlaceStepsTests {
    let first = UUID()
    let second = UUID()
    let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    @Test func theSessionThatAsksKeepsItsStartPlace() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown) == [.ask], "the first session asks for location (owner, Dec 12)")
        #expect(steps.answered(.allowed) == [.locate], "after Allow, the session that asked gets its place")
        #expect(steps.located(at: now) == [SessionPlaceSteps.Wait(id: first, end: false)], "the start place goes to the session that asked")
    }

    @Test func oneAskForSessionsWaitingOnIt() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .unknown) == [.ask])
        #expect(steps.find(end: true, for: first, at: now, access: .unknown).isEmpty, "the prompt is shown once")
        #expect(steps.answered(.allowed) == [.locate], "one fix for everything that waited")
        #expect(steps.located(at: now).count == 2, "start and end both get the place")
    }

    @Test func sayingNoToTheFirstSessionTurnsTheSwitchOffQuietly() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .unknown)
        #expect(steps.answered(.refused) == [.turnOffQuietly], "no notice for the prompt the app raised itself")
        #expect(steps.located(at: now).isEmpty, "nothing waits after a no")
    }

    @Test func sayingNoAfterTurningTheSwitchOnSaysWhy() {
        var steps = SessionPlaceSteps()
        #expect(steps.turnedOn(.unknown) == [.ask])
        #expect(steps.answered(.refused) == [.refuseLoudly])
        var refused = SessionPlaceSteps()
        #expect(refused.turnedOn(.refused) == [.refuseLoudly], "switching on with location already refused says where to allow it")
        var allowed = SessionPlaceSteps()
        #expect(allowed.turnedOn(.allowed).isEmpty)
    }

    @Test func allowedSessionsTakeOneFixEach() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: false, for: first, at: now, access: .allowed) == [.locate])
        #expect(steps.located(at: now) == [SessionPlaceSteps.Wait(id: first, end: false)])
        #expect(steps.find(end: false, for: first, at: now, access: .refused).isEmpty, "no fix without permission")
        #expect(steps.located(at: now).isEmpty)
    }

    @Test func anEndPlaceIsRefreshedAtMostEveryTwoMinutes() {
        var steps = SessionPlaceSteps()
        #expect(steps.find(end: true, for: first, at: now, access: .allowed) == [.locate])
        #expect(steps.find(end: true, for: first, at: now.addingTimeInterval(60), access: .allowed).isEmpty)
        #expect(steps.find(end: true, for: second, at: now.addingTimeInterval(60), access: .allowed) == [.locate], "another session is not held back")
        var again = SessionPlaceSteps()
        _ = again.find(end: true, for: first, at: now, access: .allowed)
        #expect(again.find(end: true, for: first, at: now.addingTimeInterval(SessionPlaceSteps.endRefresh - 1), access: .allowed).isEmpty)
        #expect(again.find(end: true, for: first, at: now.addingTimeInterval(SessionPlaceSteps.endRefresh), access: .allowed) == [.locate],
                "two minutes on, the end place is taken again")
    }

    @Test func answersNobodyAskedForChangeNothing() {
        var steps = SessionPlaceSteps()
        #expect(steps.answered(.refused).isEmpty, "a change made in the Settings app is not a no to our prompt")
        #expect(steps.answered(.allowed).isEmpty)
    }

    @Test func aFailedFixForgetsTheWaitingSessions() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .allowed)
        #expect(steps.failed(.lasting).isEmpty)
        #expect(steps.located(at: now).isEmpty)
    }

    @Test func switchingOnWhileRefusedForgetsTheWaitingSessions() {
        var steps = SessionPlaceSteps()
        _ = steps.find(end: false, for: first, at: now, access: .unknown)
        #expect(steps.turnedOn(.refused) == [.refuseLoudly])
        #expect(steps.located(at: now).isEmpty, "a session that waited before location was refused never takes a later fix (recheck-9)")
    }
}
