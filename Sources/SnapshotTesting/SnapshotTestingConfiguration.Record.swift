extension SnapshotTestingConfiguration {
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

        private init(storage: Storage) {
            self.storage = storage
        }
    }
}

extension SnapshotTestingConfiguration.Record {
    public static let all = Self(storage: .all)

    public static let failed = Self(storage: .failed)

    public static let missing = Self(storage: .missing)

    public static let never = Self(storage: .never)
}

extension SnapshotTestingConfiguration.Record {
    private enum Storage: Equatable, Sendable {
        case all
        case failed
        case missing
        case never
    }
}
