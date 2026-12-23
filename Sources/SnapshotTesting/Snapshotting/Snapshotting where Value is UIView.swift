#if os(iOS) || os(tvOS)
    public import UIKit

    extension Snapshotting where Value == UIView, Format == UIImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            drawHierarchyInKeyWindow: Bool = false,
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            size: CGSize? = nil,
            traits: UITraitCollection = .init()
        )
            -> Snapshotting
        {

            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision,
                scale: traits.displayScale
            ).asyncPullback { view in
                snapshotView(
                    config: .init(safeArea: .zero, size: size ?? view.frame.size, traits: .init()),
                    drawHierarchyInKeyWindow: drawHierarchyInKeyWindow,
                    traits: traits,
                    view: view,
                    viewController: .init()
                )
            }
        }
    }

    extension Snapshotting where Value == UIView, Format == String {
        public static var recursiveDescription: Snapshotting {
            return Snapshotting.recursiveDescription()
        }

        public static func recursiveDescription(
            size: CGSize? = nil,
            traits: UITraitCollection = .init()
        )
            -> Snapshotting<UIView, String>
        {
            return SimplySnapshotting.lines.pullback { view in
                let dispose = prepareView(
                    config: .init(safeArea: .zero, size: size ?? view.frame.size, traits: traits),
                    drawHierarchyInKeyWindow: false,
                    traits: .init(),
                    view: view,
                    viewController: .init()
                )
                defer { dispose() }
                let description = unsafe view.perform(Selector(("recursiveDescription"))).retain().takeUnretainedValue()
                guard let description = description as? String else {
                    preconditionFailure("The description selector gave no string.")
                }
                return purgePointers(description)
            }
        }
    }
#endif
