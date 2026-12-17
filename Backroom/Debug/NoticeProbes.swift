#if NOTICE_PROBES
import SwiftUI

@MainActor
enum NoticeProbes {
    static func toastShowText(_ text: String) { Toast.show(text) }
    static func toastSharedShowText(_ text: String) { Toast.shared.show(text) }
    static func toastShowErrorText(_ error: any Error) { Toast.show(error.localizedDescription) }
    static func toastBindingText(_ text: Binding<String?>) -> some View { EmptyView().toast(text) }
}
#endif
