import Dependencies
import DependenciesMacros
import Foundation

@DependencyClient
public struct SpeechClient: Sendable {
    public var speak: @Sendable (_ text: String) async -> Void = { _ in }
    public var stop: @Sendable () async -> Void = {}
    public var isSpeaking: @Sendable () async -> Bool = { false }
}
