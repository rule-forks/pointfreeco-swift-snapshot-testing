public struct Async<Value> {
    public let run: (@escaping (Value) -> Void) -> Void

    public init(run: @escaping (_ callback: @escaping (Value) -> Void) -> Void) {
        self.run = run
    }

    public init(value: Value) {
        self.init { callback in callback(value) }
    }
}

extension Async {

    public func map<NewValue>(_ transform: @escaping (Value) -> NewValue) -> Async<NewValue> {
        .init { callback in
            self.run { value in callback(transform(value)) }
        }
    }
}
