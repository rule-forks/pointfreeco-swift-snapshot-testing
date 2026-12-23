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

public enum DiffAttachment {
    @available(*, deprecated)
    case xcTest(XCTAttachment)
    case data(Data, name: String)
}
