#if os(iOS) || os(macOS) || os(tvOS)
    #if os(iOS) || os(tvOS)

        extension ViewImageConfig.TabletOrientation {
            public enum LandscapeSplits {
                case oneThird
                case oneHalf
                case twoThirds
                case full
            }
        }
    #endif
#endif
