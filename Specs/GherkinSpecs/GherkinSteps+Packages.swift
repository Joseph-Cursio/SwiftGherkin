import Foundation
import Gherkin

/// Packages that use this one, worked out by Swift Package Manager itself.
extension GherkinSteps {
    /// This checkout, which the packages depend on by its path.
    private static let checkout = URL(fileURLWithPath: #filePath)
        .deletingLastPathComponent()
        .deletingLastPathComponent()
        .deletingLastPathComponent()

    /// Basket's Package.swift, in which a target of `kind`, `target` or `testTarget`, uses SwiftGherkin.
    private static func basketManifest(usedBy kind: String) -> String {
        """
        // swift-tools-version:6.1
        import PackageDescription

        let package = Package(
            name: "Basket",
            platforms: [.macOS(.v13)],
            products: [.library(name: "Basket", targets: ["Basket"])],
            dependencies: [.package(name: "SwiftGherkin", path: \(String(reflecting: checkout.path)))],
            targets: [
                .target(name: "Basket"\(kind == "target" ? ", dependencies: [\(products)]" : "")),
                .testTarget(name: "MySpecs", dependencies: ["Basket"\(kind == "testTarget" ? ", \(products)" : "")]),
            ]
        )
        """
    }

    private static let products = """
        .product(name: "Gherkin", package: "SwiftGherkin"), .product(name: "GherkinTesting", package: "SwiftGherkin")
        """

    private static let appManifest = """
        // swift-tools-version:6.1
        import PackageDescription

        let package = Package(
            name: "App",
            platforms: [.macOS(.v13)],
            dependencies: [.package(path: "../Basket")],
            targets: [.target(name: "App", dependencies: ["Basket"])]
        )
        """

    static func definePackages(in registry: inout StepRegistry<SpecWorld>) throws {
        try registry.define("a package Basket whose test target uses SwiftGherkin") { world, _ in
            try world.write(basketManifest(usedBy: "testTarget"), to: "Basket/Package.swift")
        }
        try registry.define("a package Basket whose library uses SwiftGherkin") { world, _ in
            try world.write(basketManifest(usedBy: "target"), to: "Basket/Package.swift")
        }
        try registry.define("a package App that depends on Basket") { world, _ in
            try world.write(appManifest, to: "App/Package.swift")
        }
        try registry.define("Swift Package Manager works out what {word} needs") { world, context in
            for source in ["Basket/Sources/Basket", "Basket/Tests/MySpecs", "App/Sources/App"] {
                try world.write("// Nothing yet.\n", to: source + "/File.swift")
            }
            world.packages = try await PackageTool.packages(neededBy: text(context), in: world.folder)
        }
        try registry.define("it needs the packages:") { world, context in
            guard let packages = world.packages else {
                throw StepFailure("No step before this one works out the packages.")
            }
            let expected = try context.dataTable().rows
            try expectEqual(rows: packages.sorted().map { [$0] }, expected, what: "The packages")
        }
    }
}
