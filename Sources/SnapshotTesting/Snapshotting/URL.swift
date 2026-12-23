#if !os(WASI)
    import Foundation

    extension URL {
        func sortingQueryItems() -> URL? {
            var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
            let sortedQueryItems = components?.queryItems?.sorted { $0.name < $1.name }
            components?.queryItems = sortedQueryItems

            return components?.url
        }
    }
#endif
