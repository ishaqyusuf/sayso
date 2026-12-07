import Foundation

/// Live transcription with the LocalAgreement-2 policy on top of any `TranscriptionEngine`.
///
/// Audio is appended from the audio thread. A processing task re-transcribes the current window
/// (audio not yet trimmed away) every `passInterval` while new audio arrives. A word becomes
/// *confirmed* when two consecutive passes agree on it; confirmed words are reported once, in order,
/// in `LiveUpdate.newlyConfirmed`, ready to be typed verbatim. The rest is reported as `tentative`.
///
/// Silence handling: a speech detector (Silero VAD, or an energy gate if the model is missing) skips
/// passes over pure silence, clips trailing silence before it reaches Whisper, finalizes the tentative
/// words when the speaker pauses, and drops segments that have no speech under them (the classic
/// "Thank you." / "[BLANK_AUDIO]" hallucinations).
final class StreamingTranscriber: LiveTranscriber, @unchecked Sendable {
    struct Configuration: Sendable {
        /// Minimum time between the starts of two passes.
        var passInterval: TimeInterval = 0.5
        /// A pass needs at least this much audio that the previous pass did not see.
        var minNewAudio: TimeInterval = 0.25
        /// Once the window is longer than this, confirmed audio is trimmed at a segment boundary.
        var trimThreshold: TimeInterval = 15
        /// Hard cap: past this, the oldest segments are confirmed even without agreement and trimmed.
        var maxWindow: TimeInterval = 24
        /// How much of the previous confirmed text goes into Whisper's prompt.
        var promptCharacters = 200
        /// Audio kept after the last detected speech when clipping trailing silence.
        var speechPad: TimeInterval = 0.5
        /// Silence after speech that finalizes all tentative words.
        var pauseToCommit: TimeInterval = 0.7
        /// Silence after which the window is reset (all audio dropped). Shorter pauses keep the audio so the
        /// next words are still decoded with their acoustic context (mid-sentence thinking pauses).
        var resetAfterSilence: TimeInterval = 3.0
        /// While the speaker is still talking, the hypothesis' last word is never confirmed (often cut off).
        /// With `settlePunctuation`, an agreed word that ends in punctuation is also held until the word after
        /// it is agreed: Whisper ends a hypothesis with "." when the audio stops mid-sentence and changes it to
        /// "," once it hears the next word. `settleEveryWord` applies that wait to every word (more exact
        /// punctuation, ~0.5 s more latency).
        var settlePunctuation = true
        var settleEveryWord = false
        /// Segments with less detected speech than this under them are dropped as hallucinations.
        var minSegmentSpeech: TimeInterval = 0.12
    }

    /// Diagnostics for one processing pass (delivered on the main thread, before the matching `onUpdate`).
    struct PassInfo: Sendable {
        enum Kind: String, Sendable { case transcribed, silence, unchanged, final }
        let kind: Kind
        /// Seconds of audio in the window, and the part of it sent to Whisper.
        let windowDuration: TimeInterval
        let transcribedDuration: TimeInterval
        /// Wall time of the Whisper call (0 when skipped).
        let transcribeTime: TimeInterval
        /// Words confirmed by this pass, with their estimated end time in the session's audio stream.
        let confirmed: [(text: String, streamEnd: TimeInterval)]
    }

    var onUpdate: ((LiveUpdate) -> Void)?
    /// Optional diagnostics hook (main thread).
    var onPass: ((PassInfo) -> Void)?

    let engine: TranscriptionEngine
    let configuration: Configuration

    private let lock = NSLock()
    private var session: Session?
    private var generation = 0
    private let detector: LockedDetector

    /// - Parameter vadModelURL: Silero model for the silence gate; when nil or missing, an energy gate is used.
    init(engine: TranscriptionEngine,
         vadModelURL: URL? = ModelLocator.vadModelURL,
         configuration: Configuration = Configuration()) {
        self.engine = engine
        self.configuration = configuration
        self.detector = LockedDetector(vadModelURL: vadModelURL)
        // Load the VAD model off the caller's thread (it may initialise ggml/Metal).
        let detector = self.detector
        DispatchQueue.global(qos: .utility).async { detector.prepare() }
    }

