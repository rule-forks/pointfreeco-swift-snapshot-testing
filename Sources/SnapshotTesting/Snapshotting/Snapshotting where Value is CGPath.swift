#if os(macOS)
    public import AppKit
    import Cocoa
    public import CoreGraphics

    extension Snapshotting where Value == CGPath, Format == NSImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            drawingMode: CGPathDrawingMode = .eoFill
        ) -> Snapshotting {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision
            ).pullback { path in
                let bounds = path.boundingBoxOfPath
                var transform = CGAffineTransform(translationX: -bounds.origin.x, y: -bounds.origin.y)
                guard let path = unsafe path.copy(using: &transform) else {
                    preconditionFailure("The path could not be transformed.")
                }

                let image = NSImage(size: bounds.size)
                image.lockFocus()
                guard let context = NSGraphicsContext.current?.cgContext else {
                    preconditionFailure("No graphics context after lockFocus.")
                }

                context.addPath(path)
                context.drawPath(using: drawingMode)
                image.unlockFocus()
                return image
            }
        }
    }
#elseif os(iOS) || os(tvOS)
    public import UIKit

    extension Snapshotting where Value == CGPath, Format == UIImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            scale: CGFloat = 1,
            drawingMode: CGPathDrawingMode = .eoFill
        ) -> Snapshotting {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision,
                scale: scale
            ).pullback { path in
                let bounds = path.boundingBoxOfPath
                let format: UIGraphicsImageRendererFormat =
                    if #available(iOS 11.0, tvOS 11.0, *) {
                        UIGraphicsImageRendererFormat.preferred()
                    } else {
                        UIGraphicsImageRendererFormat.default()
                    }
                format.scale = scale
                return UIGraphicsImageRenderer(bounds: bounds, format: format).image { ctx in
                    let cgContext = ctx.cgContext
                    cgContext.addPath(path)
                    cgContext.drawPath(using: drawingMode)
                }
            }
        }
    }
#endif

#if os(macOS) || os(iOS) || os(tvOS)
    @available(iOS 11.0, OSX 10.13, tvOS 11.0, *)
    extension Snapshotting where Value == CGPath, Format == String {
        public static var elementsDescription: Snapshotting {
            .elementsDescription(numberFormatter: defaultNumberFormatter)
        }

        public static func elementsDescription(numberFormatter: NumberFormatter) -> Snapshotting {
            let namesByType: [CGPathElementType: String] = [
                .moveToPoint: "MoveTo",
                .addLineToPoint: "LineTo",
                .addQuadCurveToPoint: "QuadCurveTo",
                .addCurveToPoint: "CurveTo",
                .closeSubpath: "Close",
            ]

            let numberOfPointsByType: [CGPathElementType: Int] = [
                .moveToPoint: 1,
                .addLineToPoint: 1,
                .addQuadCurveToPoint: 2,
                .addCurveToPoint: 3,
                .closeSubpath: 0,
            ]

            return SimplySnapshotting.lines.pullback { path in
                var string: String = ""

                unsafe path.applyWithBlock { elementPointer in
                    let element = unsafe elementPointer.pointee
                    let name = unsafe namesByType[element.type] ?? "Unknown"

                    if unsafe element.type == .moveToPoint && !string.isEmpty {
                        string += "\n"
                    }

                    string += name

                    if let numberOfPoints = unsafe numberOfPointsByType[element.type] {
                        let points = unsafe UnsafeBufferPointer(start: element.points, count: numberOfPoints)
                        unsafe string +=
                            " "
                            + points.map { point in
                                let x = numberFormatter.string(from: point.x as NSNumber) ?? "\(point.x)"
                                let y = numberFormatter.string(from: point.y as NSNumber) ?? "\(point.y)"
                                return "(\(x), \(y))"
                            }.joined(separator: " ")
                    }

                    string += "\n"
                }

                return string
            }
        }
    }

    private let defaultNumberFormatter: NumberFormatter = {
        let numberFormatter = NumberFormatter()
        numberFormatter.decimalSeparator = "."
        numberFormatter.minimumFractionDigits = 1
        numberFormatter.maximumFractionDigits = 3
        return numberFormatter
    }()
#endif
