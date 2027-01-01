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
        // A folder of .feature files run as Swift Testing tests, a test case for each scenario.
        .library(name: "GherkinTesting", targets: ["GherkinTesting"]),
    ],
    targets: [
        .target(name: "Gherkin"),
        // Imports the toolchain's Testing, not the swift-testing package, so a test target that uses it adds no
        // dependency to the package it tests.
        .target(name: "GherkinTesting", dependencies: ["Gherkin"]),
        .testTarget(name: "GherkinTests", dependencies: ["Gherkin"]),
        .testTarget(name: "GherkinTestingTests", dependencies: ["Gherkin", "GherkinTesting"]),
        // Specs/Features, run by the package itself.
        .testTarget(name: "GherkinSpecs", dependencies: ["Gherkin", "GherkinTesting"], path: "Specs/GherkinSpecs"),
    ]
)