    /// True when the Silero model is in use (false: energy gate fallback). Blocks until the VAD is loaded.
    var usesSileroVAD: Bool { detector.isSilero }

    // MARK: LiveTranscriber

    func start(language: String?, vocabularyPrompt: String?) {
        let newSession: Session
        lock.lock()
        session?.cancel()
        generation += 1
        newSession = Session(owner: self, generation: generation, language: language,
                             vocabulary: vocabularyPrompt?.trimmingCharacters(in: .whitespacesAndNewlines))
        session = newSession
        lock.unlock()
        newSession.begin()
    }

    func append(_ samples: AudioSamples) {
        lock.lock()
        let current = session
        lock.unlock()
        current?.append(samples)
    }

    func finish() async -> String {
        let current = lock.withLock { session }
        guard let current else { return "" }
        let text = await current.finish()
        lock.withLock { if session === current { session = nil } }
        return text
    }

    func cancel() {
        lock.lock()
        let current = session
        session = nil
        generation += 1
        lock.unlock()
        current?.cancel()
    }

    fileprivate func isCurrent(_ generation: Int) -> Bool {
        lock.lock(); defer { lock.unlock() }
        return self.generation == generation
    }

    fileprivate func deliver(_ update: LiveUpdate, info: PassInfo, generation: Int) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.isCurrent(generation) else { return }
            self.onPass?(info)
            self.onUpdate?(update)
        }
    }

    fileprivate var speechDetector: LockedDetector { detector }
}

// MARK: - Session

/// One dictation, from `start` to `finish`/`cancel`. Processing state is only touched by its loop task.
private final class Session: @unchecked Sendable {
    private weak var owner: StreamingTranscriber?
    private let engine: TranscriptionEngine
    private let config: StreamingTranscriber.Configuration
    private let detector: LockedDetector
    let generation: Int
    private let language: String?
    private let vocabulary: String?

    // Shared with the audio thread (guarded by `audioLock`).
    private let audioLock = NSLock()
    private var window: [Float] = []          // audio not yet trimmed
    private var windowStart = 0               // absolute sample index of window[0]
    private var totalSamples = 0
    private var stopRequested = false
    private var cancelled = false
    private var loopTask: Task<Void, Never>?

    // Processing state (loop task only).
    private var confirmedInWindow: [HypothesisWord] = []   // Whisper's wording of the confirmed words still in the window
    private var tentative: [HypothesisWord] = []
    private var confirmedText = ""
    private var contextBeforeWindow = ""
    private var lastClipEnd: Int?
    private var lastTentativeText = ""
    /// Last few confirmed words of the session (survives trimming), for the repeat guard.
    private var confirmedTail: [HypothesisWord] = []
    private var unreliablePasses = 0
    /// Absolute sample positions: end of the last detected speech, end of the last confirmed word (estimated).
    private var lastSpeechEndAbs = 0
    private var confirmedAudioEndAbs = 0

    private var sampleRate: Double { kWhisperSampleRate }

    init(owner: StreamingTranscriber, generation: Int, language: String?, vocabulary: String?) {
        self.owner = owner
        self.engine = owner.engine
        self.config = owner.configuration
        self.detector = owner.speechDetector
        self.generation = generation
        self.language = language
        self.vocabulary = vocabulary?.isEmpty == true ? nil : vocabulary
    }

    func begin() {
        let task = Task.detached(priority: .userInitiated) { [self] in await self.run() }
        audioLock.lock()
        loopTask = task
        audioLock.unlock()
    }

    func append(_ samples: AudioSamples) {
        audioLock.lock()
        if !stopRequested && !cancelled {
            window.append(contentsOf: samples)
            totalSamples += samples.count
        }
        audioLock.unlock()
    }

    func finish() async -> String {
        let task = audioLock.withLock { () -> Task<Void, Never>? in
            stopRequested = true
            return loopTask
        }
        await task?.value
        return confirmedText
    }

    func cancel() {
        audioLock.lock()
        cancelled = true
        let task = loopTask
        audioLock.unlock()
        task?.cancel()
    }

    private var isCancelled: Bool {
        audioLock.lock(); defer { audioLock.unlock() }
        return cancelled
    }

    // MARK: Loop

