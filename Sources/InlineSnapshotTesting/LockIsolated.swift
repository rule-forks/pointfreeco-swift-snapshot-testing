import Synchronization

@_spi(Internals)
public final class LockIsolated<Value>: Sendable {
    // SAFETY: Point-Free's SPI gives its value to a synchronous closure, from any thread.
    private let value: Mutex<Value>

    init(_ value: sending Value) {
        self.value = Mutex(value)
    }
}

extension LockIsolated {

    @_spi(Internals)
    public func withLock<T: Sendable>(
        _ operation: @Sendable (inout Value) throws -> T
    ) rethrows -> T {
        try value.withLock { value in try operation(&value) }
    }
}
