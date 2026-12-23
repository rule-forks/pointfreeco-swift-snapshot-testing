#if os(iOS) || os(tvOS)
    public import UIKit
    typealias Image = UIImage
    typealias ImageView = UIImageView
    typealias View = UIView
#elseif os(watchOS)
    public import UIKit
    typealias Image = UIImage
#endif
