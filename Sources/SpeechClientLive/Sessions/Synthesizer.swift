import AVFoundation
import SpeechClient

@MainActor
final class Synthesizer: NSObject, AVSpeechSynthesizerDelegate {
    static let shared = Synthesizer()

    private let synthesizer = AVSpeechSynthesizer()
    private var waiting: (utterance: AVSpeechUtterance, end: CheckedContinuation<Void, Never>)?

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
        stop()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = Self.voice(for: text)
        let id = ObjectIdentifier(utterance)
        await withTaskCancellationHandler {
            await withCheckedContinuation { end in
                waiting = (utterance, end)
                synthesizer.speak(utterance)
            }
        } onCancel: {
            stopOnMainActor(speaking: id)
        }
    }

    func stop() {
        guard let waiting else { return }
        self.waiting = nil
        synthesizer.stopSpeaking(at: .immediate)
        waiting.end.resume()
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didFinish utterance: AVSpeechUtterance
    ) {
        stopOnMainActor(speaking: ObjectIdentifier(utterance))
    }

    nonisolated func speechSynthesizer(
        _ synthesizer: AVSpeechSynthesizer,
        didCancel utterance: AVSpeechUtterance
    ) {
        stopOnMainActor(speaking: ObjectIdentifier(utterance))
    }

    // A callback or a cancellation that arrives after a newer utterance started leaves it alone.
    nonisolated private func stopOnMainActor(speaking id: ObjectIdentifier) {
        Task { @MainActor in
            guard let waiting, ObjectIdentifier(waiting.utterance) == id else { return }
            stop()
        }
    }

    private static func voice(for text: String) -> AVSpeechSynthesisVoice? {
        let phoneVoice = AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode())
        guard let language = SpeechClient.Language(recognizedIn: text) else { return phoneVoice }
        return AVSpeechSynthesisVoice(language: language.code)
            ?? AVSpeechSynthesisVoice(language: language.regionalCode)
            ?? phoneVoice
    }
}
