extension String {

    func hasEscapedSpecialCharactersLiteral() -> Bool {
        let multilineLiteralAndNumberSign = ##"""
            """#
            """##
        let literals = [
            #"\0"#, #"\\"#, #"\t"#, #"\n"#, #"\r"#, #"\""#, #"\'"#, multilineLiteralAndNumberSign,
        ]
        let searched = String(decoding: utf16.prefix(count), as: UTF16.self)
        return searched.contains(/\\u\{[a-fA-f0-9]{1,8}\}/)
            || literals.contains { searched.contains($0) }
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
