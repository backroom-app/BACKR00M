import QuartzCore

extension CALayer {
    var allowsGroupBlending: Bool {
        get { (value(forKey: "allowsGroupBlending") as? Bool) ?? true }
        set { setValue(newValue, forKey: "allowsGroupBlending") }
    }
}
