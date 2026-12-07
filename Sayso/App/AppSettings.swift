import Foundation
import ServiceManagement

/// User preferences, persisted in UserDefaults.
@MainActor
final class AppSettings: ObservableObject {
    static let shared = AppSettings()

    private let defaults = UserDefaults.standard

    @Published var triggerKey: TriggerKey {
        didSet { defaults.set(triggerKey.rawValue, forKey: Keys.triggerKey) }
    }
    /// ISO language code, or "auto".
    @Published var language: String {
        didSet { defaults.set(language, forKey: Keys.language) }
    }
    /// File name inside the models folder.
    @Published var modelFileName: String {
        didSet { defaults.set(modelFileName, forKey: Keys.modelFileName) }
    }
    /// true: type confirmed words live. false: paste everything when dictation stops.
    @Published var liveTyping: Bool {
        didSet { defaults.set(liveTyping, forKey: Keys.liveTyping) }
    }
    /// Names and terms to bias Whisper toward (used as its prompt).
    @Published var vocabulary: String {
        didSet { defaults.set(vocabulary, forKey: Keys.vocabulary) }
    }
    @Published var playSounds: Bool {
        didSet { defaults.set(playSounds, forKey: Keys.playSounds) }
    }
    @Published var launchAtLogin: Bool {
        didSet { applyLaunchAtLogin() }
    }

    var languageCode: String? { language == "auto" ? nil : language }
    var vocabularyPrompt: String? {
        let v = vocabulary.trimmingCharacters(in: .whitespacesAndNewlines)
        return v.isEmpty ? nil : v
    }

    static let defaultModelFileName = "ggml-large-v3-turbo-q5_0.bin"

    static let languages: [(code: String, name: String)] = [
        ("auto", "Auto-detect"), ("en", "English"), ("ar", "Arabic"), ("fr", "French"),
        ("es", "Spanish"), ("de", "German"), ("pt", "Portuguese"), ("it", "Italian"),
        ("tr", "Turkish"), ("ur", "Urdu"), ("hi", "Hindi"), ("ha", "Hausa"),
        ("yo", "Yoruba"), ("sw", "Swahili"), ("zh", "Chinese"), ("ja", "Japanese"),
    ]

    private init() {
        triggerKey = TriggerKey(rawValue: defaults.string(forKey: Keys.triggerKey) ?? "") ?? .either
        language = defaults.string(forKey: Keys.language) ?? "auto"
        modelFileName = defaults.string(forKey: Keys.modelFileName) ?? Self.defaultModelFileName
        liveTyping = defaults.object(forKey: Keys.liveTyping) as? Bool ?? true
        vocabulary = defaults.string(forKey: Keys.vocabulary) ?? ""
        playSounds = defaults.object(forKey: Keys.playSounds) as? Bool ?? true
        launchAtLogin = SMAppService.mainApp.status == .enabled
    }

    private func applyLaunchAtLogin() {
        do {
            if launchAtLogin {
                if SMAppService.mainApp.status != .enabled { try SMAppService.mainApp.register() }
            } else {
                if SMAppService.mainApp.status == .enabled { try SMAppService.mainApp.unregister() }
            }
        } catch {
            NSLog("Sayso: launch at login change failed: \(error)")
        }
    }

    private enum Keys {
        static let triggerKey = "triggerKey"
        static let language = "language"
        static let modelFileName = "modelFileName"
        static let liveTyping = "liveTyping"
        static let vocabulary = "vocabulary"
        static let playSounds = "playSounds"
    }
}
