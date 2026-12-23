#if os(iOS) || os(macOS) || os(tvOS)
    public import SpriteKit
    #if os(iOS) || os(tvOS)
        public import UIKit
    #endif

    #if os(macOS)
        extension Snapshotting where Value == SKScene, Format == NSImage {
            public static func image(
                precision: Float = 1,
                perceptualPrecision: Float = 1,
                size: CGSize
            )
                -> Snapshotting
            {
                return .skScene(precision: precision, perceptualPrecision: perceptualPrecision, size: size)
            }
        }
    #elseif os(iOS) || os(tvOS)
        extension Snapshotting where Value == SKScene, Format == UIImage {
            public static func image(
                precision: Float = 1,
                perceptualPrecision: Float = 1,
                size: CGSize
            )
                -> Snapshotting
            {
                return .skScene(precision: precision, perceptualPrecision: perceptualPrecision, size: size)
            }
        }
    #endif

    extension Snapshotting where Value == SKScene, Format == Image {
        fileprivate static func skScene(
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
                let view = SKView(frame: .init(x: 0, y: 0, width: size.width, height: size.height))
                view.presentScene(scene)
                return view
            }
        }
    }

    @MainActor
    func spriteKitImage(of view: View) -> (() -> Image)? {
        guard let view = view as? SKView else { return nil }
        return {
            guard let scene = view.scene, let texture = view.texture(from: scene) else {
                preconditionFailure("The SKView has no scene to render.")
            }
            #if os(macOS)
                return Image(cgImage: texture.cgImage(), size: view.bounds.size)
            #elseif os(iOS) || os(tvOS)
                return Image(cgImage: texture.cgImage())
            #endif
        }
    }
#endif
