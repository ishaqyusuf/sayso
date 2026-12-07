import Foundation
import whisper

/// A span of speech in seconds, relative to the analysed buffer.
struct SpeechSpan: Equatable, Sendable {
    var start: TimeInterval
    var end: TimeInterval
    var duration: TimeInterval { end - start }
}

/// Finds speech in 16 kHz mono audio. Implementations are not thread-safe; use one per transcriber.
protocol SpeechDetecting: AnyObject {
    func speechSpans(in samples: AudioSamples) -> [SpeechSpan]
}

extension Array where Element == SpeechSpan {
    /// Seconds of speech inside [start, end].
    func overlap(from start: TimeInterval, to end: TimeInterval) -> TimeInterval {
        reduce(0) { total, span in total + Swift.max(0, Swift.min(end, span.end) - Swift.max(start, span.start)) }
    }
}

/// Silero VAD through whisper.cpp's VAD API (CPU, ~1 ms per second of audio).
final class SileroSpeechDetector: SpeechDetecting {
    private let context: OpaquePointer
    private var params: whisper_vad_params

    init?(modelURL: URL, threshold: Float = 0.4) {
        WhisperLogging.configure()
        var cparams = whisper_vad_default_context_params()
        cparams.n_threads = 2
        cparams.use_gpu = false
        guard ModelLocator.exists(at: modelURL),
              let ctx = whisper_vad_init_from_file_with_params(modelURL.path, cparams) else { return nil }
        context = ctx
        params = whisper_vad_default_params()
        params.threshold = threshold
        params.min_speech_duration_ms = 120
        params.min_silence_duration_ms = 150
        params.speech_pad_ms = 60
        params.max_speech_duration_s = Float.greatestFiniteMagnitude
    }

    deinit { whisper_vad_free(context) }

    func speechSpans(in samples: AudioSamples) -> [SpeechSpan] {
        guard samples.count >= 512 else { return [] }
        let segments: OpaquePointer? = samples.withUnsafeBufferPointer { buffer in
            whisper_vad_segments_from_samples(context, params, buffer.baseAddress, Int32(buffer.count))
        }
        guard let segments else { return [] }
        defer { whisper_vad_free_segments(segments) }
        let duration = Double(samples.count) / kWhisperSampleRate
        var spans: [SpeechSpan] = []
        for i in 0..<whisper_vad_segments_n_segments(segments) {
            // whisper.cpp reports VAD segment times in centiseconds.
            let t0 = Double(whisper_vad_segments_get_segment_t0(segments, i)) / 100
            let t1 = Double(whisper_vad_segments_get_segment_t1(segments, i)) / 100
            let span = SpeechSpan(start: max(0, t0), end: min(duration, t1))
            if span.duration > 0 { spans.append(span) }
        }
        return spans
    }
}

/// Energy gate used when the Silero model is missing: 20 ms frames above an adaptive noise floor.
/// The floor is remembered across calls and only rises slowly, so long stretches of continuous speech
/// are not mistaken for background noise.
final class EnergySpeechDetector: SpeechDetecting {
    var absoluteThreshold: Float = 0.006
    var noiseMultiplier: Float = 3.0
    private var noiseFloor: Float?

    func speechSpans(in samples: AudioSamples) -> [SpeechSpan] {
        let frame = Int(kWhisperSampleRate * 0.02)
        guard samples.count >= frame else { return [] }
        var levels: [Float] = []
        levels.reserveCapacity(samples.count / frame)
        var index = 0
        while index + frame <= samples.count {
            var sum: Float = 0
            for i in index..<(index + frame) { sum += samples[i] * samples[i] }
            levels.append((sum / Float(frame)).squareRoot())
            index += frame
        }
        let sorted = levels.sorted()
        let quietest = sorted[sorted.count / 10]
        // Start from at most a quiet-room level; afterwards follow drops at once and rises slowly (2% per call).
        let floor = min(quietest, (noiseFloor ?? 0.01) * 1.02)
        noiseFloor = floor
        let threshold = max(absoluteThreshold, floor * noiseMultiplier)

        var spans: [SpeechSpan] = []
        var spanStart: Int?
        var lastSpeech = -100
        for (i, level) in levels.enumerated() {
            if level > threshold {
                if spanStart == nil { spanStart = i }
                lastSpeech = i
            } else if let start = spanStart, i - lastSpeech > 15 { // 300 ms of quiet closes a span
                spans.append(SpeechSpan(start: Double(start) * 0.02, end: Double(lastSpeech + 1) * 0.02))
                spanStart = nil
            }
        }
        if let start = spanStart {
            spans.append(SpeechSpan(start: Double(start) * 0.02, end: Double(lastSpeech + 1) * 0.02))
        }
        // Ignore clicks shorter than 100 ms.
        return spans.filter { $0.duration >= 0.1 }
    }
}
