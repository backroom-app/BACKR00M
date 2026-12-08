import SwiftUI
import UIKit

enum HandIcons {
    static let key = "AMRHandIcons"
    static let fallback = "marker"

    static func asset(_ name: String) -> String? {
        let folder: String
        switch FileDefaults.shared.string(forKey: key) ?? fallback {
        case "sketch": folder = "HandDrawnA"
        case "marker": folder = "HandDrawnB"
        default: return nil
        }
        let full = folder + "/" + name
        return UIImage(named: full) != nil ? full : nil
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
}

extension Image {
    init(barIcon name: String) {
        let config = UIImage.SymbolConfiguration(textStyle: .body, scale: .large)
        if let asset = HandIcons.asset(name),
           let symbol = UIImage(named: asset, in: nil, with: config)?.withTintColor(.white),
           symbol.size.width > 0 {
            let drawn = UIGraphicsImageRenderer(size: symbol.size).image { _ in symbol.draw(at: .zero) }
            self.init(uiImage: drawn.withRenderingMode(.alwaysOriginal))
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
