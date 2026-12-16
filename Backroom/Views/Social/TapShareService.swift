#if DEBUG
import CoreBluetooth
import MultipeerConnectivity
import NearbyInteraction
import SwiftUI

@MainActor
final class TapShareService: NSObject, ObservableObject {
    @Published private(set) var session = TapShare.Session()
    @Published private(set) var connected = false
    @Published private(set) var friend: SocialFriends.Person?
    private let tag = String(UUID().uuidString.prefix(8))
    private lazy var peer = MCPeerID(displayName: tag)
    private var mc: MCSession?
    private var advertiser: MCNearbyServiceAdvertiser?
    private var browser: MCNearbyServiceBrowser?
    private var nearby: NISession?
    private var bluetooth: TapBluetooth?
    private var theirTag: String?

    static var preciseDistance: Bool {
        NISession.deviceCapabilities.supportsPreciseDistanceMeasurement
    }

    func start() {
        guard mc == nil else { return }
        let mc = MCSession(peer: peer, securityIdentity: nil, encryptionPreference: .required)
        mc.delegate = self
        self.mc = mc
        let advertiser = MCNearbyServiceAdvertiser(peer: peer, discoveryInfo: ["v": "1"], serviceType: TapShare.serviceType)
        advertiser.delegate = self
        advertiser.startAdvertisingPeer()
        self.advertiser = advertiser
        let browser = MCNearbyServiceBrowser(peer: peer, serviceType: TapShare.serviceType)
        browser.delegate = self
        browser.startBrowsingForPeers()
        self.browser = browser
    }

    func stop() {
        advertiser?.stopAdvertisingPeer()
        browser?.stopBrowsingForPeers()
        mc?.disconnect()
        nearby?.invalidate()
        bluetooth?.stop()
        advertiser = nil
        browser = nil
        mc = nil
        nearby = nil
        bluetooth = nil
    }

    func accept() {
        send(session.accept(me: CreateService.shared.socialUserID ?? ""))
    }

    func decline() {
        send(session.decline())
    }

    private func send(_ messages: [TapShare.Message]) {
        guard let mc, !mc.connectedPeers.isEmpty else { return }
        for message in messages {
            guard let data = try? JSONEncoder().encode(message) else { continue }
            try? mc.send(data, toPeers: mc.connectedPeers, with: .reliable)
        }
    }

    fileprivate func found(_ found: MCPeerID) {
        guard let browser, let mc, mc.connectedPeers.isEmpty, peer.displayName < found.displayName else { return }
        browser.invitePeer(found, to: mc, withContext: nil, timeout: 20)
    }

    fileprivate func changed(_ other: String, connected now: Bool) {
        guard now, !connected else {
            if !now, other == theirTag { connected = false }
            return
        }
        connected = true
        theirTag = other
        advertiser?.stopAdvertisingPeer()
        browser?.stopBrowsingForPeers()
        send([.hello(uwb: ownToken())])
    }

    private func ownToken() -> Data? {
        guard Self.preciseDistance else { return nil }
        let nearby = NISession()
        nearby.delegate = self
        self.nearby = nearby
        return nearby.discoveryToken.flatMap { try? NSKeyedArchiver.archivedData(withRootObject: $0, requiringSecureCoding: true) }
    }

    fileprivate func received(_ data: Data) {
        guard let message = try? JSONDecoder().decode(TapShare.Message.self, from: data) else { return }
        let before = session.phase
        if case .hello(let token) = message { measure(theirs: token) }
        send(session.received(message, me: CreateService.shared.socialUserID ?? ""))
        landed(from: before)
    }

    private func measure(theirs token: Data?) {
        if let token, let nearby,
           let theirs = try? NSKeyedUnarchiver.unarchivedObject(ofClass: NIDiscoveryToken.self, from: token) {
            nearby.run(NINearbyPeerConfiguration(peerToken: theirs))
            return
        }
        nearby?.invalidate()
        nearby = nil
        guard let theirTag else { return }
        let bluetooth = TapBluetooth(tag: tag, theirs: theirTag) { [weak self] signal in
            self?.closeness { $0.signal(signal) }
        }
        self.bluetooth = bluetooth
        bluetooth.start()
    }

    fileprivate func closeness(_ change: (inout TapShare.Session) -> Void) {
        let before = session.phase
        change(&session)
        if before == .looking, session.phase == .asking {
            Haptics.success()
            nearby?.invalidate()
            bluetooth?.stop()
        }
    }

    private func landed(from before: TapShare.Phase) {
        guard before != session.phase, case .shared(let id) = session.phase else { return }
        Haptics.success()
        Task { friend = try? await CreateService.shared.socialProfile(id) }
    }
}

