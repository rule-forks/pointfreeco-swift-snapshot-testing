import Foundation

extension Snapshotting where Value == String, Format == String {
    public static var lines: Snapshotting {
        Snapshotting(pathExtension: "txt", diffing: .lines)
    }
}

extension Diffing where Value == String {
    public static var lines: Diffing<String> {
        Diffing.diff(
            toData: { Data($0.utf8) },
            fromData: { String(decoding: $0, as: UTF8.self) },
            diffV2: { old, new in
                guard old != new else { return nil }
                let hunks = chunk(
                    diff: SnapshotTesting.diff(
                        old.split(separator: "\n", omittingEmptySubsequences: false).map(String.init),
                        new.split(separator: "\n", omittingEmptySubsequences: false).map(String.init)
                    )
                )
                let failure =
                    hunks
                    .flatMap { [$0.patchMark] + $0.lines }
                    .joined(separator: "\n")
                let attachment = DiffAttachment.data(Data(failure.utf8), name: "difference.patch")
                return (failure, [attachment])
            }
        )
    }
}

extension String {

    func hasEscapedSpecialCharactersLiteral() -> Bool {
        let multilineLiteralAndNumberSign = ##"""
            """#
            """##
        let patterns: [(String, NSRegularExpression.Options)] = [
            (#"\\u\{[a-fA-f0-9]{1,8}\}"#, []),
            (#"\0"#, .ignoreMetacharacters),
            (#"\\"#, .ignoreMetacharacters),
            (#"\t"#, .ignoreMetacharacters),
            (#"\n"#, .ignoreMetacharacters),
            (#"\r"#, .ignoreMetacharacters),
            (#"\""#, .ignoreMetacharacters),
            (#"\'"#, .ignoreMetacharacters),
            (multilineLiteralAndNumberSign, .ignoreMetacharacters),
        ]
        return patterns.contains { pattern, options in
            do {
                let expression = try NSRegularExpression(pattern: pattern, options: options)
                let range = NSRange(location: 0, length: self.count)
                return expression.firstMatch(in: self, options: .init(), range: range) != nil
            } catch {
                return false
            }
        }
    }

    func numberOfNumberSignsNeeded() -> Int {
        let segments: [Substring.UnicodeScalarView] = unicodeScalars.split(
            separator: "\"",
            omittingEmptySubsequences: false
        )
        return segments.dropFirst()
            .map { 1 + $0.prefix(while: { $0 == "#" }).count }
            .max() ?? 1
    }
}