    private func run() async {
        if !engine.isLoaded {
            do { try await engine.load() } catch {
                // Nothing can be transcribed; still deliver an (empty) final update when finishing.
            }
        }
        let minNew = Int(config.minNewAudio * sampleRate)
        var lastPassTotal = 0
        var lastPassStart: UInt64 = 0
        while true {
            let (stop, cancelled, available) = audioLock.withLock { (stopRequested, self.cancelled, totalSamples) }
            if cancelled || Task.isCancelled { return }
            if stop { break }
            let now = DispatchTime.now().uptimeNanoseconds
            if available - lastPassTotal >= minNew,
               Double(now - lastPassStart) / 1e9 >= config.passInterval || lastPassStart == 0 {
                lastPassStart = now
                lastPassTotal = available
                await pass(final: false)
            } else {
                try? await Task.sleep(nanoseconds: 20_000_000)
            }
        }
        if isCancelled { return }
        await pass(final: true)
    }

    // MARK: Pass

    private func pass(final: Bool) async {
        let (audio, start) = audioLock.withLock { (window, windowStart) }

        let windowDuration = Double(audio.count) / sampleRate
        let spans = detector.speechSpans(in: audio)

        // Pure silence and nothing pending: skip Whisper entirely.
        if spans.isEmpty && tentative.isEmpty {
            if final {
                emit(committed: [], windowStart: start, final: true,
                     info: (.final, windowDuration, 0, 0))
                return
            }
            moveConfirmedToContext(count: confirmedInWindow.count)
            trim(keepingLast: 0.3, totalDuration: windowDuration)
            report(kind: .silence, windowDuration: windowDuration)
            return
        }

        // With no speech detected but words still pending, fall back to where speech was last seen
        // (the detector can flip on the same audio between passes).
        if let last = spans.last { lastSpeechEndAbs = start + Int(last.end * sampleRate) }
        let lastSpeechEnd = spans.last?.end
            ?? min(windowDuration, max(0, Double(lastSpeechEndAbs - start) / sampleRate))
        let silenceAfterSpeech = max(0, windowDuration - lastSpeechEnd)
        let paused = silenceAfterSpeech >= config.pauseToCommit
        let clipEnd = min(windowDuration, lastSpeechEnd + config.speechPad)
        let clipSamples = min(audio.count, Int(clipEnd * sampleRate))
        let clipEndAbs = start + clipSamples

        // No new speech since the last pass: the hypothesis would not change.
        if !final, let last = lastClipEnd, abs(last - clipEndAbs) < Int(0.1 * sampleRate) {
            if paused && !tentative.isEmpty {
                let words = tentative
                confirmedInWindow += words
                if let last = words.last { confirmedAudioEndAbs = max(confirmedAudioEndAbs, start + Int(last.end * sampleRate)) }
                tentative = []
                emit(committed: words, windowStart: start, final: false,
                     info: (.unchanged, windowDuration, clipEnd, 0))
            } else {
                report(kind: .unchanged, windowDuration: windowDuration)
            }
            if silenceAfterSpeech >= config.resetAfterSilence && tentative.isEmpty {
                trimAfterPause(clipEnd: clipEnd, windowDuration: windowDuration)
            } else if windowDuration > config.trimThreshold && tentative.isEmpty {
                trimAfterPause(clipEnd: clipEnd, windowDuration: windowDuration)
            }
            return
        }

        let clipped = Array(audio[0..<clipSamples])
        var transcribeTime = 0.0
        var hypothesis: (cleaned: [TranscriptSegment], words: [HypothesisWord], aligned: Int)?
        // A final pass that comes back garbled is retried once; a live one simply waits for the next pass.
        for _ in 0..<(final ? 2 : 1) {
            let began = DispatchTime.now().uptimeNanoseconds
            guard let segments = try? await engine.transcribe(clipped, language: language, prompt: makePrompt()) else { break }
            transcribeTime += Double(DispatchTime.now().uptimeNanoseconds - began) / 1e9
            if isCancelled { return }
            let cleaned = filter(segments, spans: spans, clipEnd: clipEnd)
            let words = TranscriptText.words(from: cleaned)
            let alignment = TranscriptText.align(confirmed: confirmedInWindow, in: words)
            let reliable = alignment.distance <= max(2, confirmedInWindow.count / 4)
            debugLog(String(format: "pass win=%.2f@%.2f clip=%.2f spans=%@ paused=%d | confirmedInWin=%d aligned=%d dist=%d%@ | hyp: %@",
                            windowDuration, Double(start) / sampleRate, clipEnd,
                            spans.map { String(format: "%.2f-%.2f", $0.start, $0.end) }.joined(separator: ","),
                            paused ? 1 : 0, confirmedInWindow.count, alignment.length, alignment.distance,
                            reliable ? "" : " UNRELIABLE",
                            cleaned.map { String(format: "[%.2f-%.2f]%@", $0.start, $0.end, $0.text) }.joined()))
            if reliable {
                hypothesis = (cleaned, words, alignment.length)
                break
            }
            unreliablePasses += 1
        }
        if hypothesis == nil, !final, unreliablePasses >= 3 {
            // Whisper keeps disagreeing with what is already typed: start over from the end of the
            // confirmed audio, so later passes cannot re-type it.
            debugLog("reset window after \(unreliablePasses) unreliable passes")
            moveConfirmedToContext(count: confirmedInWindow.count)
            trim(seconds: Double(confirmedAudioEndAbs - start) / sampleRate)
            unreliablePasses = 0
            lastClipEnd = nil
            return
        }

        guard let hypothesis else {
            // Whisper failed or the pass disagrees with what is already typed: keep state as it is.
            if final {
                let words = tentative
                tentative = []
                emit(committed: words, windowStart: start, final: true, info: (.final, windowDuration, clipEnd, transcribeTime))
            } else {
                report(kind: .transcribed, windowDuration: windowDuration, transcribeTime: transcribeTime)
            }
            return
        }
        unreliablePasses = 0
        lastClipEnd = clipEndAbs

        let (cleaned, words) = (hypothesis.cleaned, hypothesis.words)
        var aligned = hypothesis.aligned
        // Second safety net: never re-emit the last few words that were just confirmed.
        aligned += TranscriptText.repeatedHeadCount(confirmedTail: confirmedTail, new: Array(words[aligned...]))
        let rest = Array(words[aligned...])

        var commitCount: Int
        if final {
            commitCount = rest.count
        } else {
            commitCount = TranscriptText.commonPrefixCount(tentative, rest)
            if !paused {
                if config.settleEveryWord || commitCount == rest.count {
                    commitCount = max(0, commitCount - 1)
                }
                if config.settlePunctuation, commitCount > 0,
                   TranscriptText.endsWithPunctuation(rest[commitCount - 1].text)
                    || TranscriptText.endsWithPunctuation(tentative[commitCount - 1].text) {
                    commitCount -= 1
                }
            }
        }
        let committed = Array(rest[..<commitCount])
        // The record of confirmed words only ever grows here; it is never replaced by a new hypothesis.
        confirmedInWindow += committed
        if let last = committed.last { confirmedAudioEndAbs = max(confirmedAudioEndAbs, start + Int(last.end * sampleRate)) }
        tentative = Array(rest[commitCount...])
        let confirmedEnd = aligned + commitCount   // in `words` coordinates

        emit(committed: committed, windowStart: start, final: final,
             info: (final ? .final : .transcribed, windowDuration, clipEnd, transcribeTime))
        if final { return }

        if silenceAfterSpeech >= config.resetAfterSilence && tentative.isEmpty {
            trimAfterPause(clipEnd: clipEnd, windowDuration: windowDuration)
        } else if windowDuration > config.trimThreshold {
            if !trimAtSegmentBoundary(segments: cleaned, words: words, confirmedEnd: confirmedEnd, clipEnd: clipEnd),
               windowDuration > config.maxWindow {
                forceCommitAndTrim(segments: cleaned, words: words, confirmedEnd: confirmedEnd,
                                   windowStart: start, windowDuration: windowDuration, clipEnd: clipEnd)
            }
        }
    }

