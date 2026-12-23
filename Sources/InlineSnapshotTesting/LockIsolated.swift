import Foundation
internal import Synchronization
@_spi(Internals)
public final class LockIsolated<Value>: Sendable {
    // SAFETY: parallel tests record their inline snapshots synchronously, from any thread.
    private let state: Mutex<Value>
    init(_ value: @autoclosure @Sendable () throws -> Value) rethrows {
        self.state = Mutex(try value())
    }
}

extension LockIsolated {
    @_spi(Internals)
    public func withLock<T: Sendable>(
        _ operation: @Sendable (inout Value) throws -> T
    ) rethrows -> T {
        try state.withLock { try operation(&$0) }
    }
}
