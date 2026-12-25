import AVFoundation
import Dependencies
import Speech
import SpeechClient

// The analyzer's audio converter, and so listening, needs iOS 27.
@available(iOS 27.0, macOS 27.0, *)
actor Listener {
    static let shared = Listener()

    private var feed: AsyncStream<AnalyzerInput>.Continuation?

    func canListen(in language: SpeechClient.Language) async -> Bool {
        await Self.locale(for: language) != nil
    }

    func listen(
        in language: SpeechClient.Language,
        reportingTo heard: AsyncThrowingStream<String, any Error>.Continuation
    ) async {
        stop()
        do {
            try await hear(language, reportingTo: heard)
            heard.finish()
        } catch {
            heard.finish(throwing: error)
        }
    }

    func stop() {
        feed?.finish()
        feed = nil
    }

    // The feed is kept before the first wait, so a `stop` during the prompt or the download still
    // ends it; ending it lets the analyzer settle the last words before the results end.
    private func hear(
        _ language: SpeechClient.Language,
        reportingTo heard: AsyncThrowingStream<String, any Error>.Continuation
    ) async throws {
        let (inputs, feed) = AsyncStream.makeStream(of: AnalyzerInput.self)
        self.feed = feed
        try await Self.requireMicrophone()
        let transcriber = try await installedTranscriber(for: language)
        let engine = AVAudioEngine()
        defer { Self.release(engine) }
        try await startRecording(with: engine, feeding: feed, for: transcriber)
        let results = transcriber.results
        async let reported: Void = Self.report(results, to: heard)
        let analyzer = SpeechAnalyzer(modules: [transcriber])
        if let end = try await analyzer.analyzeSequence(inputs) {
            try await analyzer.finalizeAndFinish(through: end)
        } else {
            try await analyzer.cancelAndFinishNow()
        }
        try await reported
    }

    /// Asks for the microphone the first time; afterwards answers with the user's choice.
    private static func requireMicrophone() async throws {
        guard await AVAudioApplication.requestRecordPermission() else {
            throw SpeechClient.ListeningError.microphoneDenied
        }
    }

    /// The language's transcriber, its model downloaded first when the device lacks it.
    private func installedTranscriber(for language: SpeechClient.Language) async throws -> DictationTranscriber {
        guard let locale = await Self.locale(for: language) else {
            throw SpeechClient.ListeningError.languageUnavailable
        }
        let transcriber = DictationTranscriber(locale: locale, preset: .progressiveShortDictation)
        if let installation = try await AssetInventory.assetInstallationRequest(supporting: [transcriber]) {
            try await installation.downloadAndInstall()
        }
        return transcriber
    }

    /// Takes the audio session for recording and starts feeding the microphone's audio.
    private func startRecording(
        with engine: AVAudioEngine,
        feeding feed: AsyncStream<AnalyzerInput>.Continuation,
        for transcriber: DictationTranscriber
    ) async throws {
        guard let format = await SpeechAnalyzer.bestAvailableAudioFormat(compatibleWith: [transcriber]) else {
            throw SpeechClient.ListeningError.languageUnavailable
        }
        #if os(iOS)
        let session = AVAudioSession.sharedInstance()
        try session.setCategory(.record, mode: .measurement)
        try session.setActive(true)
        #endif
        let microphone = engine.inputNode
        let converter = AnalyzerInputConverter(analyzerFormat: format)
        microphone.installTap(
            onBus: 0,
            bufferSize: 4096,
            format: microphone.outputFormat(forBus: 0),
            block: Self.feeding(feed, through: converter)
        )
        engine.prepare()
        try engine.start()
    }

    private static func locale(for language: SpeechClient.Language) async -> Locale? {
        await DictationTranscriber.supportedLocale(equivalentTo: Locale(identifier: language.regionalCode))
    }

    // Made outside the actor: the microphone calls it on its own audio thread.
    private static func feeding(
        _ feed: AsyncStream<AnalyzerInput>.Continuation,
        through converter: AnalyzerInputConverter
    ) -> AVAudioNodeTapBlock {
        { buffer, _ in
            do {
                for input in try converter.convert(buffer, at: nil) {
                    feed.yield(input)
                }
            } catch {
                reportIssue(error)
                feed.finish()
            }
        }
    }

    private static func report(
        _ results: some AsyncSequence<DictationTranscriber.Result, any Error> & Sendable,
        to heard: AsyncThrowingStream<String, any Error>.Continuation
    ) async throws {
        var transcript = Transcript()
        for try await result in results {
            let phrase = String(result.text.characters)
            if result.isFinal {
                transcript.settle(phrase)
            } else {
                transcript.revise(phrase)
            }
            heard.yield(transcript.words)
        }
    }

    // Giving the session back lets music another app paused or ducked play on.
    private static func release(_ engine: AVAudioEngine) {
        engine.inputNode.removeTap(onBus: 0)
        engine.stop()
        #if os(iOS)
        withErrorReporting {
            try AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
        }
        #endif
    }
}

/// The words heard so far: the settled phrases in order, then the one still being revised.
struct Transcript {
    private var settled: [String] = []
    private var revising = ""

    var words: String {
        (settled + [revising]).joined(separator: " ")
            .split(whereSeparator: \.isWhitespace)
            .joined(separator: " ")
    }

    mutating func settle(_ phrase: String) {
        settled.append(phrase)
        revising = ""
    }

    mutating func revise(_ phrase: String) {
        revising = phrase
    }
}
