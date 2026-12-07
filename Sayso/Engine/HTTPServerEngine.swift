import Foundation

/// Sends audio to a whisper.cpp `whisper-server` (`POST {baseURL}/inference`) — the "use my own server" setting.
final class HTTPServerEngine: TranscriptionEngine, @unchecked Sendable {
    let baseURL: URL
    let timeout: TimeInterval
    private let session: URLSession
    private let lock = NSLock()
    private var _loaded = false

    /// - Parameter baseURL: e.g. `http://127.0.0.1:8080` (a trailing `/inference` is accepted too).
    init(baseURL: URL, timeout: TimeInterval = 60) {
        var url = baseURL
        if url.lastPathComponent == "inference" { url.deleteLastPathComponent() }
        self.baseURL = url
        self.timeout = timeout
        let configuration = URLSessionConfiguration.ephemeral
        configuration.timeoutIntervalForRequest = timeout
        configuration.waitsForConnectivity = false
        self.session = URLSession(configuration: configuration)
    }

    var inferenceURL: URL { baseURL.appendingPathComponent("inference") }

    var isLoaded: Bool {
        lock.lock(); defer { lock.unlock() }
        return _loaded
    }

    /// Checks that the server answers (any HTTP response counts).
    func load() async throws {
        var request = URLRequest(url: baseURL)
        request.httpMethod = "GET"
        request.timeoutInterval = 5
        do {
            let (_, response) = try await session.data(for: request)
            guard response is HTTPURLResponse else { throw EngineError.server("No HTTP response from \(baseURL.absoluteString)") }
        } catch let error as EngineError {
            throw error
        } catch {
            throw EngineError.server("Cannot reach \(baseURL.absoluteString): \(error.localizedDescription)")
        }
        lock.withLock { _loaded = true }
    }

    func transcribe(_ samples: AudioSamples, language: String?, prompt: String?) async throws -> [TranscriptSegment] {
        let boundary = "sayso-\(UUID().uuidString)"
        var body = Data()
        func field(_ name: String, _ value: String) {
            body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"\(name)\"\r\n\r\n\(value)\r\n")
        }
        body.append("--\(boundary)\r\nContent-Disposition: form-data; name=\"file\"; filename=\"audio.wav\"\r\nContent-Type: audio/wav\r\n\r\n")
        body.append(WAVEncoder.encode(samples, sampleRate: Int(kWhisperSampleRate)))
        body.append("\r\n")
        field("response_format", "verbose_json")
        field("temperature", "0.0")
        field("temperature_inc", "0.2")
        field("language", WhisperCppEngine.normalizedLanguage(language))
        if let prompt, !prompt.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
            field("prompt", prompt)
        }
        body.append("--\(boundary)--\r\n")

        var request = URLRequest(url: inferenceURL)
        request.httpMethod = "POST"
        request.setValue("multipart/form-data; boundary=\(boundary)", forHTTPHeaderField: "Content-Type")
        request.timeoutInterval = timeout

        let data: Data
        let response: URLResponse
        do {
            (data, response) = try await session.upload(for: request, from: body)
        } catch {
            throw EngineError.server(error.localizedDescription)
        }
        guard let http = response as? HTTPURLResponse else { throw EngineError.server("No HTTP response") }
        guard (200..<300).contains(http.statusCode) else {
            let message = String(data: data.prefix(300), encoding: .utf8) ?? ""
            throw EngineError.server("HTTP \(http.statusCode) \(message)")
        }
        lock.withLock { _loaded = true }
        return try Self.parse(data)
    }

    /// Accepts whisper-server's `verbose_json` (segments with start/end in seconds) and plain `json` ({"text": …}).
    static func parse(_ data: Data) throws -> [TranscriptSegment] {
        struct Segment: Decodable { let text: String; let start: Double?; let end: Double? }
        struct Response: Decodable { let text: String?; let segments: [Segment]?; let error: String? }
        let decoded: Response
        do {
            decoded = try JSONDecoder().decode(Response.self, from: data)
        } catch {
            throw EngineError.server("Unexpected response: \(String(data: data.prefix(200), encoding: .utf8) ?? "")")
        }
        if let error = decoded.error { throw EngineError.server(error) }
        if let segments = decoded.segments {
            return segments.map { TranscriptSegment(text: $0.text, start: $0.start ?? 0, end: $0.end ?? $0.start ?? 0) }
        }
        if let text = decoded.text { return [TranscriptSegment(text: text, start: 0, end: 0)] }
        return []
    }
}

enum WAVEncoder {
    /// 16-bit PCM mono WAV.
    static func encode(_ samples: AudioSamples, sampleRate: Int) -> Data {
        let dataSize = samples.count * 2
        var data = Data(capacity: 44 + dataSize)
        func u32(_ v: UInt32) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        func u16(_ v: UInt16) { withUnsafeBytes(of: v.littleEndian) { data.append(contentsOf: $0) } }
        data.append(contentsOf: Array("RIFF".utf8)); u32(UInt32(36 + dataSize))
        data.append(contentsOf: Array("WAVE".utf8))
        data.append(contentsOf: Array("fmt ".utf8)); u32(16); u16(1); u16(1)
        u32(UInt32(sampleRate)); u32(UInt32(sampleRate * 2)); u16(2); u16(16)
        data.append(contentsOf: Array("data".utf8)); u32(UInt32(dataSize))
        var pcm = [Int16](repeating: 0, count: samples.count)
        for (i, sample) in samples.enumerated() {
            pcm[i] = Int16(max(-1, min(1, sample)) * Float(Int16.max))
        }
        pcm.withUnsafeBytes { raw in
            if Int16(1).littleEndian == 1 { data.append(contentsOf: raw) }
        }
        return data
    }
}

private extension Data {
    mutating func append(_ string: String) { append(contentsOf: Array(string.utf8)) }
}
