import Dependencies

extension SpeechClient: TestDependencyKey {
    public static let testValue = SpeechClient()
    public static let previewValue = SpeechClient.noop
}

extension SpeechClient {
    public static let noop = SpeechClient(
        speak: { _ in },
        speakInLanguage: { _, _ in true },
        stop: {},
        isSpeaking: { false },
        canListen: { _ in false },
        listen: { _ in .finished() },
        stopListening: {}
    )

    public static func hearing(_ words: String) -> SpeechClient {
        var client = SpeechClient.noop
        client.canListen = { _ in true }
        client.listen = { _ in
            AsyncThrowingStream { heard in
                heard.yield(words)
                heard.finish()
            }
        }
        return client
    }
}

extension DependencyValues {
    public var speechClient: SpeechClient {
        get { self[SpeechClient.self] }
        set { self[SpeechClient.self] = newValue }
    }
}
