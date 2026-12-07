import Foundation

// `sayso-cli selftest`: deterministic checks of the text utilities and of StreamingTranscriber's
// agreement / trimming / silence logic, using a scripted fake engine (no model needed).

private var failures = 0
private var passes = 0

private func expect(_ condition: Bool, _ name: String, _ detail: @autoclosure () -> String = "") {
    if condition {
        passes += 1
        print("PASS  \(name)")
    } else {
        failures += 1
        print("FAIL  \(name) \(detail())")
    }
}

// MARK: - Scripted engine

/// Speaks a fixed script. The audio is unique pseudo-random noise, so the engine can find where any
/// window starts in the stream and answer like Whisper would for that window.
private final class ScriptedEngine: TranscriptionEngine, @unchecked Sendable {
    struct Word { let text: String; let start: Double; let end: Double; let sentence: Int }

    let words: [Word]
    let audio: [Float]
    private var index: [UInt64: Int] = [:]
    private let lock = NSLock()
    private var calls = 0
    /// Call numbers (1-based) that return a garbled hypothesis: only the first segment of the window.
    var truncatedCalls: Set<Int> = []
    /// Call numbers that return nothing.
    var emptyCalls: Set<Int> = []
    /// Add a "Thank you." segment over trailing silence on every call.
    var hallucinateOnSilence = false

    var isLoaded: Bool { true }
    func load() async throws {}

    init(sentences: [String], wordDuration: Double = 0.35, sentenceGap: Double = 0.25,
         pauses: [Int: Double] = [:], lead: Double = 0.5, tail: Double = 1.0) {
        var words: [Word] = []
        var t = lead
        for (s, sentence) in sentences.enumerated() {
            let tokens = sentence.split(separator: " ")
            for (k, text) in tokens.enumerated() {
                let word = k == tokens.count - 1 ? text + "." : String(text)
                words.append(Word(text: word, start: t, end: t + wordDuration - 0.05, sentence: s))
                t += wordDuration
            }
            t += sentenceGap + (pauses[s] ?? 0)
        }
        self.words = words
        let total = Int((t + tail) * kWhisperSampleRate)
        var audio = [Float](repeating: 0, count: total)
        var state: UInt64 = 0x9E3779B97F4A7C15
        for i in 0..<total {
            state = state &* 6364136223846793005 &+ 1442695040888963407
            let noise = Float(Int64(bitPattern: state >> 11) % 2_000_001 - 1_000_000) / 1_000_000
            let time = Double(i) / kWhisperSampleRate
            let speaking = words.contains { time >= $0.start - 0.02 && time <= $0.end + 0.05 }
            audio[i] = noise * (speaking ? 0.3 : 0.0005)
        }
        self.audio = audio
        for i in 0..<(total - 1) { index[Self.key(audio[i], audio[i + 1])] = i }
    }

    static func key(_ a: Float, _ b: Float) -> UInt64 { UInt64(a.bitPattern) << 32 | UInt64(b.bitPattern) }

    var scriptText: String { words.map(\.text).joined(separator: " ") }

    func transcribe(_ samples: AudioSamples, language: String?, prompt: String?) async throws -> [TranscriptSegment] {
        let call: Int = lock.withLock { calls += 1; return calls }
        try await Task.sleep(nanoseconds: 15_000_000)
        guard samples.count > 1, let offsetIndex = index[Self.key(samples[0], samples[1])] else { return [] }
        if emptyCalls.contains(call) { return [] }
        let offset = Double(offsetIndex) / kWhisperSampleRate
        let end = offset + Double(samples.count) / kWhisperSampleRate
        // Words fully inside the window; a word cut by the window end comes out truncated.
        var visible: [(Word, String)] = []
        for word in words where word.start >= offset - 0.05 && word.start < end {
            if word.end <= end {
                visible.append((word, word.text))
            } else if end - word.start > 0.1 {
                visible.append((word, String(word.text.prefix(max(1, word.text.count / 2)))))
            }
        }
        var segments: [TranscriptSegment] = []
        var current: [(Word, String)] = []
        func flush() {
            guard let first = current.first, let last = current.last else { return }
            var texts = current.map(\.1)
            // Like Whisper: a hypothesis that ends mid-sentence still gets a period.
            if last.0.start == visible.last?.0.start,
               let tail = texts.last, !(tail.last.map { ".,!?".contains($0) } ?? false) {
                texts[texts.count - 1] = tail + "."
            }
            segments.append(TranscriptSegment(text: " " + texts.joined(separator: " "),
                                              start: max(0, first.0.start - offset), end: min(end, last.0.end) - offset))
            current = []
        }
        for item in visible {
            // Whisper starts a new segment at sentence ends, and every dozen words or so in long sentences.
            if let last = current.last, last.0.sentence != item.0.sentence || current.count >= 12 { flush() }
            current.append(item)
        }
        flush()
        if truncatedCalls.contains(call), segments.count > 1 { segments = [segments[0]] }
        if hallucinateOnSilence, let lastWord = visible.last?.0, end - lastWord.end > 1.0 {
            segments.append(TranscriptSegment(text: " Thank you.", start: lastWord.end - offset + 0.5, end: end - offset))
        }
        return segments
    }
}

