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
    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .preferredColorScheme(.dark)
        }
    }
}