#if os(iOS) || os(tvOS)
    public import UIKit

    extension Snapshotting where Value == UIViewController, Format == UIImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            on config: ViewImageConfig,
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
            ).asyncPullback { viewController in
                snapshotView(
                    config: size.map { .init(safeArea: config.safeArea, size: $0, traits: config.traits) }
                        ?? config,
                    drawHierarchyInKeyWindow: drawHierarchyInKeyWindow,
                    traits: traits,
                    view: viewController.view,
                    viewController: viewController
                )
            }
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
            ).asyncPullback { viewController in
                snapshotView(
                    config: .init(safeArea: .zero, size: size, traits: traits),
                    drawHierarchyInKeyWindow: drawHierarchyInKeyWindow,
                    traits: traits,
                    view: viewController.view,
                    viewController: viewController
                )
            }
        }
    }

    extension Snapshotting where Value == UIViewController, Format == String {
        public static var hierarchy: Snapshotting {
            return Snapshotting<String, String>.lines.pullback { viewController in
                let dispose = prepareView(
                    config: .init(),
                    drawHierarchyInKeyWindow: false,
                    traits: .init(),
                    view: viewController.view,
                    viewController: viewController
                )
                defer { dispose() }
                let description = unsafe viewController.perform(Selector(("_printHierarchy"))).retain().takeUnretainedValue()
                guard let description = description as? String else {
                    preconditionFailure("The description selector gave no string.")
                }
                return purgePointers(description)
            }
        }

        public static var recursiveDescription: Snapshotting {
            return Snapshotting.recursiveDescription()
        }

        public static func recursiveDescription(
            on config: ViewImageConfig = .init(),
            size: CGSize? = nil,
            traits: UITraitCollection = .init()
        )
            -> Snapshotting<UIViewController, String>
        {
            return SimplySnapshotting.lines.pullback { viewController in
                let dispose = prepareView(
                    config: .init(
                        safeArea: config.safeArea,
                        size: size ?? config.size,
                        traits: config.traits
                    ),
                    drawHierarchyInKeyWindow: false,
                    traits: traits,
                    view: viewController.view,
                    viewController: viewController
                )
                defer { dispose() }
                let description = unsafe viewController.view.perform(Selector(("recursiveDescription"))).retain().takeUnretainedValue()
                guard let description = description as? String else {
                    preconditionFailure("The description selector gave no string.")
                }
                return purgePointers(description)
            }
        }
    }
#endif
