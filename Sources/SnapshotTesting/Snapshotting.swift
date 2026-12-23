import Foundation

public struct Snapshotting<Value, Format> {
    public var pathExtension: String?

    public var diffing: Diffing<Format>

    public var snapshot: (Value) -> Async<Format>

    public init(
        pathExtension: String?,
        diffing: Diffing<Format>,
        asyncSnapshot: @escaping (_ value: Value) -> Async<Format>
    ) {
        self.pathExtension = pathExtension
        self.diffing = diffing
        self.snapshot = asyncSnapshot
    }

    public init(
        pathExtension: String?,
        diffing: Diffing<Format>,
        snapshot: @escaping (_ value: Value) -> Format
    ) {
        self.init(pathExtension: pathExtension, diffing: diffing) {
            Async(value: snapshot($0))
        }
    }
}

public typealias SimplySnapshotting<Format> = Snapshotting<Format, Format>

extension Snapshotting where Value == Format {
    public init(pathExtension: String?, diffing: Diffing<Format>) {
        self.init(
            pathExtension: pathExtension,
            diffing: diffing,
            snapshot: { $0 }
        )
    }
}

extension Snapshotting {

    public func pullback<NewValue>(
        _ transform: @escaping (_ otherValue: NewValue) -> Value
    )
        -> Snapshotting<NewValue, Format>
    {
        self.asyncPullback { newValue in Async(value: transform(newValue)) }
    }

    public func asyncPullback<NewValue>(
        _ transform: @escaping (_ otherValue: NewValue) -> Async<Value>
    ) -> Snapshotting<NewValue, Format> {
        Snapshotting<NewValue, Format>(
            pathExtension: self.pathExtension,
            diffing: self.diffing
        ) { newValue in
            .init { callback in
                transform(newValue).run { value in
                    self.snapshot(value).run { snapshot in
                        callback(snapshot)
                    }
                }
            }
        }
    }
}
