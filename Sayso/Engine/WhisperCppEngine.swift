import Foundation
import whisper

enum EngineError: LocalizedError, Equatable {
    case modelNotFound(String)
    case loadFailed(String)
    case notLoaded
    case transcriptionFailed(Int32)
    case server(String)

    var errorDescription: String? {
        switch self {
        case .modelNotFound(let path): return "Model file not found: \(path)"
        case .loadFailed(let path): return "Could not load the Whisper model at \(path)"
        case .notLoaded: return "The transcription model is not loaded."
        case .transcriptionFailed(let code): return "Transcription failed (whisper error \(code))."
        case .server(let message): return "Transcription server error: \(message)"
        }
    }
}

/// Embedded whisper.cpp (Metal) engine.
///
/// All work against the whisper context runs on one private serial queue, so the type is safe to call
/// from any thread or task. `load()` creates the context once and keeps it warm until `unload()`/deinit.
final class WhisperCppEngine: TranscriptionEngine, @unchecked Sendable {
    struct Options: Sendable {
        /// Decoder threads. Default: the number of performance cores.
        var threads: Int = WhisperCppEngine.performanceCoreCount
        var useGPU = true
        var flashAttention = true
        /// Retry with higher temperature when a decode looks bad (repetition / low log-prob).
        /// Costs extra time only on bad decodes.
        var temperatureFallback = true
        /// Use whisper.cpp's built-in Silero VAD inside `whisper_full` (batch only; needs the VAD model).
        var builtInVADModel: URL? = nil
        /// Run a short silent decode in `load()` so the first real call does not pay Metal warm-up.
        var warmUp = true
        /// Shrink the encoder context to the buffer length (+ margin) instead of a fixed 30 s.
        /// Much faster for short buffers (live passes); can slightly lower accuracy.
        var scaleAudioContext = false
    }

    let modelURL: URL
    let options: Options

    private let queue = DispatchQueue(label: "app.sayso.whisper", qos: .userInitiated)
    private let stateLock = NSLock()
    // Guarded by `queue` (all reads and writes happen on it), except `_loaded` which is behind `stateLock`.
    private var context: OpaquePointer?
    private var baseParams: whisper_full_params?
    private var _loaded = false

    init(modelURL: URL = ModelLocator.defaultModelURL, options: Options = Options()) {
        self.modelURL = modelURL
        self.options = options
        WhisperLogging.configure()
    }

    deinit {
        if let context { whisper_free(context) }
    }

    var isLoaded: Bool {
        stateLock.lock(); defer { stateLock.unlock() }
        return _loaded
    }

    func load() async throws {
        try await onQueue { try self.loadOnQueue() }
    }

    /// Free the model (e.g. after a long idle period). `load()` brings it back.
    func unload() async {
        try? await onQueue {
            if let context = self.context { whisper_free(context) }
            self.context = nil
            self.setLoaded(false)
        }
    }

    func transcribe(_ samples: AudioSamples, language: String?, prompt: String?) async throws -> [TranscriptSegment] {
        try await onQueue { try self.transcribeOnQueue(samples, language: language, prompt: prompt) }
    }

    // MARK: - Queue work

    private func loadOnQueue() throws {
        if context != nil { return }
        guard ModelLocator.exists(at: modelURL) else { throw EngineError.modelNotFound(modelURL.path) }

        var cparams = whisper_context_default_params()
        cparams.use_gpu = options.useGPU
        cparams.flash_attn = options.flashAttention
        guard let ctx = whisper_init_from_file_with_params(modelURL.path, cparams) else {
            throw EngineError.loadFailed(modelURL.path)
        }
        context = ctx

        var params = whisper_full_default_params(WHISPER_SAMPLING_GREEDY)
        params.n_threads = Int32(max(1, options.threads))
        params.translate = false
        params.no_context = true
        params.no_timestamps = false
        params.single_segment = false
        params.print_special = false
        params.print_progress = false
        params.print_realtime = false
        params.print_timestamps = false
        params.token_timestamps = false
        params.suppress_blank = true
        params.suppress_nst = true
        params.temperature = 0
        if !options.temperatureFallback { params.temperature_inc = 0 }
        params.greedy.best_of = 1
        baseParams = params

        setLoaded(true)

        if options.warmUp {
            _ = try? transcribeOnQueue(AudioSamples(repeating: 0, count: Int(kWhisperSampleRate)), language: "en", prompt: nil)
        }
    }

