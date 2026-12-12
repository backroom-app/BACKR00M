public protocol Cancellable { func cancel() }
public final class AnyCancellable: Cancellable, Hashable {
    let body: () -> Void
    public init(_ body: @escaping () -> Void) { self.body = body }
    public func cancel() { body() }
    public static func == (l: AnyCancellable, r: AnyCancellable) -> Bool { l === r }
    public func hash(into h: inout Hasher) { h.combine(ObjectIdentifier(self)) }
}
public protocol Publisher { associatedtype Output; associatedtype Failure: Error
    func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable }
public final class ObservableObjectPublisher: Publisher {
    public typealias Output = Void; public typealias Failure = Never
    var subs: [() -> Void] = []
    public init() {}
    public func send() { subs.forEach { $0() } }
    public func sink(receiveValue: @escaping (Void) -> Void) -> AnyCancellable { subs.append { receiveValue(()) }; return AnyCancellable {} }
    public func sink(_ f: @escaping () -> Void) -> AnyCancellable { subs.append(f); return AnyCancellable {} }
}
public protocol ObservableObject: AnyObject { associatedtype ObjectWillChangePublisher = ObservableObjectPublisher
    var objectWillChange: ObjectWillChangePublisher { get } }
nonisolated(unsafe) private var publishers: [ObjectIdentifier: ObservableObjectPublisher] = [:]
extension ObservableObject where ObjectWillChangePublisher == ObservableObjectPublisher {
    public var objectWillChange: ObservableObjectPublisher {
        if let p = publishers[ObjectIdentifier(self)] { return p }
        let p = ObservableObjectPublisher(); publishers[ObjectIdentifier(self)] = p; return p
    }
}
@propertyWrapper public struct Published<Value> {
    public final class Box { public var value: Value; var subs: [(Value) -> Void] = []; init(_ v: Value) { value = v } }
    public struct Publisher: Combine.Publisher {
        public typealias Output = Value; public typealias Failure = Never
        public let box: Box
        public func sink(receiveValue: @escaping (Value) -> Void) -> AnyCancellable { box.subs.append(receiveValue); receiveValue(box.value); return AnyCancellable {} }
    }
    let box: Box
    public init(wrappedValue: Value) { box = Box(wrappedValue) }
    public var wrappedValue: Value {
        get { box.value }
        nonmutating set { box.subs.forEach { $0(newValue) }; box.value = newValue }
    }
    public static subscript<EnclosingSelf: ObservableObject>(
        _enclosingInstance object: EnclosingSelf,
        wrapped wrappedKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Value>,
        storage storageKeyPath: ReferenceWritableKeyPath<EnclosingSelf, Published<Value>>
    ) -> Value where EnclosingSelf.ObjectWillChangePublisher == ObservableObjectPublisher {
        get { object[keyPath: storageKeyPath].box.value }
        set {
            object.objectWillChange.send()
            object[keyPath: storageKeyPath].wrappedValue = newValue
        }
    }
    public var projectedValue: Publisher { mutating get { Publisher(box: box) } set { } }
}
public struct Just<Output>: Publisher { public typealias Failure = Never
    public let output: Output; public init(_ o: Output) { output = o }
    public func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable { receiveValue(output); return AnyCancellable {} }
    public func assign(to published: inout Published<Output>.Publisher) { published.box.value = output }
}
public struct DropFirst<Upstream: Publisher>: Publisher {
    public typealias Output = Upstream.Output
    public typealias Failure = Upstream.Failure
    let upstream: Upstream
    let count: Int
    final class Seen { var count = 0 }
    public func sink(receiveValue: @escaping (Output) -> Void) -> AnyCancellable {
        let seen = Seen(), skip = count
        return upstream.sink { value in
            seen.count += 1
            if seen.count > skip { receiveValue(value) }
        }
    }
}
extension Publisher {
    public func dropFirst(_ count: Int = 1) -> DropFirst<Self> { DropFirst(upstream: self, count: count) }
}
