import Foundation
import Testing

struct OutcomesPageTests {
    @Test
    func outcomesPageListsEveryFeature() throws {
        // This file is in Specs/<YourSpecs>/.
        let specs = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent()
        let page = try String(contentsOf: specs.appendingPathComponent("OUTCOMES.md"), encoding: .utf8)
        let targets = page.components(separatedBy: "](").dropFirst().map { $0.prefix { !")#".contains($0) } }
        let links = Set(targets.map(String.init).filter { $0.hasPrefix("Features/") })
        let files = try FileManager.default.subpathsOfDirectory(atPath: specs.path)
            .filter { $0.hasPrefix("Features/") && $0.hasSuffix(".feature") }
        #expect(!files.isEmpty, "No features found in \(specs.path)")

        for file in files {
            #expect(links.contains { file == $0 || file.hasPrefix($0 + "/") }, "The page doesn't list \(file)")
        }
        for link in links {
            let isThere = files.contains { $0 == link || $0.hasPrefix(link + "/") }
            #expect(isThere, "The page links to \(link), which isn't there")
        }
    }
}
