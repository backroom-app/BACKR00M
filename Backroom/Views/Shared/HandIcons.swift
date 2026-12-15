import SwiftUI
import UIKit

enum HandIcons {
    static func asset(_ name: String) -> String? {
        guard HandIconSize.drawsHand(name) else { return nil }
        let full = "HandDrawnB/" + name
        return UIImage(named: full) != nil ? full : nil
    }

    static func asset(_ name: String, drawnAt size: CGFloat) -> String? {
        guard HandIconSize.drawsHand(at: size) else { return nil }
        guard HandIconSize.drawsHand(name) else { return nil }
        guard size >= Design.Shared.calmIconFrom else { return asset(name) }
        let calm = "HandDrawnBig/" + name
        return UIImage(named: calm) != nil ? calm : asset(name)
    }

    static func drawn(_ name: String, _ configuration: UIImage.SymbolConfiguration, color: UIColor = .white, drawnAt size: CGFloat? = nil) -> UIImage? {
        if let size, !HandIconSize.drawsHand(at: size) { return nil }
        guard let asset = asset(name), let base = UIImage(named: asset) else { return nil }
        let symbol = (base.applyingSymbolConfiguration(configuration) ?? base).withTintColor(color)
        guard symbol.size.width > 0 else {
            TouchLog.log("hand icon \(name) has no size")
            return nil
        }
        return UIGraphicsImageRenderer(size: symbol.size).image { _ in symbol.draw(at: .zero) }
    }

    @MainActor static func drawBackArrow() {
        guard let asset = asset("chevron.left"), let arrow = UIImage(named: asset) else { return }
        let bar = UINavigationBar.appearance()
        bar.backIndicatorImage = arrow
        bar.backIndicatorTransitionMaskImage = arrow
    }
}

struct BigIcon: View {
    let name: String
    let size: CGFloat

    var body: some View {
        Image(icon: name, drawnAt: size)
            .font(.system(size: size))
    }
}

extension Image {
    init(icon name: String) {
        if let asset = HandIcons.asset(name) {
            self.init(asset)
        } else {
            self.init(systemName: name)
        }
    }

    init(icon name: String, drawnAt size: CGFloat) {
        if let asset = HandIcons.asset(name, drawnAt: size) {
            self.init(asset)
        } else {
            self.init(systemName: name)
        }
    }
}

extension Image {
    init(barIcon name: String) {
        if let drawn = HandIcons.drawn(name, UIImage.SymbolConfiguration(textStyle: .body, scale: .large)) {
            self.init(uiImage: drawn.withRenderingMode(.alwaysOriginal))
        } else {
            self.init(systemName: name)
        }
    }

    init(drawnIcon name: String, pointSize: CGFloat, weight: UIImage.SymbolWeight, color: UIColor) {
        if let drawn = HandIcons.drawn(name, UIImage.SymbolConfiguration(pointSize: pointSize, weight: weight), color: color, drawnAt: pointSize) {
            self.init(uiImage: drawn.withRenderingMode(.alwaysOriginal))
        } else {
            self.init(systemName: name)
        }
    }

    init(menuIcon name: String, color: UIColor? = nil) {
        let config = UIImage.SymbolConfiguration(textStyle: .body, scale: .medium)
        if let drawn = HandIcons.drawn(name, config, color: color ?? .white) {
            self.init(uiImage: drawn.withRenderingMode(color == nil ? .alwaysTemplate : .alwaysOriginal))
        } else if let color, let symbol = UIImage(systemName: name, withConfiguration: config) {
            self.init(uiImage: symbol.withTintColor(color, renderingMode: .alwaysOriginal))
        } else {
            self.init(systemName: name)
        }
    }
}

extension UIImage {
    static func icon(systemName name: String) -> UIImage? {
        if let asset = HandIcons.asset(name) { return UIImage(named: asset) }
        return UIImage(systemName: name)
    }

    static func icon(systemName name: String, withConfiguration configuration: UIImage.Configuration?) -> UIImage? {
        if let asset = HandIcons.asset(name) { return UIImage(named: asset, in: nil, with: configuration) }
        return UIImage(systemName: name, withConfiguration: configuration)
    }
}

extension Label where Title == Text, Icon == Image {
    init(_ titleKey: LocalizedStringKey, icon name: String) {
        self.init { Text(titleKey) } icon: { Image(icon: name) }
    }

    @_disfavoredOverload
    init<S: StringProtocol>(_ title: S, icon name: String) {
        self.init { Text(title) } icon: { Image(icon: name) }
    }
}

extension Button where Label == SwiftUI.Label<Text, Image> {
    init(_ titleKey: LocalizedStringKey, icon name: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(titleKey, icon: name) }
    }

    @_disfavoredOverload
    init<S: StringProtocol>(_ title: S, icon name: String, role: ButtonRole? = nil, action: @escaping () -> Void) {
        self.init(role: role, action: action) { SwiftUI.Label(title, icon: name) }
    }
}

extension Menu where Label == SwiftUI.Label<Text, Image> {
    init(_ titleKey: LocalizedStringKey, icon name: String, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label(titleKey, icon: name) }
    }

    @_disfavoredOverload
    init<S: StringProtocol>(_ title: S, icon name: String, @ViewBuilder content: () -> Content) {
        self.init(content: content) { SwiftUI.Label(title, icon: name) }
    }
}

extension ContentUnavailableView where Label == SwiftUI.Label<Text, Image>, Description == Text?, Actions == EmptyView {
    init(_ titleKey: LocalizedStringKey, icon name: String, description: Text? = nil) {
        self.init {
            SwiftUI.Label(titleKey, icon: name)
        } description: {
            description
        } actions: {
            EmptyView()
        }
    }

    @_disfavoredOverload
    init<S: StringProtocol>(_ title: S, icon name: String, description: Text? = nil) {
        self.init {
            SwiftUI.Label(title, icon: name)
        } description: {
            description
        } actions: {
            EmptyView()
        }
    }
}

extension Tab where Value: Hashable, Content: View, Label == DefaultTabLabel {
    init(_ title: String, icon name: String, value: Value, @ViewBuilder content: () -> Content) {
        if let asset = HandIcons.asset(name) {
            self.init(title, image: asset, value: value, content: content)
        } else {
            self.init(title, systemImage: name, value: value, content: content)
        }
    }
}
