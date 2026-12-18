public import Foundation
#if os(Linux)
    // swift-linter:disable:next xctest import
    // REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
    import XCTest
#else
    // swift-linter:disable:next xctest import
    // REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
    public import XCTest
#endif

public struct Diffing<Value> {
    public var toData: (Value) -> Data

    public var fromData: (Data) -> Value

    @available(*, deprecated, message: "Use 'diffV2'")
    public var diff: (Value, Value) -> (String, [XCTAttachment])? {
        @storageRestrictions(initializes: diffV2)
        init(diff) {
            self.diffV2 = {
                guard let (message, attachments) = diff($0, $1)
                else {
                    return nil
                }
                return (message, attachments.map(DiffAttachment.xcTest))
            }
        }
        get {
            {
                guard let (message, attachments) = diffV2($0, $1)
                else { return nil }
                return (
                    message,
                    attachments.compactMap {
                        guard case .xcTest(let attachment) = $0 else { return nil }
                        return attachment
                    }
                )
            }
        }
        set {
            diffV2 = {
                guard let (message, attachments) = newValue($0, $1)
                else {
                    return nil
                }
                return (message, attachments.map(DiffAttachment.xcTest))
            }
        }
    }

    public var diffV2: (Value, Value) -> (String, [DiffAttachment])?

    @available(*, deprecated, message: "Use 'Diffing.diff'")
    public init(
        toData: @escaping (_ value: Value) -> Data,
        fromData: @escaping (_ data: Data) -> Value,
        diff: @escaping (_ lhs: Value, _ rhs: Value) -> (String, [XCTAttachment])?
    ) {
        self.toData = toData
        self.fromData = fromData
        self.diff = diff
    }

    private init(
        toData: @escaping (Value) -> Data,
        fromData: @escaping (Data) -> Value,
        diffV2: @escaping (Value, Value) -> (String, [DiffAttachment])?
    ) {
        self.toData = toData
        self.fromData = fromData
        self.diffV2 = diffV2
    }
}

public enum DiffAttachment {
    @available(*, deprecated)
    case xcTest(XCTAttachment)
    case data(Data, name: String)
}

extension Diffing {

    public static func diff(
        toData: @escaping (_ value: Value) -> Data,
        fromData: @escaping (_ data: Data) -> Value,
        diffV2: @escaping (_ lhs: Value, _ rhs: Value) -> (String, [DiffAttachment])?
    ) -> Self {
        Diffing(toData: toData, fromData: fromData, diffV2: diffV2)
    }
}
