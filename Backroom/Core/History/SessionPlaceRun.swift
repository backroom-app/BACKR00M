import Foundation

@MainActor
protocol SessionPlaceDevice: AnyObject {
    var locationAccess: SessionPlaceSteps.Access { get }
    var placesOn: Bool { get }
    var open: Bool { get }
    func askAccess()
    func requestFix()
    func stopFixes()
    func turnPlacesOff(notice: Bool)
}

@MainActor
final class SessionPlaceRun {
    private var steps = SessionPlaceSteps()

    func switched(_ on: Bool, device: some SessionPlaceDevice) {
        let wanted = steps.switched(on: on, access: device.locationAccess)
        Self.perform(wanted, on: device)
    }

    func find(end: Bool, for id: UUID, at now: Date, device: some SessionPlaceDevice) {
        let wanted = steps.find(end: end, for: id, at: now, access: device.locationAccess, on: device.placesOn, open: device.open)
        Self.perform(wanted, on: device)
    }

    func answered(_ access: SessionPlaceSteps.Access, device: some SessionPlaceDevice) {
        let wanted = steps.answered(access, on: device.placesOn, open: device.open)
        Self.perform(wanted, on: device)
    }

    func failed(domain: String, code: Int, device: some SessionPlaceDevice) {
        let wanted = steps.failed(domain: domain, code: code, on: device.placesOn, open: device.open)
        Self.perform(wanted, on: device)
    }

    func located(at fix: Date, device: some SessionPlaceDevice) -> [SessionPlaceSteps.Wait] {
        steps.located(at: fix, on: device.placesOn)
    }

    static func perform(_ wanted: [SessionPlaceSteps.Step], on device: some SessionPlaceDevice) {
        for step in wanted {
            switch step {
            case .ask: device.askAccess()
            case .locate: device.requestFix()
            case .stop: device.stopFixes()
            case .refuseLoudly: if device.placesOn { device.turnPlacesOff(notice: true) }
            case .turnOffQuietly: device.turnPlacesOff(notice: false)
            }
        }
    }
}
