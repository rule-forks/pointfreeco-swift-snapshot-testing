#if canImport(SwiftUI)
    public import Foundation
    #if os(iOS) || os(tvOS)
        public import SwiftUI
    #endif

    public enum SwiftUISnapshotLayout {
        #if os(iOS) || os(tvOS)
            case device(config: ViewImageConfig)
        #endif
        case fixed(width: CGFloat, height: CGFloat)
        case sizeThatFits
    }

    #if os(iOS) || os(tvOS)
        @available(iOS 13.0, tvOS 13.0, *)
        extension Snapshotting where Value: SwiftUI.View, Format == UIImage {

            public static var image: Snapshotting {
                return .image()
            }

            public static func image(
                drawHierarchyInKeyWindow: Bool = false,
                precision: Float = 1,
                perceptualPrecision: Float = 1,
                layout: SwiftUISnapshotLayout = .sizeThatFits,
                traits: UITraitCollection = .init()
            )
                -> Snapshotting
            {
                let config: ViewImageConfig

                switch layout {
                #if os(iOS) || os(tvOS)
                    case .device(config: let deviceConfig):
                        config = deviceConfig
                #endif

                case .sizeThatFits:
                    config = .init(safeArea: .zero, size: nil, traits: traits)

                case .fixed(let width, let height):
                    let size = CGSize(width: width, height: height)
                    config = .init(safeArea: .zero, size: size, traits: traits)
                }

                return SimplySnapshotting.image(
                    precision: precision,
                    perceptualPrecision: perceptualPrecision,
                    scale: traits.displayScale
                ).asyncPullback { view in
                    // SAFETY: SwiftUI hosts views on the main thread only, and assumeIsolated runs its block before it
                    // returns, so nothing else touches the view while the block hosts it.
                    nonisolated(unsafe) let rootView = view

                    // swift-linter:disable:next isolation assumption
                    // REASON: the strategy renders a SwiftUI view, which is already only valid on the main thread.
                    let (controller, sized) = MainActor.assumeIsolated { () -> (UIViewController, ViewImageConfig) in
                        let controller = unsafe UIHostingController(rootView: rootView)
                        guard config.size == nil else { return (controller, config) }

                        if config.safeArea == .zero { controller.safeAreaRegions = [] }
                        var sized = config
                        sized.size = controller.sizeThatFits(in: .zero)
                        return (controller, sized)
                    }

                    return snapshotView(
                        config: sized,
                        drawHierarchyInKeyWindow: drawHierarchyInKeyWindow,
                        traits: traits,
                        view: controller.view,
                        viewController: controller
                    )
                }
            }
        }
    #endif
#endif
