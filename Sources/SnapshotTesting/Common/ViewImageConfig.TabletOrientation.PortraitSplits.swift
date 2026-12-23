#if os(iOS) || os(macOS) || os(tvOS)
    #if os(iOS) || os(tvOS)

        extension ViewImageConfig.TabletOrientation {
            public enum PortraitSplits {
                case oneThird
                case twoThirds
                case full
            }
        }
    #endif
#endif
