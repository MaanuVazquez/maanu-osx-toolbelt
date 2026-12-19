import Foundation

public struct SettingsStore: Sendable {
    public let fileURL: URL

    public init(fileURL: URL? = nil) {
        if let fileURL {
            self.fileURL = fileURL
        } else {
            self.fileURL = Self.defaultFileURL()
        }
    }

    public static func defaultFileURL() -> URL {
        let appSupport = FileManager.default.urls(
            for: .applicationSupportDirectory,
            in: .userDomainMask
        ).first ?? URL(fileURLWithPath: NSHomeDirectory())
            .appendingPathComponent("Library/Application Support", isDirectory: true)

        return appSupport
            .appendingPathComponent(ToolbeltConstants.configDirectoryName, isDirectory: true)
            .appendingPathComponent(ToolbeltConstants.configFileName, isDirectory: false)
    }

    /// Loads `AppSettings` from `fileURL`. If the file uses the legacy `{ "input": ..., "output": ... }`
    /// schema, migrates those values into `AppSettings` with defaults for the remaining fields.
    public func load() -> AppSettings {
        guard let data = try? Data(contentsOf: fileURL) else {
            return AppSettings()
        }
        return Self.decode(data: data) ?? AppSettings()
    }

    public func save(_ settings: AppSettings) throws {
        let directory = fileURL.deletingLastPathComponent()
        try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)

        let encoder = JSONEncoder()
        encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
        var data = try encoder.encode(settings)
        data.append(0x0A)
        try data.write(to: fileURL, options: .atomic)
    }

    private struct LegacyConfig: Decodable {
        let input: String?
        let output: String?
    }

    private static func decode(data: Data) -> AppSettings? {
        if let current = try? JSONDecoder().decode(AppSettings.self, from: data) {
            return current
        }
        if let legacy = try? JSONDecoder().decode(LegacyConfig.self, from: data),
           legacy.input != nil || legacy.output != nil {
            return AppSettings(
                preferredInput: legacy.input ?? "",
                preferredOutput: legacy.output ?? ""
            )
        }
        return nil
    }
}
