import SwiftUI

@main
struct AppleMusicReplicaApp: App {
    init() {
        // ROUND 45U: log the bleed-reference capture mode at launch, not just
        // when Now Playing appears — otherwise there is no way to tell whether
        // the DEVICECTL_CHILD_ env var actually reached the app until someone
        // is already holding a screenshot.
        //
        // stderr, not print(): stdout is block-buffered when it is a pipe, so
        // a one-line print() sits in a 4KB buffer and never reaches
        // `devicectl --console` until the process exits. stderr is unbuffered.
        FileHandle.standardError.write(Data(
            "[BD-BLEEDREF] launch: bleedReferenceFill=\(BackdropTuning.bleedReferenceFill)\n"
                .utf8))
        amrBootBeacon()
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}

// Build-91 telemetry (uploads only — no remote commands, no polling).
// Lets the Mac tell which build is installed and when the popup opens/closes.
private let amrDevBase = "https://macbook-pro.tail03cfa5.ts.net"

func amrPublish(_ text: String, name: String) {
    guard let url = URL(string: "\(amrDevBase)/upload?name=\(name)") else { return }
    var req = URLRequest(url: url)
    req.httpMethod = "POST"
    req.timeoutInterval = 20
    req.setValue("text/plain; charset=utf-8", forHTTPHeaderField: "Content-Type")
    req.httpBody = Data(text.utf8)
    URLSession.shared.dataTask(with: req).resume()
}

private func amrBootBeacon() {
    let v = Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "?"
    let b = Bundle.main.infoDictionary?["CFBundleVersion"] as? String ?? "?"
    amrPublish("boot version=\(v) build=\(b) at \(Date())\n", name: "boot.txt")
}