extension TapShareService: MCSessionDelegate {
    nonisolated func session(_ session: MCSession, peer peerID: MCPeerID, didChange state: MCSessionState) {
        let other = peerID.displayName
        let now = state == .connected
        Work.onMain { self.changed(other, connected: now) }
    }

    nonisolated func session(_ session: MCSession, didReceive data: Data, fromPeer peerID: MCPeerID) {
        Work.onMain { self.received(data) }
    }

    nonisolated func session(_ session: MCSession, didReceive stream: InputStream, withName streamName: String,
                             fromPeer peerID: MCPeerID) {
        stream.close()
    }

    nonisolated func session(_ session: MCSession, didStartReceivingResourceWithName resourceName: String,
                             fromPeer peerID: MCPeerID, with progress: Progress) {}

    nonisolated func session(_ session: MCSession, didFinishReceivingResourceWithName resourceName: String,
                             fromPeer peerID: MCPeerID, at localURL: URL?, withError error: (any Error)?) {}
}

extension TapShareService: MCNearbyServiceAdvertiserDelegate {
    nonisolated func advertiser(_ advertiser: MCNearbyServiceAdvertiser, didReceiveInvitationFromPeer peerID: MCPeerID,
                                withContext context: Data?, invitationHandler: @escaping (Bool, MCSession?) -> Void) {
        nonisolated(unsafe) let answer = invitationHandler
        Work.onMain {
            let free = self.mc.map { $0.connectedPeers.isEmpty } ?? false
            answer(free, free ? self.mc : nil)
        }
    }
}

extension TapShareService: MCNearbyServiceBrowserDelegate {
    nonisolated func browser(_ browser: MCNearbyServiceBrowser, foundPeer peerID: MCPeerID,
                             withDiscoveryInfo info: [String: String]?) {
        nonisolated(unsafe) let found = peerID
        Work.onMain { self.found(found) }
    }

    nonisolated func browser(_ browser: MCNearbyServiceBrowser, lostPeer peerID: MCPeerID) {}
}

extension TapShareService: NISessionDelegate {
    nonisolated func session(_ session: NISession, didUpdate nearbyObjects: [NINearbyObject]) {
        let meters = nearbyObjects.first?.distance.map(Double.init)
        Work.onMain { self.closeness { $0.distance(meters) } }
    }

    nonisolated func session(_ session: NISession, didInvalidateWith error: any Error) {}
}

@MainActor
final class TapBluetooth: NSObject {
    static let service = CBUUID(string: "6E1B7C2A-4F0D-4C5E-9A3B-2D8F1E6C7A90")
    private let tag: String
    private let theirs: String
    private let heard: (Int) -> Void
    private var central: CBCentralManager?
    private var peripheral: CBPeripheralManager?

    init(tag: String, theirs: String, heard: @escaping (Int) -> Void) {
        self.tag = tag
        self.theirs = theirs
        self.heard = heard
    }

    func start() {
        central = CBCentralManager(delegate: self, queue: nil)
        peripheral = CBPeripheralManager(delegate: self, queue: nil)
    }

    func stop() {
        central?.stopScan()
        peripheral?.stopAdvertising()
        central = nil
        peripheral = nil
    }

    fileprivate func ready(central on: Bool) {
        guard on else { return }
        central?.scanForPeripherals(withServices: [Self.service], options: [CBCentralManagerScanOptionAllowDuplicatesKey: true])
    }

    fileprivate func ready(peripheral on: Bool) {
        guard on else { return }
        peripheral?.startAdvertising([CBAdvertisementDataServiceUUIDsKey: [Self.service], CBAdvertisementDataLocalNameKey: tag])
    }

    fileprivate func saw(name: String?, signal: Int) {
        guard name == theirs else { return }
        heard(signal)
    }
}

extension TapBluetooth: CBCentralManagerDelegate {
    nonisolated func centralManagerDidUpdateState(_ central: CBCentralManager) {
        let on = central.state == .poweredOn
        Work.onMain { self.ready(central: on) }
    }

    nonisolated func centralManager(_ central: CBCentralManager, didDiscover peripheral: CBPeripheral,
                                    advertisementData: [String: Any], rssi RSSI: NSNumber) {
        let name = advertisementData[CBAdvertisementDataLocalNameKey] as? String
        let signal = RSSI.intValue
        Work.onMain { self.saw(name: name, signal: signal) }
    }
}

extension TapBluetooth: CBPeripheralManagerDelegate {
    nonisolated func peripheralManagerDidUpdateState(_ peripheral: CBPeripheralManager) {
        let on = peripheral.state == .poweredOn
        Work.onMain { self.ready(peripheral: on) }
    }
}
#endif
