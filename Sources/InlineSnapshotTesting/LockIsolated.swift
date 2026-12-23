import Foundation
internal import Synchronization
@_spi(Internals)
public final class LockIsolated<Value>: Sendable {
    // SAFETY: parallel tests record their inline snapshots synchronously, from any thread.
    private let state: Mutex<Value>
    init(_ value: @autoclosure @Sendable () -> Value) {
        self.state = Mutex(value())
    }
}

extension LockIsolated {
    @_spi(Internals)
    public func withLock<T: Sendable, E: Swift.Error>(
        _ operation: @Sendable (inout Value) throws(E) -> T
    ) throws(E) -> T {
        try state.withLock { value throws(E) -> T in try operation(&value) }
    }
}
