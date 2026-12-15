import AVFoundation
import Speech

typealias Inputs = AsyncThrowingStream<AnalyzerInput, Error>

// Convert each buffer once. The tap never waits for the recognizer or writes audio to disk.
final class AudioFeed {
    let converter: AVAudioConverter
    let output: Inputs.Continuation
    init(from: AVAudioFormat, to: AVAudioFormat, output: Inputs.Continuation) throws {
        guard from.sampleRate > 0, from.channelCount > 0,
              let converter = AVAudioConverter(from: from, to: to) else {
            throw Failure("无法使用当前音频输入格式，请检查麦克风设备。")
        }
        self.converter = converter
        self.output = output
    }
    func append(_ input: AVAudioPCMBuffer) {
        let format = converter.outputFormat
        let count = ceil(Double(input.frameLength) * format.sampleRate / input.format.sampleRate)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: UInt32(count) + 64) else {
            output.finish(throwing: Failure("无法分配音频缓冲区。"))
            return
        }
        var supplied = false
        var error: NSError?
        let status = converter.convert(to: buffer, error: &error) { _, state in
            if supplied { state.pointee = .noDataNow; return nil }
            supplied = true
            state.pointee = .haveData
            return input
        }
        if status == .error {
            output.finish(throwing: error ?? Failure("音频转换失败。"))
        } else if buffer.frameLength > 0 {
            output.yield(AnalyzerInput(buffer: buffer))
        }
    }
}

// File mode exercises the same streaming conversion and detection, without opening the mic.
func playFile(_ file: AVAudioFile, into feed: AudioFeed) async throws {
    let format = file.processingFormat
    let frames = AVAudioFrameCount(format.sampleRate / 10)
    guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames) else {
        throw Failure("无法读取测试音频。")
    }
    while file.framePosition < file.length {
        try file.read(into: buffer)
        if buffer.frameLength == 0 { break }
        feed.append(buffer)
        try await Task.sleep(for: .milliseconds(100))
    }
    feed.output.finish()
}
