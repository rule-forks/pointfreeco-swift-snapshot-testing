import Testing

@testable import SnapshotTesting

@Suite
struct `Number signs` {
    @Test
    func `a run past the character count in UTF-16 is counted`() {
        #expect("🇳🇱🇳🇱##".numberOfNumberSignsNeeded() == 2)
    }
}
