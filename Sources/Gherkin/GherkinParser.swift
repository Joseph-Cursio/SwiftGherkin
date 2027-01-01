/// Reads a `.feature` file into a `GherkinDocument`. English keywords only.
public enum GherkinParser {
    /// The document `source` holds, `uri` naming it in errors. Throws a `GherkinError` for the first line it can't
    /// read, as a file that runs only part of what it says would read as passing. For the same reason, it throws for a
    /// line that looks like a mistyped step or keyword, such as `Thne 9 are left`, in the description of a scenario,
    /// background or examples.
    public static func parse(_ source: String, uri: String) throws -> GherkinDocument {
        var builder = DocumentBuilder(uri: uri, source: source)
        return try builder.build()
    }
}
