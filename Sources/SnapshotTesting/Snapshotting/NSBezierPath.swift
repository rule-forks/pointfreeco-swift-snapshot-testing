#if os(macOS)
    public import AppKit
    import Cocoa

    extension Snapshotting where Value == NSBezierPath, Format == NSImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(precision: Float = 1, perceptualPrecision: Float = 1) -> Snapshotting {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision
            ).pullback { path in
                let bounds = path.bounds
                let transform = AffineTransform(translationByX: -bounds.origin.x, byY: -bounds.origin.y)
                path.transform(using: transform)

                let image = NSImage(size: path.bounds.size)
                image.lockFocus()
                path.fill()
                image.unlockFocus()
                return image
            }
        }
    }

    extension Snapshotting where Value == NSBezierPath, Format == String {
        @available(macOS 11.0, *)
        @available(iOS 11.0, *)
        public static var elementsDescription: Snapshotting {
            return .elementsDescription(numberFormatter: defaultNumberFormatter)
        }

        @available(macOS 11.0, *)
        @available(iOS 11.0, *)
        public static func elementsDescription(numberFormatter: NumberFormatter) -> Snapshotting {
            let namesByType: [NSBezierPath.ElementType: String] = [
                .moveTo: "MoveTo",
                .lineTo: "LineTo",
                .cubicCurveTo: "CurveTo",
                .closePath: "Close",
            ]

            let numberOfPointsByType: [NSBezierPath.ElementType: Int] = [
                .moveTo: 1,
                .lineTo: 1,
                .cubicCurveTo: 3,
                .closePath: 0,
            ]

            return SimplySnapshotting.lines.pullback { path in
                var string: String = ""

                var elementPoints = [CGPoint](repeating: .zero, count: 3)
                for elementIndex in 0..<path.elementCount {
                    let elementType = unsafe path.element(at: elementIndex, associatedPoints: &elementPoints)
                    let name = namesByType[elementType] ?? "Unknown"

                    if elementType == .moveTo && !string.isEmpty {
                        string += "\n"
                    }

                    string += name

                    if let numberOfPoints = numberOfPointsByType[elementType] {
                        let points = elementPoints[0..<numberOfPoints]
                        string +=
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
