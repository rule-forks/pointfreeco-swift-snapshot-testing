import Foundation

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
