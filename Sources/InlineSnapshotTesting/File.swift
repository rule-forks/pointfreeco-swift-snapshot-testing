#if canImport(SwiftSyntax509)
    @_spi(Internals) import SnapshotTesting

    @_spi(Internals) public struct File: Hashable {
        public let path: StaticString
    }
#endif