    // MARK: Filtering

    private func filter(_ segments: [TranscriptSegment], spans: [SpeechSpan], clipEnd: TimeInterval) -> [TranscriptSegment] {
        var result: [TranscriptSegment] = []
        for segment in segments {
            let text = TranscriptText.strippingAnnotations(segment.text)
            if TranscriptText.isNonSpeechAnnotation(text) { continue }
            if segment.start >= clipEnd { continue }
            // Generous margins: Whisper's segment times are approximate. When the detector found no speech
            // at all (we only got here because words are pending), it is not trusted for this check.
            let speech = spans.overlap(from: segment.start - 0.3, to: max(segment.end, segment.start) + 0.3)
            if !spans.isEmpty && speech < config.minSegmentSpeech { continue }
            let key = TranscriptText.phraseKey(text)
            if TranscriptText.silenceHallucinations.contains(key) && speech < 0.3 { continue }
            result.append(TranscriptSegment(text: text, start: segment.start, end: min(segment.end, clipEnd)))
        }
        return result
    }

    // MARK: Trimming

    /// After a pause with everything confirmed: drop the whole window up to the clipped speech end.
    private func trimAfterPause(clipEnd: TimeInterval, windowDuration: TimeInterval) {
        moveConfirmedToContext(count: confirmedInWindow.count)
        trim(seconds: min(clipEnd, windowDuration))
    }

