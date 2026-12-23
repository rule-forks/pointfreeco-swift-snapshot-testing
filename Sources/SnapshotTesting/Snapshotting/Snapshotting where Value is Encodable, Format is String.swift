public import Foundation

extension Snapshotting where Value: Encodable, Format == String {
    @available(iOS 11.0, macOS 10.13, tvOS 11.0, watchOS 4.0, *)
    public static var json: Snapshotting {
        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        return .json(encoder)
    }

    public static func json(_ encoder: JSONEncoder) -> Snapshotting {
        var snapshotting = SimplySnapshotting.lines.pullback { (encodable: Value) in
            do throws(any Swift.Error) {
                return try String(decoding: encoder.encode(encodable), as: UTF8.self)
            } catch {
                preconditionFailure("The value could not be encoded: \(error)")
            }
        }
        snapshotting.pathExtension = "json"
        return snapshotting
    }

    public static var plist: Snapshotting {
        let encoder = PropertyListEncoder()
        encoder.outputFormat = .xml
        return .plist(encoder)
    }

    public static func plist(_ encoder: PropertyListEncoder) -> Snapshotting {
        var snapshotting = SimplySnapshotting.lines.pullback { (encodable: Value) in
            do throws(any Swift.Error) {
                return try String(decoding: encoder.encode(encodable), as: UTF8.self)
            } catch {
                preconditionFailure("The value could not be encoded: \(error)")
            }
        }
        snapshotting.pathExtension = "plist"
        return snapshotting
    }
}
