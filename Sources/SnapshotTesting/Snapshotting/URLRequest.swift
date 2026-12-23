#if os(WASI)
#elseif canImport(FoundationNetworking)
    import Foundation
    public import FoundationNetworking
#else
    public import Foundation
#endif

#if !os(WASI)
    extension Snapshotting where Value == URLRequest, Format == String {
        public static var raw: Snapshotting { Snapshotting.raw(pretty: false) }

        public static func raw(pretty: Bool) -> Snapshotting {
            return SimplySnapshotting.lines.pullback { (request: URLRequest) in
                let method =
                    "\(request.httpMethod ?? "GET") \(request.url?.sortingQueryItems()?.absoluteString ?? "(null)")"

                let headers = (request.allHTTPHeaderFields ?? [:])
                    .map { key, value in "\(key): \(value)" }
                    .sorted()

                let body: [String]
                do {
                    guard pretty, #available(iOS 11.0, macOS 10.13, tvOS 11.0, watchOS 4.0, *) else {
                        throw NSError(domain: "co.pointfree.Never", code: 1, userInfo: nil)
                    }
                    body =
                        try request.httpBody
                        .map { try JSONSerialization.jsonObject(with: $0, options: []) }
                        .map {
                            try JSONSerialization.data(
                                withJSONObject: $0,
                                options: [.prettyPrinted, .sortedKeys]
                            )
                        }
                        .map { ["\n\(String(decoding: $0, as: UTF8.self))"] }
                        ?? []
                } catch {
                    body =
                        request.httpBody
                        .map { ["\n\(String(decoding: $0, as: UTF8.self))"] }
                        ?? []
                }

                return ([method] + headers + body).joined(separator: "\n")
            }
        }

        public static var curl: Snapshotting {
            SimplySnapshotting.lines.pullback { (request: URLRequest) in

                var components = ["curl"]

                let httpMethod = request.httpMethod ?? "GET"
                switch httpMethod {
                case "GET": break
                case "HEAD": components.append("--head")
                default: components.append("--request \(httpMethod)")
                }

                if let headers = request.allHTTPHeaderFields {
                    for (field, value) in headers.sorted(by: { $0.key < $1.key }) where field != "Cookie" {
                        let escapedValue = value.replacingOccurrences(of: "\"", with: "\\\"")
                        components.append("--header \"\(field): \(escapedValue)\"")
                    }
                }

                if let httpBodyData = request.httpBody,
                    let httpBody = String(data: httpBodyData, encoding: .utf8)
                {
                    var escapedBody = httpBody.replacingOccurrences(of: "\\\"", with: "\\\\\"")
                    escapedBody = escapedBody.replacingOccurrences(of: "\"", with: "\\\"")

                    components.append("--data \"\(escapedBody)\"")
                }

                if let cookie = request.allHTTPHeaderFields?["Cookie"] {
                    let escapedValue = cookie.replacingOccurrences(of: "\"", with: "\\\"")
                    components.append("--cookie \"\(escapedValue)\"")
                }

                guard let url = request.url?.sortingQueryItems() else {
                    preconditionFailure("The request has no URL.")
                }
                components.append("\"\(url.absoluteString)\"")

                return components.joined(separator: " \\\n\t")
            }
        }
    }

    extension URL {
        fileprivate func sortingQueryItems() -> URL? {
            var components = URLComponents(url: self, resolvingAgainstBaseURL: false)
            let sortedQueryItems = components?.queryItems?.sorted { $0.name < $1.name }
            components?.queryItems = sortedQueryItems

            return components?.url
        }
    }
#endif
