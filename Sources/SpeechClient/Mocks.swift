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
        isSpeaking: { false }
    )
}

extension DependencyValues {
    public var speechClient: SpeechClient {
        get { self[SpeechClient.self] }
        set { self[SpeechClient.self] = newValue }
    }
}
