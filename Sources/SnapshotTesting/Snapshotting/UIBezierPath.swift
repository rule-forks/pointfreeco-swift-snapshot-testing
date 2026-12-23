#if os(iOS) || os(tvOS)
    public import UIKit

    extension Snapshotting where Value == UIBezierPath, Format == UIImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            scale: CGFloat = 1
        ) -> Snapshotting {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision,
                scale: scale
            ).pullback { path in
                let bounds = path.bounds
                let format: UIGraphicsImageRendererFormat =
                    if #available(iOS 11.0, tvOS 11.0, *) {
                        UIGraphicsImageRendererFormat.preferred()
                    } else {
                        UIGraphicsImageRendererFormat.default()
                    }
                format.scale = scale
                return UIGraphicsImageRenderer(bounds: bounds, format: format).image { _ in
                    path.fill()
                }
            }
        }
    }

    @available(iOS 11.0, tvOS 11.0, *)
    extension Snapshotting where Value == UIBezierPath, Format == String {
        public static var elementsDescription: Snapshotting {
            Snapshotting<CGPath, String>.elementsDescription.pullback { path in path.cgPath }
        }

        public static func elementsDescription(numberFormatter: NumberFormatter) -> Snapshotting {
            Snapshotting<CGPath, String>.elementsDescription(
                numberFormatter: numberFormatter
            ).pullback { path in path.cgPath }
        }
    }
#endif
