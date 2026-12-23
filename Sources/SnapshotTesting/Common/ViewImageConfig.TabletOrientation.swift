#if os(iOS) || os(macOS) || os(tvOS)
    #if os(iOS) || os(tvOS)

        extension ViewImageConfig {
            public enum TabletOrientation {
                case landscape(splitView: LandscapeSplits)
                case portrait(splitView: PortraitSplits)
            }
        }
    #endif
#endif
