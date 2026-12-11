import CustomDump
public import SnapshotTesting

extension Snapshotting where Format == String {
    public static var customDump: Snapshotting {
        SimplySnapshotting.lines.pullback(String.init(customDumping:))
    }
}
