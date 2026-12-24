extension Snapshotting where Value == String, Format == String {
    public static var lines: Snapshotting<String, String> {
        Snapshotting(pathExtension: "txt", diffing: .lines)
    }
}
