internal import Product_Macro

@Memberwise
struct Hunk {
    @Default(0) let fstIdx: Int
    @Default(0) let fstLen: Int
    @Default(0) let sndIdx: Int
    @Default(0) let sndLen: Int
    @Default([]) let lines: [String]

    init(idx: Int = 0, len: Int = 0, lines: [String] = []) {
        self.init(fstIdx: idx, fstLen: len, sndIdx: idx, sndLen: len, lines: lines)
    }
}

extension Hunk {

    var patchMark: String {
        let fstMark = "\(minus)\(fstIdx + 1),\(fstLen)"
        let sndMark = "\(plus)\(sndIdx + 1),\(sndLen)"
        return "@@ \(fstMark) \(sndMark) @@"
    }

    static func + (lhs: Hunk, rhs: Hunk) -> Hunk {
        return Hunk(
            fstIdx: lhs.fstIdx + rhs.fstIdx,
            fstLen: lhs.fstLen + rhs.fstLen,
            sndIdx: lhs.sndIdx + rhs.sndIdx,
            sndLen: lhs.sndLen + rhs.sndLen,
            lines: lhs.lines + rhs.lines
        )
    }
}
