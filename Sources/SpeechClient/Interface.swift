import Dependencies
import DependenciesMacros
import Foundation

@DependencyClient
public struct SpeechClient: Sendable {
    public var speak: @Sendable (_ text: String) async -> Void = { _ in }
    /// Speaks `text` in a voice of `language`, else as `speak` would; true once spoken to the end,
    /// false when `stop`, a newer speech or a cancelled task cut it off.
    public var speakInLanguage: @Sendable (_ text: String, _ language: Language) async -> Bool = { _, _ in false }
    public var stop: @Sendable () async -> Void = {}
    public var isSpeaking: @Sendable () async -> Bool = { false }
    public var canListen: @Sendable (_ language: Language) async -> Bool = { _ in false }
    /// Hears the microphone in `language` on the device, sending all the words heard so far as they
    /// change; ends with the last words once `stopListening` is called or the listener cancels.
    public var listen: @Sendable (_ language: Language) async -> AsyncThrowingStream<String, any Error> = { _ in
        AsyncThrowingStream { _ in }
    }
    public var stopListening: @Sendable () async -> Void = {}
}
