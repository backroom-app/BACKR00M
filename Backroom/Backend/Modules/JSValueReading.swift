import JavaScriptCore

extension JSValue {
    func property(_ key: String) -> JSValue? {
        guard isObject, let value = objectForKeyedSubscript(key), !value.isUndefined, !value.isNull else { return nil }
        return value
    }

    func text(_ key: String) -> String? {
        guard let value = property(key), value.isString || value.isNumber else { return nil }
        return value.toString()
    }
}