    /// Trim at the end of the last segment whose words are all confirmed. Returns false if none qualifies.
    /// `confirmedEnd`: number of leading `words` that are confirmed.
    @discardableResult
    private func trimAtSegmentBoundary(segments: [TranscriptSegment], words: [HypothesisWord],
                                       confirmedEnd: Int, clipEnd: TimeInterval) -> Bool {
        guard !segments.isEmpty else { return false }
        var best: (segment: Int, wordCount: Int)?
        for k in segments.indices {
            let wordCount = words.firstIndex(where: { $0.segment > k }) ?? words.count
            guard wordCount > 0, wordCount <= confirmedEnd, segments[k].end <= clipEnd else { break }
            if words[wordCount - 1].segment == k { best = (k, wordCount) }
        }
        guard let best else { return false }
        var cut = segments[best.segment].end
        if best.segment + 1 < segments.count { cut = min(cut, segments[best.segment + 1].start) }
        guard cut > 0.5 else { return false }
        // Map the hypothesis words being cut to the recorded confirmed words they correspond to.
        let recorded = TranscriptText.align(confirmed: Array(words[..<best.wordCount]), in: confirmedInWindow).length
        moveConfirmedToContext(count: recorded)
        trim(seconds: cut)
        return true
    }

    /// Window too long without agreement: confirm the oldest audio outright and trim it.
    private func forceCommitAndTrim(segments: [TranscriptSegment], words: [HypothesisWord], confirmedEnd: Int,
                                    windowStart: Int, windowDuration: TimeInterval, clipEnd: TimeInterval) {
        let limit = windowDuration - 4
        // Prefer a segment boundary; with one segment spanning everything, use estimated word times.
        let wordCount: Int
        var cut: TimeInterval?
        if let k = segments.indices.last(where: { segments[$0].end <= limit }) {
            wordCount = words.firstIndex(where: { $0.segment > k }) ?? words.count
        } else if let last = words.indices.last(where: { words[$0].end <= limit }) {
            wordCount = last + 1
            cut = wordCount < words.count ? (words[last].end + words[wordCount].start) / 2 : words[last].end
        } else {
            return
        }
        var end = confirmedEnd
        if wordCount > confirmedEnd {
            let extra = Array(words[confirmedEnd..<wordCount])
            confirmedInWindow += extra
            if let last = extra.last { confirmedAudioEndAbs = max(confirmedAudioEndAbs, windowStart + Int(last.end * sampleRate)) }
            tentative = Array(words[wordCount...])
            end = wordCount
            emit(committed: extra, windowStart: windowStart, final: false,
                 info: (.transcribed, windowDuration, clipEnd, 0))
        }
        debugLog("force commit at window \(String(format: "%.2f", windowDuration))s")
        if let cut {
            let recorded = TranscriptText.align(confirmed: Array(words[..<end]), in: confirmedInWindow).length
            moveConfirmedToContext(count: recorded)
            trim(seconds: cut)
        } else {
            trimAtSegmentBoundary(segments: segments, words: words, confirmedEnd: end, clipEnd: clipEnd)
        }
    }

    private func moveConfirmedToContext(count: Int) {
        guard count > 0 else { return }
        let moved = Array(confirmedInWindow.prefix(count))
        confirmedInWindow.removeFirst(min(count, confirmedInWindow.count))
        contextBeforeWindow += TranscriptText.join(moved, after: contextBeforeWindow)
        if contextBeforeWindow.count > 1_000 { contextBeforeWindow = String(contextBeforeWindow.suffix(600)) }
    }

