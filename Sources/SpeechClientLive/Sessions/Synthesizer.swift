import AVFoundation
import SpeechClient

@MainActor
final class Synthesizer: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = Synthesizer()

    private let synthesizer = AVSpeechSynthesizer()
    private var waiting: (utterance: AVSpeechUtterance, end: CheckedContinuation<Bool, Never>)?

    override private init() {
        super.init()
        #if !os(macOS)
        // The system's own session ducks other audio while speaking and gives it back after.
        synthesizer.usesApplicationAudioSession = false
        #endif
        synthesizer.delegate = self
    }

    var isSpeaking: Bool {
        synthesizer.isSpeaking
    }

    func speak(_ text: String) async {
        await say(text, voice: Self.voice(for: text))
    }

    func speak(
        _ text: String,
        in language: SpeechClient.Language
    ) async -> Bool {
        await say(text, voice: Self.voice(for: text, in: language))
    }

    func stop() {
        end(returning: false)
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        endOnMainActor(speaking: ObjectIdentifier(utterance), returning: true)
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        endOnMainActor(speaking: ObjectIdentifier(utterance), returning: false)
    }

    /// A voice of `language`, else of the language `text` is recognized as, else the phone's own.
    static func voice(
        for text: String,
        in language: SpeechClient.Language
    ) -> AVSpeechSynthesisVoice? {
        voice(of: language) ?? voice(for: text)
    }

    @discardableResult
    private func say(
        _ text: String,
        voice: AVSpeechSynthesisVoice?
    ) async -> Bool {
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        let id = ObjectIdentifier(utterance)
        return await withTaskCancellationHandler {
            await withCheckedContinuation { end in
                waiting = (utterance, end)
                synthesizer.speak(utterance)
            }
        } onCancel: {
            endOnMainActor(speaking: id, returning: false)
        }
    }

    // Silences the utterance if it still sounds, and lets its `speak` return `spokenToEnd`.
    private func end(returning spokenToEnd: Bool) {
        guard let waiting else { return }
        self.waiting = nil
        synthesizer.stopSpeaking(at: .immediate)
        waiting.end.resume(returning: spokenToEnd)
    }

    // A callback or a cancellation that arrives after a newer utterance started leaves it alone.
    nonisolated private func endOnMainActor(
        speaking id: ObjectIdentifier,
        returning spokenToEnd: Bool
    ) {
        Task { @MainActor in
            guard let waiting, ObjectIdentifier(waiting.utterance) == id else { return }
            end(returning: spokenToEnd)
        }
    }

    private static func voice(for text: String) -> AVSpeechSynthesisVoice? {
        guard let language = SpeechClient.Language(recognizedIn: text) else { return phoneVoice }
        return voice(of: language) ?? phoneVoice
    }

    private static func voice(of language: SpeechClient.Language) -> AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: language.code) ?? AVSpeechSynthesisVoice(language: language.regionalCode)
    }

    private static var phoneVoice: AVSpeechSynthesisVoice? {
        AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode())
    }
}
