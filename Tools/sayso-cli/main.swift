import Foundation

// sayso-cli — headless harness for the Sayso transcription engine.
//
//   sayso-cli transcribe <audio> [--model path] [--lang xx] [--prompt text] [--server url]
//   sayso-cli live <audio> [--speed 1.0] [--model path] [--lang xx] [--prompt text] [--server url]
//                          [--vad path|none] [--quiet]

let usage = """
usage:
  sayso-cli selftest
  sayso-cli transcribe <audio> [--model path] [--lang xx] [--prompt text] [--server url]
  sayso-cli live <audio> [--speed 1.0] [--model path] [--lang xx] [--prompt text] [--server url]
                         [--vad path|none] [--quiet]

  --model   ggml model (default: \(ModelLocator.defaultModelURL.path))
  --lang    language code, or "auto" (default: en)
  --server  use a whisper-server at this base URL instead of the embedded engine
  --speed   live mode: feed audio this many times faster than real time
  --vad     live mode: Silero model path, or "none" for the energy gate
  --no-fallback  disable Whisper's temperature fallback (deterministic, never slow passes)
  --audio-ctx  shrink Whisper's encoder context to the buffer length (faster, slightly less accurate)
"""

struct Options {
    var command = ""
    var audioPath = ""
    var model: URL = ModelLocator.defaultModelURL
    var language: String? = "en"
    var prompt: String?
    var server: URL?
    var speed = 1.0
    var vad: URL? = ModelLocator.vadModelURL
    var quiet = false
    var scaleAudioContext = false
    var temperatureFallback = true
}

func fail(_ message: String) -> Never {
    FileHandle.standardError.write(Data((message + "\n").utf8))
    exit(1)
}

func parseOptions() -> Options {
    var options = Options()
    var args = Array(CommandLine.arguments.dropFirst())
    guard args.count >= 2 else { fail(usage) }
    options.command = args.removeFirst()
    options.audioPath = args.removeFirst()
    while !args.isEmpty {
        let flag = args.removeFirst()
        func value() -> String {
            guard !args.isEmpty else { fail("missing value for \(flag)\n\n\(usage)") }
            return args.removeFirst()
        }
        switch flag {
        case "--model": options.model = URL(fileURLWithPath: (value() as NSString).expandingTildeInPath)
        case "--lang": let v = value(); options.language = v == "auto" ? nil : v
        case "--prompt": options.prompt = value()
        case "--server": options.server = URL(string: value())
        case "--speed": options.speed = max(0.05, Double(value()) ?? 1)
        case "--vad": let v = value(); options.vad = v == "none" ? nil : URL(fileURLWithPath: (v as NSString).expandingTildeInPath)
        case "--quiet": options.quiet = true
        case "--audio-ctx": options.scaleAudioContext = true
        case "--no-fallback": options.temperatureFallback = false
        default: fail("unknown option \(flag)\n\n\(usage)")
        }
    }
    return options
}

func now() -> Double { Double(DispatchTime.now().uptimeNanoseconds) / 1e9 }

func makeEngine(_ options: Options) -> TranscriptionEngine {
    if let server = options.server { return HTTPServerEngine(baseURL: server) }
    var engineOptions = WhisperCppEngine.Options()
    engineOptions.scaleAudioContext = options.scaleAudioContext
    engineOptions.temperatureFallback = options.temperatureFallback
    return WhisperCppEngine(modelURL: options.model, options: engineOptions)
}

func formatTime(_ t: Double) -> String { String(format: "%6.2fs", t) }

// MARK: - transcribe

func runTranscribe(_ options: Options, samples: [Float]) async throws {
    let duration = Double(samples.count) / kWhisperSampleRate
    let engine = makeEngine(options)
    let t0 = now()
    try await engine.load()
    let loadTime = now() - t0

    let t1 = now()
    let segments = try await engine.transcribe(samples, language: options.language, prompt: options.prompt)
    let elapsed = now() - t1

    for segment in segments {
        print("[\(formatTime(segment.start)) → \(formatTime(segment.end))] \(segment.text)")
    }
    let text = segments.map(\.text).joined().trimmingCharacters(in: .whitespacesAndNewlines)
    print("\n\(text)\n")
    print(String(format: "audio %.2fs | load %.2fs | transcribe %.2fs | RTF %.3f",
                 duration, loadTime, elapsed, elapsed / max(duration, 0.001)))
}

// MARK: - live

@MainActor
final class LiveStats {
    var passes = 0
    var transcribedPasses = 0
    var transcribeTime = 0.0
    var transcribedAudio = 0.0
    var maxPass = 0.0
    var skippedSilence = 0
    var skippedUnchanged = 0
    var latencies: [Double] = []
    var typed = ""
    var updates = 0
}

