import Dependencies
import SpeechClient

extension SpeechClient: DependencyKey {
    public static let liveValue = SpeechClient(
        speak: { await Synthesizer.shared.speak($0) },
        speakInLanguage: { await Synthesizer.shared.speak($0, in: $1) },
        stop: { await Synthesizer.shared.stop() },
        isSpeaking: { await Synthesizer.shared.isSpeaking }
    )
}
