public func withSnapshotTesting<R>(
    record: SnapshotTestingConfiguration.Record? = nil,
    diffTool: SnapshotTestingConfiguration.DiffTool? = nil,
    operation: () throws -> R
) rethrows -> R {
    try SnapshotTestingConfiguration.$current.withValue(
        SnapshotTestingConfiguration(
            record: record ?? SnapshotTestingConfiguration.current?.record ?? _record,
            diffTool: diffTool ?? SnapshotTestingConfiguration.current?.diffTool
                ?? SnapshotTesting._diffTool
        )
    ) {
        try operation()
    }
}

@concurrent
public func withSnapshotTesting<R>(
    record: SnapshotTestingConfiguration.Record? = nil,
    diffTool: SnapshotTestingConfiguration.DiffTool? = nil,
    operation: @concurrent () async throws -> R
) async rethrows -> R {
    try await SnapshotTestingConfiguration.$current.withValue(
        SnapshotTestingConfiguration(
            record: record ?? SnapshotTestingConfiguration.current?.record ?? _record,
            diffTool: diffTool ?? SnapshotTestingConfiguration.current?.diffTool ?? _diffTool
        )
    ) {
        try await operation()
    }
}

public struct SnapshotTestingConfiguration: Sendable {
    @_spi(Internals)
    @TaskLocal public static var current: Self?

    public var diffTool: DiffTool?

    public var record: Record?

    public init(
        record: Record?,
        diffTool: DiffTool?
    ) {
        self.diffTool = diffTool
        self.record = record
    }

    public struct Record: Equatable, Sendable {
        private let storage: Storage

        public init?(rawValue: String) {
            switch rawValue {
            case "all":
                self.storage = .all

            case "failed":
                self.storage = .failed

            case "missing":
                self.storage = .missing

            case "never":
                self.storage = .never

            default:
                return nil
            }
        }

        public static let all = Self(storage: .all)

        public static let failed = Self(storage: .failed)

        public static let missing = Self(storage: .missing)

        public static let never = Self(storage: .never)

        private init(storage: Storage) {
            self.storage = storage
        }

        private enum Storage: Equatable, Sendable {
            case all
            case failed
            case missing
            case never
        }
    }

    public struct DiffTool: Sendable, ExpressibleByStringLiteral {
        var tool: @Sendable (_ currentFilePath: String, _ failedFilePath: String) -> String

        public init(
            _ tool: @escaping @Sendable (_ currentFilePath: String, _ failedFilePath: String) -> String
        ) {
            self.tool = tool
        }

        public init(stringLiteral value: StringLiteralType) {
            self.tool = { "\(value) \($0) \($1)" }
        }

        public static let ksdiff = Self {
            "ksdiff \"\($0)\" \"\($1)\""
        }

        public static let `default` = Self {
            """
            @\(minus)
            "file://\($0)"
            @\(plus)
            "file://\($1)"

            To configure output for a custom diff tool, use 'withSnapshotTesting'. For example:

                withSnapshotTesting(diffTool: .ksdiff) {
                  // ...
                }
            """
        }
        // swift-linter:disable:next raw concept
        // REASON: Point-Free's public signature; the fork keeps that API.
        public func callAsFunction(currentFilePath: String, failedFilePath: String) -> String {
            self.tool(currentFilePath, failedFilePath)
        }
    }
}

@available(
    iOS,
    deprecated: 9999,
    message: "Use '.all' instead of 'true', and '.missing' instead of 'false'."
)
@available(
    macOS,
    deprecated: 9999,
    message: "Use '.all' instead of 'true', and '.missing' instead of 'false'."
)
@available(
    tvOS,
    deprecated: 9999,
    message: "Use '.all' instead of 'true', and '.missing' instead of 'false'."
)
@available(
    watchOS,
    deprecated: 9999,
    message: "Use '.all' instead of 'true', and '.missing' instead of 'false'."
)
@available(
    visionOS,
    deprecated: 9999,
    message: "Use '.all' instead of 'true', and '.missing' instead of 'false'."
)
extension SnapshotTestingConfiguration.Record: ExpressibleByBooleanLiteral {
    public init(booleanLiteral value: BooleanLiteralType) {
        self = value ? .all : .missing
    }
}

@available(
    *,
    deprecated,
    renamed: "SnapshotTestingConfiguration.DiffTool.default",
    message: "Use '.default' instead of a 'nil' value for 'diffTool'."
)
extension SnapshotTestingConfiguration.DiffTool: ExpressibleByNilLiteral {
    public init(nilLiteral: ()) {
        self = .default
    }
}
