#if os(macOS)
    public import AppKit
    import Cocoa

    extension Snapshotting where Value == NSView, Format == NSImage {
        public static var image: Snapshotting {
            return .image()
        }

        public static func image(
            precision: Float = 1,
            perceptualPrecision: Float = 1,
            size: CGSize? = nil
        ) -> Snapshotting {
            return SimplySnapshotting.image(
                precision: precision,
                perceptualPrecision: perceptualPrecision
            ).asyncPullback { view in
                let initialSize = view.frame.size
                if let size { view.frame.size = size }
                guard view.frame.width > 0, view.frame.height > 0 else {
                    viewNotRenderable(size: view.frame.size)
                }
                return view.snapshot
                    ?? Async { callback in
                        addImagesForRenderedViews(view).sequence().run { views in
                            guard let bitmapRep = view.bitmapImageRepForCachingDisplay(in: view.bounds) else {
                                preconditionFailure("The view gave no bitmap to cache its display in.")
                            }
                            view.cacheDisplay(in: view.bounds, to: bitmapRep)
                            let image = NSImage(size: view.bounds.size)
                            image.addRepresentation(bitmapRep)
                            callback(image)
                            views.forEach { $0.removeFromSuperview() }
                            view.frame.size = initialSize
                        }
                    }
            }
        }
    }

    extension Snapshotting where Value == NSView, Format == String {
        public static var recursiveDescription: Snapshotting<NSView, String> {
            return SimplySnapshotting.lines.pullback { view in
                let description = unsafe view.perform(Selector(("_subtreeDescription"))).retain().takeUnretainedValue()
                guard let description = description as? String else {
                    preconditionFailure("The description selector gave no string.")
                }
                return purgePointers(description)
            }
        }
    }

    private func viewNotRenderable(
        size: CGSize,
        file: StaticString = #file,
        line: UInt = #line
    ) -> Never {
        fatalError("View not renderable to image at size \(size)", file: file, line: line)
    }
#endif
