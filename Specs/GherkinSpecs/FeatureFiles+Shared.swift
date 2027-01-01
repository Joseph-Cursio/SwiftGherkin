import Foundation
import GherkinTesting

extension FeatureFiles {
    /// Specs/Features, beside this target's folder, Specs/GherkinSpecs.
    static let shared = FeatureFiles(
        directory: URL(fileURLWithPath: #filePath)
            .deletingLastPathComponent()
            .deletingLastPathComponent()
            .appendingPathComponent("Features")
    )
}
