#if os(iOS) || os(macOS) || os(tvOS)
    public import SceneKit
    #if os(iOS) || os(tvOS)
        public import UIKit
    #endif

    #if os(macOS)
        extension Snapshotting where Value == SCNScene, Format == NSImage {
            public static func image(
                precision: Float = 1,
                perceptualPrecision: Float = 1,
                size: CGSize
            )
                -> Snapshotting
            {
                return .scnScene(precision: precision, perceptualPrecision: perceptualPrecision, size: size)
            }
        }
    #elseif os(iOS) || os(tvOS)
        extension Snapshotting where Value == SCNScene, Format == UIImage {
            public static func image(
                precision: Float = 1,
                perceptualPrecision: Float = 1,
                size: CGSize
            )
                -> Snapshotting
            {
                return .scnScene(precision: precision, perceptualPrecision: perceptualPrecision, size: size)
            }
        }
    #endif

    extension Snapshotting where Value == SCNScene, Format == Image {
        fileprivate static func scnScene(
            precision: Float,
            perceptualPrecision: Float,
            size: CGSize
        )
            -> Snapshotting
        {
            return Snapshotting<View, Image>.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision
            ).pullback { scene in
                let view = SCNView(frame: .init(x: 0, y: 0, width: size.width, height: size.height))
                view.scene = scene
                return view
            }
        }
    }

    @MainActor
    func sceneKitImage(of view: View) -> (() -> Image)? {
        guard let view = view as? SCNView else { return nil }
        return { view.snapshot() }
    }
#endif
