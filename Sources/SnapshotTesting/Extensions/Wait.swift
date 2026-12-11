public import Foundation
// swift-linter:disable:next xctest import
// REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
import XCTest

extension Snapshotting {
    public static func wait(
        for duration: TimeInterval,
        on strategy: Self
    ) -> Self {
        Self(
            pathExtension: strategy.pathExtension,
            diffing: strategy.diffing,
            asyncSnapshot: { value in
                Async { callback in
                    let expectation = XCTestExpectation(description: "Wait")
                    DispatchQueue.main.asyncAfter(deadline: .now() + duration) {
                        expectation.fulfill()
                    }
                    _ = XCTWaiter.wait(for: [expectation], timeout: duration + 1)
                    strategy.snapshot(value).run(callback)
                }
            }
        )
    }
}
