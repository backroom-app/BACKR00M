import Darwin

func privateSymbol(_ name: StaticString) -> UnsafeMutableRawPointer? {
    dlsym(UnsafeMutableRawPointer(bitPattern: -2), name.description)
}

func privateSymbol<T>(_ name: StaticString, as type: T.Type) -> T? {
    privateSymbol(name).map { unsafeBitCast($0, to: type) }
}
