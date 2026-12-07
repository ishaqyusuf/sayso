import AppKit
import AVFoundation

/// Builds the concrete engine, transcriber and system services the app runs on.
/// The only file that knows the concrete types from `Sayso/Engine` and `Sayso/System`.
@MainActor
enum Wiring {
    static func makeServices() -> Services {
        let settings = AppSettings.shared
        let modelURL: (String) -> URL = { ModelLocator.url(for: $0) }
        let engine = makeEngine(modelURL: modelURL(settings.modelFileName))
            ?? WhisperCppEngine(modelURL: modelURL(AppSettings.defaultModelFileName))

        return Services(
            engine: engine,
            makeTranscriber: { StreamingTranscriber(engine: $0) },
            hotkey: HotkeyMonitor(triggerKey: settings.triggerKey),
            output: TextInserter(),
            modelURL: modelURL,
            modelExists: { FileManager.default.fileExists(atPath: modelURL($0).path) },
            availableModels: { ModelLocator.installedModels() },
            accessibilityGranted: { Permissions.isAccessibilityTrusted },
            promptAccessibility: { _ = Permissions.requestAccessibility() },
            microphoneGranted: { Permissions.microphoneStatus == .authorized },
            requestMicrophone: { await Permissions.requestMicrophone() }
        )
    }

    static func makeEngine(modelURL: URL) -> TranscriptionEngine? {
        guard FileManager.default.fileExists(atPath: modelURL.path) else { return nil }
        return WhisperCppEngine(modelURL: modelURL)
    }
}
