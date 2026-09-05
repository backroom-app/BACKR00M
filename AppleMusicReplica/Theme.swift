import SwiftUI

enum Palette {
    static let accent = Color(hex: 0xFF0040)
    static let controlBackground = Color(hex: 0x1C1C1E)
    static let secondaryText = Color(hex: 0x8D8D94)
    static let separator = Color.white.opacity(0.12)
}

extension Color {
    init(hex: UInt, alpha: Double = 1) {
        self.init(
            .sRGB,
            red: Double((hex >> 16) & 0xFF) / 255,
            green: Double((hex >> 8) & 0xFF) / 255,
            blue: Double(hex & 0xFF) / 255,
            opacity: alpha
        )
    }
}