#if os(iOS) || os(tvOS)
    package import UIKit

    package func makeWindow(
        size: CGSize,
        safeArea: UIEdgeInsets,
        for viewController: UIViewController
    ) -> UIWindow {
        Window(size: size, safeArea: safeArea, viewController: viewController)
    }

    private final class Window: UIWindow {
        private var safeArea: UIEdgeInsets

        init(size: CGSize, safeArea: UIEdgeInsets, viewController: UIViewController) {
            self.safeArea = safeArea
            super.init(frame: .init(origin: .zero, size: size))

            if viewController is UINavigationController {
                self.frame.size.height -= self.safeArea.top
                self.safeArea.top = 0
            } else if let viewController = viewController as? UITabBarController {
                self.frame.size.height -= self.safeArea.bottom
                self.safeArea.bottom = 0
                if unsafe viewController.selectedViewController is UINavigationController {
                    self.frame.size.height -= self.safeArea.top
                    self.safeArea.top = 0
                }
            }
            self.isHidden = false
        }

        @available(*, unavailable)
        required init?(coder aDecoder: NSCoder) {
            fatalError("init(coder:) has not been implemented")
        }

        override var safeAreaInsets: UIEdgeInsets {
            #if os(iOS)
                let removeTopInset =
                    self.safeArea == .init(top: 20, left: 0, bottom: 0, right: 0)
                    && self.rootViewController?.prefersStatusBarHidden ?? false
                if removeTopInset { return .zero }
            #endif
            return self.safeArea
        }
    }
#endif
