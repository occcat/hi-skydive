import AVFoundation
import Speech
import WakeCore

private let english = Locale(identifier: "en_US")

func hasEnglishModel() async -> Bool {
    await DictationTranscriber.installedLocales.contains { $0.identifier.replacingOccurrences(of: "-", with: "_") == english.identifier }
}

// A final result may include several utterances. A pause separates prior speech.
private func matches(_ result: DictationTranscriber.Result) -> Bool {
    if isWakePhrase(String(result.text.characters)) { return true }
    guard result.isFinal else { return false }
    var last = ""
    var previousEnd = 0.0
    for run in result.text.runs {
        guard let timing = run.audioTimeRange else { return false }
        if timing.start.seconds - previousEnd > 0.65 { last = "" }
        last += result.text[run.range].characters
        previousEnd = timing.end.seconds
    }
    return isWakePhrase(last)
}

enum Detection {
    case match, noMatch, paused
}

func recognize(file url: URL?, pause: @escaping @MainActor () throws -> Bool = { false },
               ready: @MainActor () -> Void = {}) async throws -> Detection {
    let module = DictationTranscriber(locale: english, contentHints: [.farField],
        transcriptionOptions: [], reportingOptions: [.volatileResults, .frequentFinalization],
        attributeOptions: [.audioTimeRange])
    guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [module]) else {
        throw Failure("没有可用的 en_US 识别格式。")
    }
    let analyzer = SpeechAnalyzer(modules: [module])
    let context = AnalysisContext()
    context.contextualStrings[.general] = ["Hi Skydive", "Skydive"]
    try await analyzer.setContext(context)
    try await analyzer.prepareToAnalyze(in: format)

    if url == nil {
        do {
            try Task.checkCancellation()
            if try await pause() {
                await analyzer.cancelAndFinishNow()
                return .paused
            }
        } catch {
            await analyzer.cancelAndFinishNow()
            throw error
        }
    }

    let (audio, input) = Inputs.makeStream(bufferingPolicy: .bufferingNewest(32))
    let (events, done) = AsyncThrowingStream<Detection, Error>.makeStream()
    let engine = AVAudioEngine()
    let file = try url.map { try AVAudioFile(forReading: $0) }
    let source = file?.processingFormat ?? engine.inputNode.outputFormat(forBus: 0)
    let feed = try AudioFeed(from: source, to: format, output: input)
    if file == nil {
        engine.inputNode.installTap(onBus: 0, bufferSize: 2048, format: source) { buffer, _ in
            feed.append(buffer)
        }
        try engine.start()
        await ready()
    }
    let reader = Task {
        var pending: Task<Void, Never>?
        defer { pending?.cancel() }
        do {
            for try await result in module.results {
                pending?.cancel()
                guard matches(result) else { continue }
                if result.isFinal { done.yield(.match); return }
                // Wait for corrections such as “skydiver” before acting on a partial.
                pending = Task {
                    do { try await Task.sleep(for: .milliseconds(350)) } catch { return }
                    done.yield(.match)
                }
            }
            done.yield(.noMatch)
        } catch { done.finish(throwing: error) }
    }
    let producer = Task {
        do {
            try await analyzer.start(inputSequence: audio)
            if let file {
                try await playFile(file, into: feed)
                try await analyzer.finalizeAndFinishThroughEndOfInput()
            } else {
                while !Task.isCancelled {
                    try await Task.sleep(for: .seconds(2))
                    if try await pause() { done.yield(.paused); return }
                    if !engine.isRunning { throw Failure("音频输入已中断，请检查设备后重启。") }
                }
            }
        } catch { done.finish(throwing: error) }
    }
    var iterator = events.makeAsyncIterator()
    let result: Result<Detection, Error>
    do { result = .success(try await iterator.next() ?? .noMatch) } catch { result = .failure(error) }
    if file == nil {
        engine.stop()
        engine.inputNode.removeTap(onBus: 0)
    }
    input.finish()
    done.finish()
    producer.cancel()
    reader.cancel()
    await analyzer.cancelAndFinishNow()
    return try result.get()
}
