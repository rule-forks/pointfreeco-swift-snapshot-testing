#if os(iOS) || os(tvOS)
    import UIKit
    typealias Image = UIImage
    typealias ImageView = UIImageView
    typealias View = UIView
#elseif os(watchOS)
    import UIKit
    typealias Image = UIImage
#endif