@MainActor
func runLive(_ options: Options, samples: [Float]) async throws {
    let duration = Double(samples.count) / kWhisperSampleRate
    let engine = makeEngine(options)
    let t0 = now()
    try await engine.load()
    let loadTime = now() - t0

    let transcriber = StreamingTranscriber(engine: engine, vadModelURL: options.vad)
    let stats = LiveStats()
    var streamStart = 0.0
    let speed = options.speed
    let quiet = options.quiet

    transcriber.onPass = { info in
        stats.passes += 1
        switch info.kind {
        case .silence: stats.skippedSilence += 1
        case .unchanged: stats.skippedUnchanged += 1
        case .transcribed, .final: break
        }
        if info.transcribeTime > 0 {
            stats.transcribedPasses += 1
            stats.transcribeTime += info.transcribeTime
            stats.transcribedAudio += info.transcribedDuration
            stats.maxPass = max(stats.maxPass, info.transcribeTime)
        }
        let wall = now()
        for word in info.confirmed {
            // When the end of the word was "spoken" (fed) vs. when it was confirmed.
            let spokenAt = streamStart + word.streamEnd / speed
            stats.latencies.append(wall - spokenAt)
        }
    }
    transcriber.onUpdate = { update in
        stats.updates += 1
        stats.typed += update.newlyConfirmed
        guard !quiet else { return }
        let t = now() - streamStart
        if !update.newlyConfirmed.isEmpty {
            print("[\(formatTime(t))] +\"\(update.newlyConfirmed)\"   ~ \(update.tentative)")
        } else {
            print("[\(formatTime(t))]                ~ \(update.tentative)")
        }
        fflush(stdout)
    }

    print(String(format: "live: %.1fs of audio at %.2fx, VAD: %@, model loaded in %.2fs",
                 duration, speed, transcriber.usesSileroVAD ? "Silero" : "energy gate", loadTime))
    transcriber.start(language: options.language, vocabularyPrompt: options.prompt)
    streamStart = now()

    let chunk = Int(kWhisperSampleRate * 0.1)
    var index = 0
    var chunkNumber = 0
    while index < samples.count {
        let end = min(samples.count, index + chunk)
        let piece = Array(samples[index..<end])
        // Feed from a background thread, like the audio tap does.
        await Task.detached { transcriber.append(piece) }.value
        index = end
        chunkNumber += 1
        let due = streamStart + Double(chunkNumber) * 0.1 / speed
        let wait = due - now()
        if wait > 0 { try await Task.sleep(nanoseconds: UInt64(wait * 1e9)) }
    }
    let audioDone = now()
    let text = await transcriber.finish()
    let finishTime = now() - audioDone
    // Let the final main-queue updates drain.
    try await Task.sleep(nanoseconds: 50_000_000)

    print("\n=== final text ===\n\(text)\n")
    if stats.typed != text { print("WARNING: concatenated deltas differ from finish() text") }
    let meanLatency = stats.latencies.isEmpty ? 0 : stats.latencies.reduce(0, +) / Double(stats.latencies.count)
    let sorted = stats.latencies.sorted()
    let p90 = sorted.isEmpty ? 0 : sorted[min(sorted.count - 1, Int(Double(sorted.count) * 0.9))]
    let avgPass = stats.transcribedPasses == 0 ? 0 : stats.transcribeTime / Double(stats.transcribedPasses)
    let avgWindow = stats.transcribedPasses == 0 ? 0 : stats.transcribedAudio / Double(stats.transcribedPasses)
    print("=== stats ===")
    print(String(format: "audio %.2fs | model load %.2fs | passes %d (whisper %d, silence-skipped %d, unchanged %d)",
                 duration, loadTime, stats.passes, stats.transcribedPasses, stats.skippedSilence, stats.skippedUnchanged))
    print(String(format: "avg pass %.3fs (max %.3fs) over avg %.2fs window | per-pass RTF %.3f | compute/audio %.3f",
                 avgPass, stats.maxPass, avgWindow, avgPass / max(avgWindow, 0.001),
                 stats.transcribeTime / max(duration / speed, 0.001)))
    print(String(format: "confirm latency (word end → confirmed): mean %.2fs, p90 %.2fs over %d words | finish() took %.2fs",
                 meanLatency, p90, stats.latencies.count, finishTime))
}

// MARK: - main

// Test builds linked against Homebrew's whisper.cpp use dynamically loaded ggml backends, which must be
// loaded explicitly. The vendored xcframework links its backends statically and never needs this.
if ProcessInfo.processInfo.environment["SAYSO_LOAD_GGML_BACKENDS"] != nil,
   let symbol = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "ggml_backend_load_all") {
    typealias LoadAll = @convention(c) () -> Void
    unsafeBitCast(symbol, to: LoadAll.self)()
}

if CommandLine.arguments.dropFirst().first == "selftest" {
    Task { @MainActor in exit(await runSelfTest()) }
    dispatchMain()
}

let options = parseOptions()
let audioURL = URL(fileURLWithPath: (options.audioPath as NSString).expandingTildeInPath)
let samples: [Float]
do {
    samples = try AudioLoader.load16kMono(audioURL)
} catch {
    fail("cannot read \(audioURL.path): \(error.localizedDescription)")
}

Task { @MainActor in
    do {
        switch options.command {
        case "transcribe": try await runTranscribe(options, samples: samples)
        case "live": try await runLive(options, samples: samples)
        default: fail(usage)
        }
        exit(0)
    } catch {
        fail("error: \(error.localizedDescription)")
    }
}
dispatchMain()
