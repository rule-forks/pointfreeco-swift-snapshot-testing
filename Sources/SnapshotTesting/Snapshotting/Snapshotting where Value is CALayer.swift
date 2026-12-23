#if os(macOS)
    public import AppKit
    import Cocoa
    public import QuartzCore

    extension Snapshotting where Value == CALayer, Format == NSImage {
        public static var image: Snapshotting {
            return .image(precision: 1)
        }

        public static func image(precision: Float, perceptualPrecision: Float = 1) -> Snapshotting {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision
            ).pullback { layer in
                let image = NSImage(size: layer.bounds.size)
                image.lockFocus()
                guard let context = NSGraphicsContext.current?.cgContext else {
                    preconditionFailure("No graphics context after lockFocus.")
                }
                layer.setNeedsLayout()
                layer.layoutIfNeeded()
                layer.render(in: context)
                image.unlockFocus()
                return image
            }
        }
    }
#elseif os(iOS) || os(tvOS)
    public import UIKit

    extension Snapshotting where Value == CALayer, Format == UIImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            traits: UITraitCollection = .init()
        )
            -> Snapshotting
        {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision,
                scale: traits.displayScale
            ).pullback { layer in
                renderer(bounds: layer.bounds, for: traits).image { ctx in
                    layer.setNeedsLayout()
                    layer.layoutIfNeeded()
                    layer.render(in: ctx.cgContext)
                }
            }
        }
    }
#endif
