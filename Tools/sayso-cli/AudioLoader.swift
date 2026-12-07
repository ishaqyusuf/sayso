import AVFoundation
import Foundation

enum AudioLoader {
    enum LoadError: LocalizedError {
        case conversion(String)
        var errorDescription: String? {
            switch self { case .conversion(let message): return "Audio conversion failed: \(message)" }
        }
    }

    /// Reads any file AVFoundation understands and returns 16 kHz mono Float32 samples.
    static func load16kMono(_ url: URL) throws -> [Float] {
        let file = try AVAudioFile(forReading: url)
        let inputFormat = file.processingFormat
        let frameCount = AVAudioFrameCount(file.length)
        guard let input = AVAudioPCMBuffer(pcmFormat: inputFormat, frameCapacity: max(1, frameCount)) else {
            throw LoadError.conversion("cannot allocate input buffer")
        }
        try file.read(into: input)

        guard let outputFormat = AVAudioFormat(commonFormat: .pcmFormatFloat32, sampleRate: kWhisperSampleRate,
                                               channels: 1, interleaved: false),
              let converter = AVAudioConverter(from: inputFormat, to: outputFormat) else {
            throw LoadError.conversion("unsupported format \(inputFormat)")
        }
        let ratio = kWhisperSampleRate / inputFormat.sampleRate
        let capacity = AVAudioFrameCount(Double(input.frameLength) * ratio) + 4_096
        guard let output = AVAudioPCMBuffer(pcmFormat: outputFormat, frameCapacity: capacity) else {
            throw LoadError.conversion("cannot allocate output buffer")
        }
        var consumed = false
        var conversionError: NSError?
        let status = converter.convert(to: output, error: &conversionError) { _, outStatus in
            if consumed {
                outStatus.pointee = .endOfStream
                return nil
            }
            consumed = true
            outStatus.pointee = .haveData
            return input
        }
        if status == .error { throw LoadError.conversion(conversionError?.localizedDescription ?? "unknown") }
        guard let channel = output.floatChannelData?[0] else { return [] }
        return Array(UnsafeBufferPointer(start: channel, count: Int(output.frameLength)))
    }
}
