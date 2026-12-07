import AVFoundation

enum AudioRecorderError: LocalizedError {
    case noInputDevice
    case converterUnavailable

    var errorDescription: String? {
        switch self {
        case .noInputDevice: return "No microphone is available."
        case .converterUnavailable: return "Couldn't convert microphone audio to 16 kHz."
        }
    }
}

/// Captures the default microphone and delivers 16 kHz mono Float32 chunks.
/// Callbacks run on the audio thread; hop to main yourself for UI work.
final class AudioRecorder {
    /// 16 kHz mono samples, roughly every 20–60 ms.
    var onSamples: ((AudioSamples) -> Void)?
    /// RMS level of the latest chunk, 0...1.
    var onLevel: ((Float) -> Void)?

    private let engine = AVAudioEngine()
    private var converter: AVAudioConverter?
    private let outFormat = AVAudioFormat(
        commonFormat: .pcmFormatFloat32,
        sampleRate: kWhisperSampleRate,
        channels: 1,
        interleaved: false
    )!
    private(set) var isRunning = false

    func start() throws {
        guard !isRunning else { return }
        let input = engine.inputNode
        let inFormat = input.outputFormat(forBus: 0)
        guard inFormat.sampleRate > 0, inFormat.channelCount > 0 else { throw AudioRecorderError.noInputDevice }
        guard let converter = AVAudioConverter(from: inFormat, to: outFormat) else {
            throw AudioRecorderError.converterUnavailable
        }
        self.converter = converter

        input.installTap(onBus: 0, bufferSize: 1024, format: inFormat) { [weak self] buffer, _ in
            self?.process(buffer)
        }
        engine.prepare()
        do {
            try engine.start()
        } catch {
            input.removeTap(onBus: 0)
            throw error
        }
        isRunning = true
    }

    func stop() {
        guard isRunning else { return }
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        converter = nil
        isRunning = false
    }

    private func process(_ buffer: AVAudioPCMBuffer) {
        guard let converter, buffer.frameLength > 0 else { return }
        let ratio = outFormat.sampleRate / buffer.format.sampleRate
        let capacity = AVAudioFrameCount(Double(buffer.frameLength) * ratio + 64)
        guard let out = AVAudioPCMBuffer(pcmFormat: outFormat, frameCapacity: capacity) else { return }

        var consumed = false
        var error: NSError?
        let status = converter.convert(to: out, error: &error) { _, inputStatus in
            if consumed {
                inputStatus.pointee = .noDataNow
                return nil
            }
            consumed = true
            inputStatus.pointee = .haveData
            return buffer
        }
        guard status != .error, let channel = out.floatChannelData, out.frameLength > 0 else { return }

        let samples = Array(UnsafeBufferPointer(start: channel[0], count: Int(out.frameLength)))
        var sum: Float = 0
        for s in samples { sum += s * s }
        let rms = (sum / Float(samples.count)).squareRoot()

        onLevel?(min(1, rms * 8))
        onSamples?(samples)
    }
}
