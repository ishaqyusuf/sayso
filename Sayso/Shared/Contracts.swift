import Foundation

// Shared contracts between the app shell, the engine and the system layer.
// Change these only in coordination: every module codes against them.

/// 16 kHz, mono, Float32 PCM samples in [-1, 1].
typealias AudioSamples = [Float]

/// Sample rate every engine and transcriber expects.
let kWhisperSampleRate: Double = 16_000

/// One Whisper segment. Times are seconds relative to the start of the buffer passed in.
struct TranscriptSegment: Sendable, Equatable {
    let text: String
    let start: TimeInterval
    let end: TimeInterval
}

/// Batch transcription of a complete buffer (owned by `Sayso/Engine`).
protocol TranscriptionEngine: AnyObject, Sendable {
    var isLoaded: Bool { get }
    /// Load the model into memory (Metal). Safe to call more than once.
    func load() async throws
    /// `prompt`: previous confirmed text, used as Whisper's initial prompt for context.
    /// `language`: ISO code such as "en" or "ar", or nil for auto-detect.
    func transcribe(_ samples: AudioSamples, language: String?, prompt: String?) async throws -> [TranscriptSegment]
}

/// What the live transcriber reports while the user is speaking.
struct LiveUpdate: Sendable, Equatable {
    /// Text that is now final and will never change. Includes its own leading space when needed,
    /// so the app can type it as-is directly after the previously confirmed text.
    let newlyConfirmed: String
    /// Current best guess for the not-yet-final tail. Shown in the HUD only; never typed.
    let tentative: String
}

/// Live (streaming) transcription on top of a `TranscriptionEngine` (owned by `Sayso/Engine`).
protocol LiveTranscriber: AnyObject {
    /// Delivered on the main thread.
    var onUpdate: ((LiveUpdate) -> Void)? { get set }
    func start(language: String?, vocabularyPrompt: String?)
    /// Thread-safe. Called from the audio thread with 16 kHz mono chunks.
    func append(_ samples: AudioSamples)
    /// Stop listening, process remaining audio, deliver the remaining text as a final `onUpdate`
    /// (newlyConfirmed = rest, tentative = ""), and return the full transcript of the session.
    func finish() async -> String
    /// Stop and discard; no further updates.
    func cancel()
}

/// Which ⌘ key(s) count for the double-tap trigger.
enum TriggerKey: String, CaseIterable, Sendable {
    case either, left, right
}

/// Global keyboard trigger (owned by `Sayso/System`).
protocol HotkeyMonitoring: AnyObject {
    /// Double-tap of ⌘ alone (no other key between taps). Delivered on the main thread.
    var onTrigger: (() -> Void)? { get set }
    /// Esc pressed while `isSessionActive`. Delivered on the main thread.
    var onCancel: (() -> Void)? { get set }
    /// Set by the app while recording, so Esc is only acted on during a session.
    var isSessionActive: Bool { get set }
    var triggerKey: TriggerKey { get set }
    /// Returns false if the needed permission (Accessibility / Input Monitoring) is missing.
    @discardableResult func start() -> Bool
    func stop()
}

/// Puts text into whatever app has keyboard focus (owned by `Sayso/System`).
protocol TextOutput: AnyObject {
    /// False when Secure Keyboard Entry / a password field blocks synthetic input.
    var canTypeIntoFocusedApp: Bool { get }
    /// Type text live, as keystrokes (no clipboard use). Used for streaming chunks.
    func type(_ text: String)
    /// Paste via clipboard + ⌘V, then restore the previous clipboard. Returns false on failure.
    @discardableResult func paste(_ text: String) -> Bool
    /// Copy to the clipboard only (fallback when typing is blocked).
    func copyToClipboard(_ text: String)
}