    private func transcribeOnQueue(_ samples: AudioSamples, language: String?, prompt: String?) throws -> [TranscriptSegment] {
        guard let ctx = context, var params = baseParams else { throw EngineError.notLoaded }
        // Whisper needs at least ~1 s of audio; pad short buffers with silence.
        let minSamples = Int(kWhisperSampleRate) + 1_600
        var audio = samples
        if audio.count < minSamples { audio.append(contentsOf: repeatElement(0, count: minSamples - audio.count)) }

        let lang = Self.normalizedLanguage(language)
        let promptText = prompt.flatMap { $0.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty ? nil : $0 }
        let vadPath = options.builtInVADModel.flatMap { ModelLocator.exists(at: $0) ? $0.path : nil }

        if options.scaleAudioContext {
            // The encoder sees 50 frames per second of audio; 1500 frames = 30 s.
            let seconds = Double(audio.count) / kWhisperSampleRate
            let frames = Int((seconds * 50).rounded(.up)) + 128
            params.audio_ctx = frames >= 1_400 ? 0 : Int32(frames)
        }

        let status: Int32 = withOptionalCString(lang) { langPtr in
            withOptionalCString(promptText) { promptPtr in
                withOptionalCString(vadPath) { vadPtr in
                    params.language = langPtr
                    params.detect_language = false
                    params.initial_prompt = promptPtr
                    if let vadPtr {
                        params.vad = true
                        params.vad_model_path = vadPtr
                    }
                    return audio.withUnsafeBufferPointer { buffer in
                        whisper_full(ctx, params, buffer.baseAddress, Int32(buffer.count))
                    }
                }
            }
        }
        guard status == 0 else { throw EngineError.transcriptionFailed(status) }

        let count = whisper_full_n_segments(ctx)
        var segments: [TranscriptSegment] = []
        segments.reserveCapacity(Int(count))
        for i in 0..<count {
            guard let cText = whisper_full_get_segment_text(ctx, i) else { continue }
            let text = String(decoding: UnsafeRawBufferPointer(start: cText, count: strlen(cText)), as: UTF8.self)
            // whisper timestamps are in units of 10 ms.
            let t0 = TimeInterval(whisper_full_get_segment_t0(ctx, i)) / 100
            let t1 = TimeInterval(whisper_full_get_segment_t1(ctx, i)) / 100
            segments.append(TranscriptSegment(text: text, start: t0, end: t1))
        }
        return segments
    }

    // MARK: - Helpers

    private func setLoaded(_ value: Bool) {
        stateLock.lock(); _loaded = value; stateLock.unlock()
    }

    private func onQueue<T>(_ work: @escaping () throws -> T) async throws -> T {
        try await withCheckedThrowingContinuation { continuation in
            queue.async {
                continuation.resume(with: Result { try work() })
            }
        }
    }

    /// nil / "" / "auto" mean auto-detect.
    static func normalizedLanguage(_ language: String?) -> String {
        guard let language = language?.trimmingCharacters(in: .whitespaces).lowercased(), !language.isEmpty else {
            return "auto"
        }
        return language
    }

    static let performanceCoreCount: Int = {
        var value: Int32 = 0
        var size = MemoryLayout<Int32>.size
        if sysctlbyname("hw.perflevel0.physicalcpu", &value, &size, nil, 0) == 0, value > 0 {
            return Int(value)
        }
        return max(1, ProcessInfo.processInfo.activeProcessorCount / 2)
    }()

}

/// whisper.cpp / ggml log to stderr by default; Sayso keeps them quiet unless SAYSO_WHISPER_LOG is set.
enum WhisperLogging {
    private static let once: Void = {
        if ProcessInfo.processInfo.environment["SAYSO_WHISPER_LOG"] == nil {
            whisper_log_set({ _, _, _ in }, nil)
        }
    }()

    static func configure() { once }
}

private func withOptionalCString<R>(_ string: String?, _ body: (UnsafePointer<CChar>?) -> R) -> R {
    guard let string else { return body(nil) }
    return string.withCString { body($0) }
}
