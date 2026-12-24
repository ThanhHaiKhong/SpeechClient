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
}
