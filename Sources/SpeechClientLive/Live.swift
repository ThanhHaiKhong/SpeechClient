import Dependencies
import SpeechClient

extension SpeechClient: DependencyKey {
    public static let liveValue = SpeechClient(
        speak: { await Synthesizer.shared.speak($0) },
        speakInLanguage: { await Synthesizer.shared.speak($0, in: $1) },
        stop: { await Synthesizer.shared.stop() },
        isSpeaking: { await Synthesizer.shared.isSpeaking },
        canListen: { language in
            guard #available(iOS 27.0, macOS 27.0, *) else { return false }
            return await Listener.shared.canListen(in: language)
        },
        listen: { language in
            AsyncThrowingStream { heard in
                guard #available(iOS 27.0, macOS 27.0, *) else {
                    return heard.finish(throwing: SpeechClient.ListeningError.languageUnavailable)
                }
                let listening = Task { await Listener.shared.listen(in: language, reportingTo: heard) }
                heard.onTermination = { _ in listening.cancel() }
            }
        },
        stopListening: {
            guard #available(iOS 27.0, macOS 27.0, *) else { return }
            await Listener.shared.stop()
        }
    )
}
