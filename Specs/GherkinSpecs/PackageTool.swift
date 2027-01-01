import Foundation
import Gherkin

/// Runs `swift package`, as a developer would, with everything it writes kept in the scenario's folder.
enum PackageTool {
    /// A package as `swift package show-dependencies --format json` prints it, with the packages it needs.
    private struct Package: Decodable {
        let name: String
        let dependencies: [Self]

        var needed: [String] {
            dependencies.flatMap { [$0.name] + $0.needed }
        }
    }

    /// The names of the packages that the one in `folder`/`name` needs, and that those need in turn, each once.
    static func packages(neededBy name: String, in folder: URL) async throws -> Set<String> {
        let output = folder.appendingPathComponent("\(name).json")
        let log = folder.appendingPathComponent("\(name).log")
        let temporary = folder.appendingPathComponent("tmp")
        try FileManager.default.createDirectory(at: temporary, withIntermediateDirectories: true)
        let status = try await swift(
            [
                "package",
                "--package-path", folder.appendingPathComponent(name).path,
                "--cache-path", folder.appendingPathComponent("cache").path,
                "--config-path", folder.appendingPathComponent("config").path,
                "--security-path", folder.appendingPathComponent("security").path,
                "show-dependencies", "--format", "json", "--output-path", output.path,
            ],
            log: log,
            temporary: temporary
        )
        guard status == 0 else {
            throw StepFailure("swift package exited with \(status):\n" + (try String(contentsOf: log, encoding: .utf8)))
        }
        return Set(try JSONDecoder().decode(Package.self, from: Data(contentsOf: output)).needed)
    }

    /// Runs the `swift` in the PATH, with what it prints going to `log`, and gives its exit status. It leaves lock
    /// files in the folder for temporary files, so that is `temporary`.
    private static func swift(_ arguments: [String], log: URL, temporary: URL) async throws -> Int32 {
        #if os(macOS) || os(Linux)
        FileManager.default.createFile(atPath: log.path, contents: nil)
        let handle = try FileHandle(forWritingTo: log)
        defer { try? handle.close() }
        let process = Process()
        process.executableURL = URL(fileURLWithPath: "/usr/bin/env")
        process.arguments = ["swift"] + arguments
        process.environment = ProcessInfo.processInfo.environment
            .merging(["TMPDIR": temporary.path]) { _, new in new }
        process.standardInput = FileHandle.nullDevice
        process.standardOutput = handle
        process.standardError = handle
        return try await withCheckedThrowingContinuation { continuation in
            process.terminationHandler = { continuation.resume(returning: $0.terminationStatus) }
            do {
                try process.run()
            } catch {
                continuation.resume(throwing: error)
            }
        }
        #else
        throw StepFailure("Swift Package Manager runs on macOS and Linux only.")
        #endif
    }
}
