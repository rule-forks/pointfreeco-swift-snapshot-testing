import Foundation

#if canImport(SwiftSyntax509)
    @_spi(Internals) import SnapshotTesting

    @_spi(Internals) public struct InlineSnapshot: Hashable, Sendable {
        public var expected: String?
        public var actual: String?
        public var wasRecording: Bool
        public var syntaxDescriptor: InlineSnapshotSyntaxDescriptor
        public var function: String
        public var line: UInt
        public var column: UInt
    }
#endif
