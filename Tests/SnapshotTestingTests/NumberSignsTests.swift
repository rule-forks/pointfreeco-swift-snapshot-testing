import Testing

@testable import SnapshotTesting

@Suite
struct `Number signs` {
    @Test
    func `a run past the character count in UTF-16 is counted`() {
        #expect(####"🇳🇱🇳🇱"##"####.numberOfNumberSignsNeeded() == 3)
    }

    @Test
    func `a closing delimiter needs one more number sign than it has`() {
        #expect(####""""#"####.numberOfNumberSignsNeeded() == 2)
    }
}
