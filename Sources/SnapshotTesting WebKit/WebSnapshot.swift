#if os(iOS) || os(macOS)
    package import WebKit

    @MainActor
    package struct WebSnapshot {
        private let view: WKWebView

        package init?(_ view: AnyObject) {
            guard let view = view as? WKWebView else { return nil }
            self.view = view
        }
    }

    extension WebSnapshot {
        #if os(macOS)
            package typealias Image = NSImage
        #elseif os(iOS)
            package typealias Image = UIImage
        #endif

        package func take(
            within place: @escaping (() -> Void) -> Void,
            then callback: @escaping (Image) -> Void
        ) {
            let view = self.view
            let work = {
                place {
                    guard view.frame.width != 0, view.frame.height != 0 else {
                        callback(Image())
                        return
                    }
                    let configuration = WKSnapshotConfiguration()
                    configuration.afterScreenUpdates = false
                    view.takeSnapshot(with: configuration) { image, _ in
                        guard let image else { preconditionFailure("The web view gave no snapshot.") }
                        callback(image)
                    }
                }
            }

            if view.isLoading {
                var subscription: NSKeyValueObservation?
                subscription = view.observe(\.isLoading, options: [.initial, .new]) { _, change in
                    subscription?.invalidate()
                    subscription = nil
                    if change.newValue == false {
                        work()
                    }
                }
            } else {
                work()
            }
        }
    }
#endif
