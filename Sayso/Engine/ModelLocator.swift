import Foundation

/// Where Sayso keeps its ggml model files, and which ones it uses by default.
///
/// Models live in `~/Library/Application Support/Sayso/models/`.
enum ModelLocator {
    /// Default transcription model (multilingual, ~550 MB, near large-v3 accuracy).
    static let defaultModelName = "ggml-large-v3-turbo-q5_0.bin"
    /// Small, fast fallback model.
    static let fallbackModelName = "ggml-base.bin"
    /// Silero voice-activity-detection model used by the live transcriber's silence gate.
    static let vadModelName = "ggml-silero-v5.1.2.bin"

    /// `~/Library/Application Support/Sayso/models/` (not created; see `ensureModelsDirectory()`).
    static var modelsDirectory: URL {
        let base = FileManager.default.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? URL(fileURLWithPath: NSHomeDirectory()).appendingPathComponent("Library/Application Support")
        return base.appendingPathComponent("Sayso", isDirectory: true)
            .appendingPathComponent("models", isDirectory: true)
    }

    static func url(for modelName: String) -> URL {
        modelsDirectory.appendingPathComponent(modelName, isDirectory: false)
    }

    static func exists(_ modelName: String) -> Bool {
        exists(at: url(for: modelName))
    }

    static func exists(at url: URL) -> Bool {
        var isDirectory: ObjCBool = false
        return FileManager.default.fileExists(atPath: url.path, isDirectory: &isDirectory) && !isDirectory.boolValue
    }

    static var defaultModelURL: URL { url(for: defaultModelName) }

    /// The Silero VAD model, or nil when it has not been downloaded.
    static var vadModelURL: URL? {
        let url = url(for: vadModelName)
        return exists(at: url) ? url : nil
    }

    /// The best transcription model present on disk: the default if downloaded, else the fallback, else nil.
    static var bestAvailableModelURL: URL? {
        if exists(defaultModelName) { return url(for: defaultModelName) }
        if exists(fallbackModelName) { return url(for: fallbackModelName) }
        return nil
    }

    /// `.bin` transcription models in the models folder (VAD models excluded), sorted by name.
    static func installedModels() -> [String] {
        let names = (try? FileManager.default.contentsOfDirectory(atPath: modelsDirectory.path)) ?? []
        return names
            .filter { $0.hasPrefix("ggml-") && $0.hasSuffix(".bin") && !$0.contains("silero") }
            .sorted()
    }

    static func ensureModelsDirectory() throws {
        try FileManager.default.createDirectory(at: modelsDirectory, withIntermediateDirectories: true)
    }
}
