import CoreText
import SwiftUI
import UIKit

struct BackroomWatermark: View {
    static let shade = 0.35
    @State private var captured = BackroomWatermark.screenCaptured

    var body: some View {
        Group {
            if captured {
                Text("BACKROOM")
                    .font(WatermarkFont.font)
                    .tracking(Design.Shared.watermarkTracking)
                    .foregroundStyle(Palette.secondaryText)
                    .opacity(BackroomWatermark.shade)
            }
        }
        .allowsHitTesting(false)
        .accessibilityHidden(true)
        .onReceive(NotificationCenter.default.publisher(for: UIScreen.capturedDidChangeNotification)) { _ in
            captured = BackroomWatermark.screenCaptured
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.didBecomeActiveNotification)) { _ in
            captured = BackroomWatermark.screenCaptured
        }
    }

    private static var screenCaptured: Bool {
        UIApplication.shared.appKeyWindow?.windowScene?.screen.isCaptured ?? false
    }
}

private enum WatermarkFont {
    static let name: String = {
        if let url = Bundle.main.url(forResource: "IBMPlexMono-SemiBold", withExtension: "ttf") {
            CTFontManagerRegisterFontsForURL(url as CFURL, .process, nil)
        }
        return "IBMPlexMono-SemiBold"
    }()

    static var font: Font {
        .custom(name, size: UIFont.preferredFont(forTextStyle: .caption2).pointSize, relativeTo: .caption2)
    }
}
