# pointfreeco-swift-snapshot-testing

The API of Point-Free's [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing) 1.19.7, over rule.codes. This package and the rule.codes packages it links are under AGPL 3.0 only (`LICENSE.md`); a commercial licence is sold at https://rule.codes.

Code that is written against Point-Free's library builds against this one by changing the package it names. The modules are still `SnapshotTesting`, `InlineSnapshotTesting` and `SnapshotTestingCustomDump`, and Point-Free's own tests pass against it.

| Point-Free's name | What gives it here |
|---|---|
| `SnapshotTestingCustomDump`: the `customDump` strategy | `customDump` of [pointfreeco-swift-custom-dump](https://github.com/rule-forks/pointfreeco-swift-custom-dump) |
| `Snapshotting`, `Diffing`, `Async`, `assertSnapshot`, `verifySnapshot`, `withSnapshotTesting`, the `.snapshots` trait, the strategies for Apple's types, the `__Snapshots__` layout | Point-Free's code. rule.codes' [test](https://github.com/rule-codes/test) has `Test.Snapshot.Strategy` and `Test.Snapshot.Diffing` of the same shape, but they need a `Sendable` format and `Sendable` closures, while Point-Free's are mutable and not `Sendable`, and Point-Free's diff carries attachments |
| `InlineSnapshotTesting`: `assertInlineSnapshot` and the rewriting of the test file | Point-Free's code, over [swift-syntax](https://github.com/swiftlang/swift-syntax) |

```swift
.package(url: "https://github.com/rule-forks/pointfreeco-swift-snapshot-testing", branch: "main")

.product(name: "SnapshotTesting", package: "pointfreeco-swift-snapshot-testing")
```

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for macOS, iOS, tvOS, watchOS and visionOS 27. On macOS 27, five of Point-Free's image tests (`testNSView`, `testPrecision`, `testWebView`, `testWebViewWithManipulatingNavigationDelegate` and the Swift Testing `testNSImage`) do not match their references, against Point-Free's 1.19.7 as against this fork: AppKit renders a few points differently from the macOS that recorded them.

No rule.codes package depends on this one.

## License

The names, documentation and the code marked above as Point-Free's are Point-Free's, under the MIT licence in `LICENSE`. This package's own code is under AGPL 3.0 only, in `LICENSE.md`.
