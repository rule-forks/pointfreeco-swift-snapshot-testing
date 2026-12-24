#if os(iOS) || os(tvOS)
    package import UIKit

    package func apply(
        _ traits: UITraitCollection,
        to child: UIViewController,
        in parent: UIViewController
    ) {
        parent.setOverrideTraitCollection(traits, forChild: child)
    }
#endif
