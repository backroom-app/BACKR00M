#if DEBUG
import SwiftUI

struct NoteRingSections: View {
    @FileStorage(NoteMorph.settingKey) private var wholeNoteRaw = ""

    var body: some View {
        Section {
            HStack {
                Spacer()
                WholeNoteRingView(side: Design.Shared.loadingRingLargest)
                Spacer()
            }
            SettingRow {
                Toggle("Whole Note Loading Ring", isOn: Binding(get: { wholeNoteRaw == "on" }, set: { wholeNoteRaw = $0 ? "on" : "" }))
                Text("The loading ring spins and turns into a whole note and back. With Reduce Motion on, it only spins. On, every loading ring in the app uses it.")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
        } header: {
            Text("Loading ring")
        }
    }
}
#endif
