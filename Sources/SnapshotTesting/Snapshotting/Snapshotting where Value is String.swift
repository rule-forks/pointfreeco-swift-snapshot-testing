import Foundation

extension Snapshotting where Value == String, Format == String {
    public static var lines: Snapshotting {
        Snapshotting(pathExtension: "txt", diffing: .lines)
    }
}
