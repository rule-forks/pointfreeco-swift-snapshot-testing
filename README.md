# pointfreeco-swift-snapshot-testing

A fork of [pointfreeco/swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing) 1.19.7: its API over rule.codes' packages. Not affiliated with pointfreeco.

The original is the work of pointfreeco, under the MIT licence, and is available at the link above. Its code in this fork keeps that licence and its notice (`LICENSE-MIT`). rule.codes' own code is under the AGPL 3.0 only, so the package as a whole is under the AGPL 3.0 (`LICENSE`), or under the [commercial licence](https://rule.codes/licence), which is not on sale yet.

The API of Point-Free's [swift-snapshot-testing](https://github.com/pointfreeco/swift-snapshot-testing) 1.19.7, over rule.codes.

Code that is written against Point-Free's library builds against this one when its manifest changes the lines below. The modules are still `SnapshotTesting`, `InlineSnapshotTesting` and `SnapshotTestingCustomDump`, and Point-Free's own tests pass against it.

| Point-Free's name | What gives it here |
|---|---|
| `SnapshotTestingCustomDump`: the `customDump` strategy | `customDump` of [pointfreeco-swift-custom-dump](https://github.com/rule-forks/pointfreeco-swift-custom-dump) |
| `Snapshotting`, `Diffing`, `Async`, `assertSnapshot`, `verifySnapshot`, `withSnapshotTesting`, the `.snapshots` trait, the strategies for Apple's types, the `__Snapshots__` layout | Point-Free's code. rule.codes' [test](https://github.com/rule-codes/test) has `Test.Snapshot.Strategy` and `Test.Snapshot.Diffing` of the same shape, but they need a `Sendable` format and `Sendable` closures, while Point-Free's are mutable and not `Sendable`, and Point-Free's diff carries attachments |
| `InlineSnapshotTesting`: `assertInlineSnapshot` and the rewriting of the test file | Point-Free's code, over [swift-syntax](https://github.com/swiftlang/swift-syntax) |

```swift
// Point-Free's package
.package(url: "https://github.com/pointfreeco/swift-snapshot-testing", from: "1.19.7")
.product(name: "SnapshotTesting", package: "swift-snapshot-testing")

// This fork
.package(url: "https://github.com/rule-forks/pointfreeco-swift-snapshot-testing", branch: "main")
.product(name: "SnapshotTesting", package: "pointfreeco-swift-snapshot-testing")
```

On Apple platforms the manifest also declares at least version 27 for each platform it builds for, because this package does:

```swift
platforms: [.macOS("27.0"), .iOS("27.0")]
```

SwiftPM names a package by the last part of its URL, so the `package:` name changes in every product the manifest takes from it. Where another dependency still takes `https://github.com/pointfreeco/swift-snapshot-testing`, the root package also sets a mirror, and SwiftPM fetches this fork in its place. SwiftPM reads the address with `.git` at its end as another one, so write the address as the other dependency writes it: set the line that fits, or both:

```sh
swift package config set-mirror --original https://github.com/pointfreeco/swift-snapshot-testing --mirror https://github.com/rule-forks/pointfreeco-swift-snapshot-testing
swift package config set-mirror --original https://github.com/pointfreeco/swift-snapshot-testing.git --mirror https://github.com/rule-forks/pointfreeco-swift-snapshot-testing
```

A dependency that names a version of the upstream then takes this fork's `main` as well, because the root package names that branch. A scratch package whose tests use all three modules builds and passes on Linux with Point-Free's package and, after only these lines changed, with this fork (Swift 6.4.4, 23 December 2026). The mirror was proven on 14 December 2026: SwiftPM resolves one package graph with it.

On Apple platforms a mirror helps only where the package that takes the original declares version 27 too: SwiftPM refuses a package that depends on one with a higher minimum version than its own. Most libraries declare a lower one, and such a library needs a fork of its own before it can stand beside this one there. Linux has no such limit.

Name the branch `main`: there are no version tags until rule.codes' packages have theirs. It builds with Swift 6.4 for Linux, macOS, iOS, tvOS, watchOS and visionOS 27. On macOS it needs Xcode's Swift: the swift.org 6.4.4 toolchain does not compile it ([toolchain-issues#126](https://github.com/rule-codes/toolchain-issues/issues/126)). The references of its image tests `testNSView`, `testWebView`, `testWebViewWithManipulatingNavigationDelegate` and `testNSImage` are recorded on macOS 27, which draws a few points differently from the macOS that recorded Point-Free's. `testNSView` and `testPrecision` draw in the light appearance, whatever the Mac's setting. The reference of `testNSImage` was recorded on a Display P3 screen, and the test can fail on a screen with another colour profile.

No rule.codes package depends on this one.

## Notice

The names, documentation and the code marked above as Point-Free's are Point-Free's, under the MIT licence in `LICENSE-MIT`. Each file that comes from the upstream keeps its header.

## License

- rule.codes' own code: the AGPL 3.0 only (`LICENSE`), or the [commercial licence](https://rule.codes/licence), which is not on sale yet.
- The original's code: the MIT licence (`LICENSE-MIT`).
