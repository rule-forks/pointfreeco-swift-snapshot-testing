extension SnapshotTestingConfiguration {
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
    }
}

extension SnapshotTestingConfiguration.DiffTool {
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
