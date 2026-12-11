#if os(Linux) || os(Android) || os(Windows)
    public import Foundation

    public struct XCTAttachment {
        public init(data: Data) {}
        public init(data: Data, uniformTypeIdentifier: String) {}
    }
#endif
