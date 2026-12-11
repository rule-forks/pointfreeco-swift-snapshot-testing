#if os(macOS)
    import Cocoa
    typealias Image = NSImage
    typealias ImageView = NSImageView
    typealias View = NSView
#elseif os(iOS) || os(tvOS)
    public import UIKit
    typealias Image = UIImage
    typealias ImageView = UIImageView
    typealias View = UIView
#elseif os(watchOS)
    public import UIKit
    typealias Image = UIImage
#endif
