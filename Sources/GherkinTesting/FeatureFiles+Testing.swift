#if canImport(Testing)
import Testing

public extension FeatureFiles {
    /// Records an issue at each file that couldn't be read or parsed, which would otherwise run none of its scenarios
    /// and read as passing, and one at `sourceLocation`, the caller's, if there are no scenarios at all.
    func recordErrors(sourceLocation: SourceLocation = #_sourceLocation) {
        for error in errors {
            let fileName = error.filePath.split(separator: "/").last.map(String.init) ?? error.filePath
            Issue.record(
                "\(error.message)",
                sourceLocation: SourceLocation(
                    fileID: "\(module)/\(fileName)",
                    filePath: error.filePath,
                    line: max(error.line, 1),
                    column: 1
                )
            )
        }
        #expect(!scenarios.isEmpty, "No scenarios found under \(directory.path).", sourceLocation: sourceLocation)
    }
}
#endif
