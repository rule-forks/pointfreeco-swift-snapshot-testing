#if canImport(AppKit) && !canImport(UIKit)
    package import AppKit
    package import Testing
    import _Testing_AppKit

    package func recordPNGAttachment(_ data: Data, named name: String, sourceLocation: SourceLocation) -> Bool {
        guard name.hasSuffix(".png"), let image = NSImage(data: data) else { return false }
        Attachment.record(image, named: name, as: .png, sourceLocation: sourceLocation)
        return true
    }
#endif