    private func trim(seconds: TimeInterval) {
        let count = Int(seconds * sampleRate)
        guard count > 0 else { return }
        debugLog(String(format: "trim %.2fs | context: …%@", seconds, String(contextBeforeWindow.suffix(60))))
        audioLock.lock()
        let n = min(count, window.count)
        window.removeFirst(n)
        windowStart += n
        audioLock.unlock()
    }

    private func trim(keepingLast keep: TimeInterval, totalDuration: TimeInterval) {
        if totalDuration > keep { trim(seconds: totalDuration - keep) }
    }

    // MARK: Prompt & output

    private func makePrompt() -> String? {
        var context = contextBeforeWindow
        if context.count > config.promptCharacters {
            context = String(context.suffix(config.promptCharacters))
            if let space = context.firstIndex(of: " ") { context = String(context[context.index(after: space)...]) }
        }
        let parts = [vocabulary, context].compactMap { $0 }.filter { !$0.isEmpty }
        return parts.isEmpty ? nil : parts.joined(separator: " ")
    }

    private func emit(committed: [HypothesisWord], windowStart: Int, final: Bool,
                      info: (kind: StreamingTranscriber.PassInfo.Kind, window: TimeInterval, transcribed: TimeInterval, time: TimeInterval)) {
        let newText = TranscriptText.join(committed, after: confirmedText)
        confirmedText += newText
        confirmedTail = Array((confirmedTail + committed).suffix(5))
        let tentativeText = final ? "" : TranscriptText.join(tentative, after: "")
        let offset = Double(windowStart) / sampleRate
        let passInfo = StreamingTranscriber.PassInfo(
            kind: info.kind, windowDuration: info.window, transcribedDuration: info.transcribed,
            transcribeTime: info.time, confirmed: committed.map { ($0.text, offset + $0.end) })
        if !final && newText.isEmpty && tentativeText == lastTentativeText {
            owner?.deliverInfoOnly(passInfo, generation: generation)
            return
        }
        lastTentativeText = tentativeText
        owner?.deliver(LiveUpdate(newlyConfirmed: newText, tentative: tentativeText), info: passInfo, generation: generation)
    }

    private func report(kind: StreamingTranscriber.PassInfo.Kind, windowDuration: TimeInterval, transcribeTime: TimeInterval = 0) {
        owner?.deliverInfoOnly(.init(kind: kind, windowDuration: windowDuration, transcribedDuration: 0,
                                     transcribeTime: transcribeTime, confirmed: []), generation: generation)
    }
}

extension StreamingTranscriber {
    fileprivate func deliverInfoOnly(_ info: PassInfo, generation: Int) {
        DispatchQueue.main.async { [weak self] in
            guard let self, self.isCurrent(generation) else { return }
            self.onPass?(info)
        }
    }
}

private let debugEnabled = ProcessInfo.processInfo.environment["SAYSO_DEBUG"] != nil

private func debugLog(_ message: @autoclosure () -> String) {
    guard debugEnabled else { return }
    FileHandle.standardError.write(Data(("  · " + message() + "\n").utf8))
}

/// Lazily loads and serializes access to the (non-thread-safe) speech detector.
final class LockedDetector: @unchecked Sendable {
    private let lock = NSLock()
    private let vadModelURL: URL?
    private var detector: SpeechDetecting?

    init(vadModelURL: URL?) {
        self.vadModelURL = vadModelURL
    }

    /// Silero when its model loads, else the energy gate. Called under `lock`.
    private func loaded() -> SpeechDetecting {
        if let detector { return detector }
        let made: SpeechDetecting = vadModelURL.flatMap { SileroSpeechDetector(modelURL: $0) } ?? EnergySpeechDetector()
        detector = made
        return made
    }

    func prepare() {
        lock.withLock { _ = loaded() }
    }

    var isSilero: Bool {
        lock.withLock { loaded() is SileroSpeechDetector }
    }

    func speechSpans(in samples: AudioSamples) -> [SpeechSpan] {
        lock.withLock { loaded().speechSpans(in: samples) }
    }
}
