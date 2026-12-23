// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "pointfreeco-swift-snapshot-testing",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "SnapshotTesting", targets: ["SnapshotTesting"]),
        .library(name: "InlineSnapshotTesting", targets: ["InlineSnapshotTesting"]),
        .library(name: "SnapshotTestingCustomDump", targets: ["SnapshotTestingCustomDump"]),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-forks/pointfreeco-swift-custom-dump", branch: "main"),
        .package(url: "https://github.com/swiftlang/swift-syntax", "509.0.0"..<"605.0.0"),
    ],
    targets: [
        .target(
            name: "SnapshotTesting AppKit"
        ),
        .target(
            name: "SnapshotTesting WebKit"
        ),
        .target(
            name: "SnapshotTesting",
            dependencies: [
                .target(name: "SnapshotTesting AppKit", condition: .when(platforms: [.macOS])),
                .target(
                    name: "SnapshotTesting WebKit",
                    condition: .when(platforms: [.macOS, .macCatalyst, .iOS])
                ),
            ]
        ),
        .testTarget(
            name: "SnapshotTestingTests",
            dependencies: [
                .target(name: "SnapshotTesting")
            ],
            exclude: [
                "__Fixtures__",
                "__Snapshots__",
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "InlineSnapshotTesting",
            dependencies: [
                .target(name: "SnapshotTesting"),
                .target(name: "SnapshotTestingCustomDump"),
                .product(name: "SwiftParser", package: "swift-syntax"),
                .product(name: "SwiftSyntax", package: "swift-syntax"),
                .product(name: "SwiftSyntaxBuilder", package: "swift-syntax"),
            ]
        ),
        .testTarget(
            name: "InlineSnapshotTestingTests",
            dependencies: [
                .target(name: "InlineSnapshotTesting")
            ],
            swiftSettings: [.swiftLanguageMode(.v5)]
        ),
        .target(
            name: "SnapshotTestingCustomDump",
            dependencies: [
                .target(name: "SnapshotTesting"),
                .product(name: "CustomDump", package: "pointfreeco-swift-custom-dump"),
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro, .test].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
