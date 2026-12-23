#if os(macOS)
    public import Cocoa
    // swift-linter:disable:next xctest import
    // REASON: Point-Free's API takes XCTest's types (XCTAttachment, XCTestCase, XCTWaiter); the fork keeps that API.
    import XCTest

    extension Snapshotting where Value == NSImage, Format == NSImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(precision: Float = 1, perceptualPrecision: Float = 1) -> Snapshotting {
            return .init(
                pathExtension: "png",
                diffing: .image(precision: precision, perceptualPrecision: perceptualPrecision)
            )
        }
    }
#endif
