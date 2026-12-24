import Dependencies
import SpeechClient

extension SpeechClient: DependencyKey {
    public static let liveValue = SpeechClient(
        speak: { await Synthesizer.shared.speak($0) },
        stop: { await Synthesizer.shared.stop() },
        isSpeaking: { await Synthesizer.shared.isSpeaking }
    )
}
