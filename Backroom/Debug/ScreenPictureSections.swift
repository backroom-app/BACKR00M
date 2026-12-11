#if DEBUG
import SwiftUI

struct ScreenPictureSections: View {
    @State private var keep = ScreenPictures.isOn
    @State private var count = 0
    @State private var zipping = false

    var body: some View {
        Section {
            SettingRow {
                Toggle("Keep Screen Pictures", isOn: $keep)
                    .onChange(of: keep) { _, on in ScreenPictures.isOn = on }
                Text("Saves a picture of the screen after each touch and each new page, with what was shown, so the screens can be looked at later. Keeps the newest \(ScreenPictureBook.limits.pictures), up to \(Int64(ScreenPictureBook.limits.bytes).formatted(.byteCount(style: .memory))).")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            LabeledContent("Pictures saved", value: "\(count)")
        } header: {
            Text("Screen pictures")
        }
        .task {
            count = await Work.io.read { ScreenPictureBook.count(in: ScreenPictures.folder) }
        }
        ListActionSection {
            Button("Share Screen Pictures") { share() }
                .buttonStyle(.universal)
                .disabled(count == 0 || zipping)
        }
    }

    private func share() {
        zipping = true
        Task {
            let zip = await Work.io.read { ScreenPictures.zipped() }
            zipping = false
            if let zip { ShareKit.present([zip]) }
        }
    }
}
#endif
