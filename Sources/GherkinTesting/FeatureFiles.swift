import Foundation
import Gherkin

/// A `.feature` file that couldn't be read or parsed, and where.
public struct FeatureFileError: Sendable, Hashable, CustomStringConvertible {
    /// The file's absolute path.
    public let filePath: String
    public let line: Int
    public let message: String

    public var description: String {
        "\(filePath):\(line): \(message)"
    }

    public init(filePath: String, line: Int, message: String) {
        self.filePath = filePath
        self.line = line
        self.message = message
    }
}

/// A `.feature` file, parsed.
public struct ParsedFeatureFile: Sendable {
    /// The file's absolute path.
    public let filePath: String
    public let document: GherkinDocument
}

/// Every `.feature` file under a folder, parsed and compiled once, for every test to read.
///
/// A test target keeps one, found from its own source file's path, so that it is the checkout's wherever the package
/// is built. The folder is best kept beside the target, not in it, where SwiftPM would warn about files it doesn't
/// handle:
///
/// ```swift
/// extension FeatureFiles {
///     /// Specs/Features, beside this target's folder, Specs/MySpecs.
///     static let shared = FeatureFiles(
///         directory: URL(fileURLWithPath: #filePath)
///             .deletingLastPathComponent()
///             .deletingLastPathComponent()
///             .appendingPathComponent("Features")
///     )
/// }
/// ```
public struct FeatureFiles: Sendable {
    /// The folder the files were looked for in.
    public let directory: URL
    /// The module an issue recorded in a feature file is shown under: the test target's.
    public let module: String
    public let parsed: [ParsedFeatureFile]
    /// The files that couldn't be read or parsed, which the tests fail on rather than leave out.
    public let errors: [FeatureFileError]
    /// Every scenario of the parsed files, an outline's once for each example row.
    public let scenarios: [FeatureScenario]

    /// The `.feature` files anywhere under `directory`, sorted by path. `fileID` is the caller's, so that an issue
    /// recorded in a feature file is shown under the caller's module.
    public init(directory: URL, fileID: String = #fileID) {
        let moduleName = String(fileID.prefix { $0 != "/" })
        var files: [ParsedFeatureFile] = []
        var failures: [FeatureFileError] = []
        for uri in Self.featureFiles(in: directory, errors: &failures) {
            let url = directory.appendingPathComponent(uri)
            do {
                let source = try String(contentsOf: url, encoding: .utf8)
                files.append(ParsedFeatureFile(
                    filePath: url.path,
                    document: try GherkinParser.parse(source, uri: uri)
                ))
            } catch let error as GherkinError {
                failures.append(FeatureFileError(filePath: url.path, line: error.line, message: error.message))
            } catch {
                failures.append(FeatureFileError(filePath: url.path, line: 1, message: "Can't be read: \(error)"))
            }
        }
        self.directory = directory
        module = moduleName
        parsed = files
        errors = failures
        scenarios = files.flatMap { file in
            PickleCompiler.compile(file.document).map {
                FeatureScenario(pickle: $0, filePath: file.filePath, module: moduleName)
            }
        }
    }

    /// The paths, under `directory`, of the `.feature` files anywhere in it, sorted so the scenarios keep one order.
    /// Relative paths, so that a folder reached through a link, as /var is /private/var on macOS, still gives them.
    /// Hidden files and folders are left out, as an editor's lock file (`.#name.feature`) or a copy's AppleDouble
    /// file (`._name.feature`) would otherwise fail to parse, and so is anything that isn't a file.
    private static func featureFiles(in directory: URL, errors: inout [FeatureFileError]) -> [String] {
        var isFolder: ObjCBool = false
        guard FileManager.default.fileExists(atPath: directory.path, isDirectory: &isFolder), isFolder.boolValue,
              let walk = FileManager.default.enumerator(atPath: directory.path)
        else {
            errors.append(FeatureFileError(filePath: directory.path, line: 1, message: "The folder can't be read."))
            return []
        }
        return walk
            .compactMap { $0 as? String }
            .filter { path in
                path.hasSuffix(".feature")
                    && !path.split(separator: "/").contains { $0.hasPrefix(".") }
                    && isFile(directory.appendingPathComponent(path))
            }
            .sorted()
    }

    /// Whether `url` is a file, following a link: not a folder, and not a link to nothing.
    private static func isFile(_ url: URL) -> Bool {
        var isFolder: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isFolder) && !isFolder.boolValue
    }
}
