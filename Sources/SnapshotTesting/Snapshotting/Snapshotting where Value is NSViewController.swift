#if os(macOS)
    public import AppKit
    import Cocoa

    extension Snapshotting where Value == NSViewController, Format == NSImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            size: CGSize? = nil
        ) -> Snapshotting {
            return Snapshotting<NSView, NSImage>.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision,
                size: size
            ).pullback { $0.view }
        }
    }

    extension Snapshotting where Value == NSViewController, Format == String {
        public static var recursiveDescription: Snapshotting {
            return Snapshotting<NSView, String>.recursiveDescription.pullback { $0.view }
        }
    }
#endif
