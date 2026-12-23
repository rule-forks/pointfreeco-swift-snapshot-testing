#if canImport(Testing)
    public import Testing

    public struct _SnapshotsTestTrait: SuiteTrait, TestTrait {
        public let isRecursive = true
        let configuration: SnapshotTestingConfiguration
    }

    extension Trait where Self == _SnapshotsTestTrait {
        public static var snapshots: Self {
            snapshots()
        }

        public static func snapshots(
            record: SnapshotTestingConfiguration.Record? = nil,
            diffTool: SnapshotTestingConfiguration.DiffTool? = nil
        ) -> Self {
            _SnapshotsTestTrait(
                configuration: SnapshotTestingConfiguration(
                    record: record,
                    diffTool: diffTool
                )
            )
        }

        public static func snapshots(
            _ configuration: SnapshotTestingConfiguration
        ) -> Self {
            _SnapshotsTestTrait(configuration: configuration)
        }
    }

    #if compiler(>=6.1)
        extension _SnapshotsTestTrait: TestScoping {
            public func provideScope(
                for test: Test,
                testCase: Test.Case?,
                performing function: @Sendable @concurrent () async throws -> Void
            ) async throws {
                try await withSnapshotTesting(
                    record: configuration.record,
                    diffTool: configuration.diffTool
                ) {
                    try await File.$counter.withValue(File.Counter()) {
                        try await function()
                    }
                }
            }
        }
    #endif
#endif
