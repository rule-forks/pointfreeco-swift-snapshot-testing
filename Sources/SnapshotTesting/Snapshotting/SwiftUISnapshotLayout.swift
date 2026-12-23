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
                    var config = config

                    let controller: UIViewController

                    if config.size != nil {
                        controller = UIHostingController(
                            rootView: view
                        )
                    } else {
                        let hostingController = UIHostingController(rootView: view)

                        if config.safeArea == .zero {
                            if #available(iOS 16.4, tvOS 16.4, *) {
                                hostingController.safeAreaRegions = []
                            } else {
                                hostingController._disableSafeArea = true
                            }
                        }

                        let maxSize = CGSize.zero
                        config.size = hostingController.sizeThatFits(in: maxSize)

                        controller = hostingController
                    }

                    return snapshotView(
                        config: config,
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