// MARK: - Runner

@MainActor
private func runScenario(_ name: String, engine: ScriptedEngine, speed: Double = 4,
                         config: StreamingTranscriber.Configuration? = nil) async -> (text: String, typed: String) {
    var configuration = config ?? StreamingTranscriber.Configuration()
    configuration.passInterval = 0.5 / speed
    let transcriber = StreamingTranscriber(engine: engine, vadModelURL: nil, configuration: configuration)
    var typed = ""
    transcriber.onUpdate = { typed += $0.newlyConfirmed }
    transcriber.start(language: "en", vocabularyPrompt: nil)
    let chunk = Int(kWhisperSampleRate * 0.1)
    let begin = Date()
    var i = 0, n = 0
    while i < engine.audio.count {
        let piece = Array(engine.audio[i..<min(engine.audio.count, i + chunk)])
        transcriber.append(piece)
        i += chunk; n += 1
        let wait = begin.addingTimeInterval(Double(n) * 0.1 / speed).timeIntervalSinceNow
        if wait > 0 { try? await Task.sleep(nanoseconds: UInt64(wait * 1e9)) }
    }
    let text = await transcriber.finish()
    try? await Task.sleep(nanoseconds: 30_000_000)
    return (text, typed)
}

@MainActor
func runSelfTest() async -> Int32 {
    // Text utilities
    let w = TranscriptText.words(from: [TranscriptSegment(text: " Hello, world.", start: 0, end: 1)])
    expect(w.map(\.text) == ["Hello,", "world."], "split words")
    expect(TranscriptText.join(w, after: "") == "Hello, world.", "join: no leading space at start")
    expect(TranscriptText.join(w, after: "Hi.") == " Hello, world.", "join: leading space after text")
    let split = TranscriptText.words(from: [TranscriptSegment(text: " settings window", start: 0, end: 1),
                                            TranscriptSegment(text: ", add a history", start: 1, end: 2)])
    expect(TranscriptText.join(split, after: "") == "settings window, add a history", "segment-leading comma joins previous word",
           TranscriptText.join(split, after: ""))
    let cjk = TranscriptText.splitWords("你好世界。 OK")
    expect(cjk.map(\.text) == ["你", "好", "世", "界。", "OK"] && cjk.map(\.spaceBefore) == [true, false, false, false, true],
           "split CJK per character", "\(cjk)")
    let cjkWords = cjk.map { HypothesisWord(text: $0.text, spaceBefore: $0.spaceBefore, start: 0, end: 0, segment: 0) }
    expect(TranscriptText.join(cjkWords, after: "x") == " 你好世界。 OK", "join CJK without spaces")
    for annotation in ["[BLANK_AUDIO]", " (music)", "*sighs*", "♪♪", " [ Silence ]", "..."] {
        expect(TranscriptText.isNonSpeechAnnotation(annotation), "annotation dropped: \(annotation)")
    }
    expect(!TranscriptText.isNonSpeechAnnotation(" Thank you."), "real text kept")
    expect(TranscriptText.strippingAnnotations(" Hello [MUSIC] there") == " Hello there", "inline annotation stripped")
    func ws(_ s: String) -> [HypothesisWord] {
        s.split(separator: " ").map { HypothesisWord(text: String($0), spaceBefore: true, start: 0, end: 0, segment: 0) }
    }
    expect(TranscriptText.align(confirmed: ws("a b c"), in: ws("a b c d e")).length == 3, "align exact")
    expect(TranscriptText.align(confirmed: ws("a b c"), in: ws("A, b x d")).length == 3, "align with substitution")
    expect(TranscriptText.align(confirmed: ws("a b c d"), in: ws("a c d e")).length == 3, "align with dropped word")
    expect(TranscriptText.align(confirmed: ws("a b c d e f"), in: ws("a b")).distance == 4, "garbled short pass has large distance")
    expect(TranscriptText.repeatedHeadCount(confirmedTail: ws("x after that we will"), new: ws("that we will polish")) == 3,
           "repeat guard")
    expect(TranscriptText.repeatedHeadCount(confirmedTail: ws("very"), new: ws("very good")) == 0, "single-word repeat allowed")

    let sentences = [
        "Good morning everyone and welcome to the weekly planning meeting",
        "Today we will review the dictation feature and the release plan for the next quarter",
        "The first milestone is a personal build that works in every app on the Mac",
        "After that we will polish the settings window and add a history of recent transcripts",
        "Finally we will prepare a signed release and collect feedback from testers",
    ]
    let expected = sentences.map { $0 + "." }.joined(separator: " ")

    // 1. Clean run: long continuous speech (window trimming kicks in).
    do {
        let engine = ScriptedEngine(sentences: sentences)
        let (text, typed) = await runScenario("clean", engine: engine)
        expect(text == expected, "clean: exact text", "\n   got: \(text)\n  want: \(expected)")
        expect(typed == text, "clean: typed deltas == finish() text")
    }
    // 2. Garbled passes (truncated to one segment, empty) must not duplicate or drop words.
    do {
        let engine = ScriptedEngine(sentences: sentences)
        engine.truncatedCalls = [12, 13, 30, 47, 48, 49]
        engine.emptyCalls = [20, 60]
        let (text, typed) = await runScenario("garbled", engine: engine)
        expect(text == expected, "garbled passes: exact text", "\n   got: \(text)\n  want: \(expected)")
        expect(typed == text, "garbled passes: typed deltas == finish() text")
    }
    // 3. Long pause with a hallucination over the silence.
    do {
        let engine = ScriptedEngine(sentences: sentences, pauses: [1: 6.0, 3: 1.5])
        engine.hallucinateOnSilence = true
        let (text, typed) = await runScenario("pause", engine: engine)
        expect(text == expected, "pause + hallucination: exact text", "\n   got: \(text)\n  want: \(expected)")
        expect(typed == text, "pause: typed deltas == finish() text")
    }
    // 4. One long sentence (no segment boundaries) with low trim/cap thresholds.
    do {
        let engine = ScriptedEngine(sentences: [sentences.joined(separator: " ")], wordDuration: 0.3)
        var config = StreamingTranscriber.Configuration()
        config.trimThreshold = 8
        config.maxWindow = 12
        let (text, typed) = await runScenario("cap", engine: engine, config: config)
        let want = sentences.joined(separator: " ") + "."
        expect(text == want, "single long sentence: exact text", "\n   got: \(text)\n  want: \(want)")
        expect(typed == text, "single long sentence: typed deltas == finish() text")
    }
    // 5. Finish without audio, cancel stops updates.
    do {
        let engine = ScriptedEngine(sentences: ["hello there"])
        let transcriber = StreamingTranscriber(engine: engine, vadModelURL: nil)
        transcriber.start(language: nil, vocabularyPrompt: nil)
        let text = await transcriber.finish()
        expect(text == "", "finish with no audio returns empty text")

        var updatesAfterCancel = 0
        var cancelled = false
        transcriber.onUpdate = { _ in if cancelled { updatesAfterCancel += 1 } }
        transcriber.start(language: nil, vocabularyPrompt: nil)
        transcriber.append(Array(engine.audio.prefix(Int(kWhisperSampleRate))))
        try? await Task.sleep(nanoseconds: 100_000_000)
        transcriber.cancel()
        cancelled = true
        transcriber.append(Array(engine.audio.dropFirst(Int(kWhisperSampleRate))))
        try? await Task.sleep(nanoseconds: 1_200_000_000)
        expect(updatesAfterCancel == 0, "no updates after cancel()")
        let afterCancel = await transcriber.finish()
        expect(afterCancel == "", "finish() after cancel() returns empty")
    }

    print("\n\(passes) passed, \(failures) failed")
    return failures == 0 ? 0 : 1
}
