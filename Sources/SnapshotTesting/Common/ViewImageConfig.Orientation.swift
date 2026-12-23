#if os(iOS) || os(macOS) || os(tvOS)
    #if os(iOS) || os(tvOS)

        extension ViewImageConfig {
            public enum Orientation {
                case landscape
                case portrait
            }
        }
    #endif
#endif
