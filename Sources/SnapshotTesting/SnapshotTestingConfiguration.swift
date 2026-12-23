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
    public var diffTool: DiffTool?

    public var record: Record?

    public init(
        record: Record?,
        diffTool: DiffTool?
    ) {
        self.diffTool = diffTool
        self.record = record
    }
}

extension SnapshotTestingConfiguration {
    @_spi(Internals)
    @TaskLocal public static var current: Self?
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
