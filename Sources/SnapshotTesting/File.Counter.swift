internal import Synchronization

extension File {
    final class Counter: Sendable {
        // SAFETY: assertions count synchronously, from whichever thread a test runs on.
        private let counts = Mutex<[String: Int]>([:])

        init() {}
    }
}

extension File.Counter {
    func next(for key: String) -> Int {
        counts.withLock { counts in
            let next = counts[key, default: 0] + 1
            counts[key] = next
            return next
        }
    }

    func reset() {
        counts.withLock { $0.removeAll() }
    }
}
