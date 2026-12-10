// swift-tools-version:6.1

import PackageDescription

let package = Package(
    name: "SwiftGherkin",
    platforms: [
        .macOS(.v13),
        .iOS(.v16),
        .tvOS(.v16),
        .watchOS(.v9),
        .visionOS(.v1),
    ],
    products: [
        // The parser, pickle compiler, step matching and runner. Foundation only.
        .library(name: "Gherkin", targets: ["Gherkin"]),
    ],
    targets: [
        .target(name: "Gherkin"),
        .testTarget(name: "GherkinTests", dependencies: ["Gherkin"]),
    ]
)
