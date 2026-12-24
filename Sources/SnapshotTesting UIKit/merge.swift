#if os(iOS) || os(tvOS)
    package import UIKit

    package func merge(_ collections: [UITraitCollection]) -> UITraitCollection {
        UITraitCollection(traitsFrom: collections)
    }
#endif
