import AppKit
import AVFoundation
import Combine

/// The concrete pieces the controller runs on. Built in `Wiring.swift`.
struct Services {
    let engine: TranscriptionEngine
    let makeTranscriber: (TranscriptionEngine) -> LiveTranscriber
    let hotkey: HotkeyMonitoring
    let output: TextOutput
    let modelURL: (String) -> URL
    let modelExists: (String) -> Bool
    let availableModels: () -> [String]
    let accessibilityGranted: () -> Bool
    let promptAccessibility: () -> Void
    let microphoneGranted: () -> Bool
    let requestMicrophone: () async -> Bool
}

/// Runs a dictation session: hotkey → mic → live transcriber → typing at the cursor.
@MainActor
final class AppController: ObservableObject {
    enum State: Equatable {
        case idle
        case loadingModel
        case listening
        case finishing
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var modelReady = false
    @Published private(set) var lastError: String?
    @Published private(set) var hotkeyActive = false

    let settings = AppSettings.shared
    let history = HistoryStore.shared
    let hud = HUDController()

    private var services: Services
    private var engine: TranscriptionEngine
    private let recorder = AudioRecorder()
    private var transcriber: LiveTranscriber?
    private var sessionStart = Date()
    private var typedSoFar = ""
    private var typingBlocked = false
    private var levelThrottle = Date.distantPast
    private var cancellables = Set<AnyCancellable>()

    init(services: Services) {
        self.services = services
        self.engine = services.engine
        services.hotkey.triggerKey = settings.triggerKey
        services.hotkey.onTrigger = { [weak self] in self?.toggle() }
        services.hotkey.onCancel = { [weak self] in self?.cancel() }

        settings.$triggerKey
            .sink { [weak self] key in self?.services.hotkey.triggerKey = key }
            .store(in: &cancellables)
        settings.$modelFileName
            .dropFirst()
            .sink { [weak self] name in self?.switchModel(to: name) }
            .store(in: &cancellables)
    }

    // MARK: - Lifecycle

    func launch() {
        startHotkey()
        Task { await loadModel() }
        if !services.accessibilityGranted() {
            services.promptAccessibility()
            pollForAccessibility()
        }
    }

    func startHotkey() {
        hotkeyActive = services.hotkey.start()
    }

    /// The Accessibility grant takes effect without relaunch; retry the hotkey until it does.
    private func pollForAccessibility() {
        Task { @MainActor [weak self] in
            for _ in 0..<600 {
                try? await Task.sleep(nanoseconds: 1_000_000_000)
                guard let self else { return }
                if self.services.accessibilityGranted() {
                    self.services.hotkey.stop()
                    self.startHotkey()
                    return
                }
            }
        }
    }

    func loadModel() async {
        guard !modelReady else { return }
        let name = settings.modelFileName
        guard services.modelExists(name) else {
            lastError = "Model \(name) is missing from the models folder."
            return
        }
        do {
            try await engine.load()
            modelReady = true
            lastError = nil
        } catch {
            lastError = "Couldn't load the model: \(error.localizedDescription)"
        }
    }

    private func switchModel(to name: String) {
        guard state == .idle else { return }
        guard let rebuilt = Wiring.makeEngine(modelURL: services.modelURL(name)) else { return }
        engine = rebuilt
        modelReady = false
        Task { await loadModel() }
    }

    // MARK: - Dictation

    func toggle() {
        switch state {
        case .idle: Task { await start() }
        case .listening: Task { await stop() }
        case .loadingModel, .finishing: break
        }
    }

    func start() async {
        guard state == .idle else { return }

        if !services.microphoneGranted() {
            guard await services.requestMicrophone() else {
                hud.flash("Microphone access is off. Enable it in System Settings.", for: 3)
                return
            }
        }

        if !modelReady {
            state = .loadingModel
            hud.show(.loading)
            await loadModel()
            guard modelReady else {
                state = .idle
                hud.flash(lastError ?? "Model failed to load.", for: 3)
                return
            }
        }

        let transcriber = services.makeTranscriber(engine)
        transcriber.onUpdate = { [weak self] update in self?.handle(update) }
        self.transcriber = transcriber
        typedSoFar = ""
        typingBlocked = !services.output.canTypeIntoFocusedApp

        recorder.onSamples = { [weak transcriber] samples in transcriber?.append(samples) }
        recorder.onLevel = { [weak self] level in
            DispatchQueue.main.async { self?.updateLevel(level) }
        }

        transcriber.start(language: settings.languageCode, vocabularyPrompt: settings.vocabularyPrompt)
        do {
            try recorder.start()
        } catch {
            transcriber.cancel()
            self.transcriber = nil
            state = .idle
            hud.flash(error.localizedDescription, for: 3)
            return
        }

        sessionStart = Date()
        state = .listening
        services.hotkey.isSessionActive = true
        hud.show(.listening)
        playSound("Tink")
    }

    func stop() async {
        guard state == .listening, let transcriber else { return }
        state = .finishing
        recorder.stop()
        services.hotkey.isSessionActive = false
        hud.show(.finishing)

        let fullText = await transcriber.finish()
        self.transcriber = nil
        let duration = Date().timeIntervalSince(sessionStart)
        let text = fullText.trimmingCharacters(in: .whitespacesAndNewlines)

        if !text.isEmpty {
            history.add(text, duration: duration)
            if typingBlocked {
                services.output.copyToClipboard(text)
                hud.flash("Secure input is on — text copied to clipboard", for: 2.5)
            } else if !settings.liveTyping {
                services.output.paste(text)
                hud.hide()
            } else {
                hud.hide()
            }
        } else {
            hud.flash("Didn't catch anything", for: 1.2)
        }
        playSound("Pop")
        state = .idle
    }

    func cancel() {
        guard state == .listening else { return }
        recorder.stop()
        transcriber?.cancel()
        transcriber = nil
        services.hotkey.isSessionActive = false
        state = .idle
        hud.flash("Cancelled", for: 0.8)
    }

    private func handle(_ update: LiveUpdate) {
        guard state == .listening || state == .finishing else { return }
        if !update.newlyConfirmed.isEmpty {
            if settings.liveTyping && !typingBlocked {
                services.output.type(update.newlyConfirmed)
            }
            typedSoFar += update.newlyConfirmed
            hud.appendConfirmed(update.newlyConfirmed)
        }
        hud.model.tentative = update.tentative
    }

    private func updateLevel(_ level: Float) {
        let now = Date()
        guard now.timeIntervalSince(levelThrottle) > 0.05 else { return }
        levelThrottle = now
        hud.model.level = level
    }

    private func playSound(_ name: String) {
        guard settings.playSounds else { return }
        NSSound(named: NSSound.Name(name))?.play()
    }

    // MARK: - Helpers for the UI

    func copy(_ text: String) {
        services.output.copyToClipboard(text)
    }

    var availableModels: [String] { services.availableModels() }
    var accessibilityGranted: Bool { services.accessibilityGranted() }
    var microphoneGranted: Bool { services.microphoneGranted() }
    func promptAccessibility() { services.promptAccessibility() }
    func requestMicrophone() { Task { _ = await services.requestMicrophone() } }
}
