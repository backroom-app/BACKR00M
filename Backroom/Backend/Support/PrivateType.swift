import Darwin
import MachO

enum PrivateType: String, CaseIterable {
    case backdropView = "MediaCoreUI.BackdropView"
    case backdropIntensityKey = "MediaCoreUI.__Key_backdropIntensity"

    var isPresent: Bool { PrivateType.accessFunctions[self] != nil }

    func resolved<Result>(_ use: (UnsafeRawPointer) -> Result, absent: Result) -> Result {
        PrivateType.accessFunctions[self].flatMap { UnsafeRawPointer(bitPattern: $0) }.map(use) ?? absent
    }

    private var image: String { String(rawValue.prefix { $0 != "." }) }
    private var name: String { String(rawValue.drop { $0 != "." }.dropFirst()) }

    private static let structKind: UInt32 = 17

    private static let accessFunctions: [PrivateType: UInt] = {
        var found: [PrivateType: UInt] = [:]
        for (image, wanted) in Dictionary(grouping: allCases, by: \.image) {
            guard let header = header(of: image) else { continue }
            var size: UInt = 0
            guard let start = getsectiondata(header, "__TEXT", "__swift5_types", &size) else { continue }
            for at in stride(from: 0, to: Int(size), by: MemoryLayout<Int32>.size) {
                let entry = UnsafeRawPointer(start + at)
                let offset = Int(entry.load(as: Int32.self))
                guard offset & 3 == 0 else { continue }
                let descriptor = entry + offset
                guard descriptor.load(as: UInt32.self) & 0x1F == structKind else { continue }
                let name = String(cString: target(of: descriptor + 8).assumingMemoryBound(to: CChar.self))
                guard let type = wanted.first(where: { $0.name == name }) else { continue }
                found[type] = UInt(bitPattern: target(of: descriptor + 12))
            }
        }
        return found
    }()

    private static func target(of field: UnsafeRawPointer) -> UnsafeRawPointer {
        field + Int(field.load(as: Int32.self))
    }

    private static func header(of image: String) -> UnsafePointer<mach_header_64>? {
        let file = "/\(image).framework/\(image)"
        _ = dlopen("/System/Library/PrivateFrameworks" + file, RTLD_LAZY)
        for index in 0..<_dyld_image_count() {
            guard let path = _dyld_get_image_name(index), String(cString: path).hasSuffix(file),
                  let header = _dyld_get_image_header(index) else { continue }
            return UnsafeRawPointer(header).assumingMemoryBound(to: mach_header_64.self)
        }
        return nil
    }
}
