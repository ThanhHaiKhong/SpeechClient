import AVFoundation
import SpeechClient
import Testing

@testable import SpeechClientLive

// Intent (0.3.0): words spoken in a named language take that language's voice; a language the
// device has no voice for falls back to the language the words are in, then the device's own.
@MainActor
struct VoiceTests {
    @Test(arguments: [
        ("en-US", "en-US"),
        ("vi-VN", "vi-VN"),
        ("ja", "ja-JP"),
    ])
    func aNamedLanguageTakesItsVoice(
        code: String,
        voiceLanguage: String
    ) throws {
        try #require(Self.hasVoice(voiceLanguage))

        let voice = Synthesizer.voice(for: "chat", in: SpeechClient.Language(code: code))

        #expect(voice?.language == voiceLanguage)
    }

    @Test func aLanguageWithNoVoiceFallsBackToTheLanguageOfTheWords() throws {
        try #require(Self.hasVoice("vi-VN"))

        let voice = Synthesizer.voice(
            for: "Xin chào, hôm nay bạn thế nào?",
            in: SpeechClient.Language(code: "qaa")
        )

        #expect(voice?.language == "vi-VN")
    }

    @Test func wordsInNoLanguageFallBackToTheDevicesVoice() {
        let voice = Synthesizer.voice(for: "12345", in: SpeechClient.Language(code: "qaa"))

        #expect(
            voice?.language == AVSpeechSynthesisVoice(language: AVSpeechSynthesisVoice.currentLanguageCode())?.language
        )
    }

    private static func hasVoice(_ language: String) -> Bool {
        AVSpeechSynthesisVoice.speechVoices().contains { $0.language == language }
    }
}
