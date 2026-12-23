import Foundation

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
