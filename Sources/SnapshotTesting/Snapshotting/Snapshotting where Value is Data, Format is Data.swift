public import Foundation
// swift-linter:disable:next xctest import
// REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
import XCTest

extension Snapshotting where Value == Data, Format == Data {
    public static var data: Snapshotting {
        return .init(
            pathExtension: nil,
            diffing: .diff(
                toData: { $0 },
                fromData: { $0 },
                diffV2: { old, new in
                    guard old != new else { return nil }
                    let message =
                        old.count == new.count
                        ? "Expected data to match"
                        : "Expected \(new) to match \(old)"
                    return (message, [])
                }
            )
        )
    }
}
