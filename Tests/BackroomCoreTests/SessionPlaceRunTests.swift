import Foundation
import Testing
@testable import BackroomCore

@MainActor
final class FakePlaceDevice: SessionPlaceDevice {
    enum Call: Equatable { case ask, fix, stop, off(notice: Bool) }

    var locationAccess: SessionPlaceSteps.Access
    var placesOn: Bool
    var open: Bool
    private(set) var calls: [Call] = []

    init(access: SessionPlaceSteps.Access = .allowed, on: Bool = true, open: Bool = true) {
        (locationAccess, placesOn, self.open) = (access, on, open)
    }

    func askAccess() { calls.append(.ask) }
    func requestFix() { calls.append(.fix) }
    func stopFixes() { calls.append(.stop) }
    func turnPlacesOff(notice: Bool) {
        placesOn = false
        calls.append(.off(notice: notice))
    }

    func clear() { calls = [] }
}

@MainActor
struct SessionPlaceRunTests {
    let id = UUID()
    let now = Date(timeIntervalSinceReferenceDate: 800_000_000)

    @Test func eachStepIsItsOwnLocationCall() {
        let cases: [(SessionPlaceSteps.Step, [FakePlaceDevice.Call])] = [
            (.ask, [.ask]), (.locate, [.fix]), (.stop, [.stop]),
            (.refuseLoudly, [.off(notice: true)]), (.turnOffQuietly, [.off(notice: false)]),
        ]
        for (step, calls) in cases {
            let device = FakePlaceDevice()
            SessionPlaceRun.perform([step], on: device)
            #expect(device.calls == calls, "\(step) makes its own Core Location call or switch change")
        }
    }

    @Test func aRefusalWithTheSwitchAlreadyOffSaysNothing() {
        let device = FakePlaceDevice(on: false)
        SessionPlaceRun.perform([.refuseLoudly], on: device)
        #expect(device.calls.isEmpty, "no notice when the switch went off on its own")
    }

    @Test func aSessionAsksOnlyWithTheSwitchOnAndTheAppOpen() {
        for (on, open) in [(false, true), (true, false)] {
            let device = FakePlaceDevice(on: on, open: open)
            SessionPlaceRun().find(end: false, for: id, at: now, device: device)
            #expect(device.calls.isEmpty, "the finder hands the switch (\(on)) and whether the app is open (\(open))")
        }
        let device = FakePlaceDevice(access: .unknown)
        SessionPlaceRun().find(end: false, for: id, at: now, device: device)
        #expect(device.calls == [.ask], "the first session asks for location while using the app")
    }

    @Test func turningTheSwitchOnReadsTheLocationAccess() {
        let refused = FakePlaceDevice(access: .refused)
        SessionPlaceRun().switched(true, device: refused)
        #expect(refused.calls == [.off(notice: true)], "location refused in the Settings app turns the switch off with a notice")
        let unknown = FakePlaceDevice(access: .unknown)
        SessionPlaceRun().switched(true, device: unknown)
        #expect(unknown.calls == [.ask])
        let off = FakePlaceDevice()
        SessionPlaceRun().switched(false, device: off)
        #expect(off.calls == [.stop])
    }

    @Test func anAnswerReadsTheSwitch() {
        for on in [true, false] {
            let device = FakePlaceDevice(access: .unknown)
            let run = SessionPlaceRun()
            run.find(end: false, for: id, at: now, device: device)
            device.clear()
            device.placesOn = on
            run.answered(.allowed, device: device)
            #expect(device.calls == (on ? [.fix] : []), "a yes after the switch went off takes no fix")
        }
    }

    @Test func aPassingFailureAsksAgainOnlyWhileOpen() {
        for open in [true, false] {
            let device = FakePlaceDevice()
            let run = SessionPlaceRun()
            run.find(end: false, for: id, at: now, device: device)
            device.clear()
            device.open = open
            run.failed(domain: SessionPlaceSteps.Failure.locationDomain, code: SessionPlaceSteps.Failure.locationUnknown, device: device)
            #expect(device.calls == (open ? [.fix] : []), "the finder hands whether the app is open to a failure")
        }
        let device = FakePlaceDevice()
        let run = SessionPlaceRun()
        run.find(end: false, for: id, at: now, device: device)
        device.clear()
        device.placesOn = false
        run.failed(domain: SessionPlaceSteps.Failure.locationDomain, code: SessionPlaceSteps.Failure.locationUnknown, device: device)
        #expect(device.calls.isEmpty, "the finder hands the switch to a failure")
    }

    @Test func aFixNamesSessionsOnlyWithTheSwitchOn() {
        for on in [true, false] {
            let device = FakePlaceDevice()
            let run = SessionPlaceRun()
            run.find(end: false, for: id, at: now, device: device)
            device.placesOn = on
            #expect(run.located(at: now, device: device) == (on ? [SessionPlaceSteps.Wait(id: id, end: false)] : []))
        }
    }
}
