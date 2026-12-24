import SpeechClient
import Testing

struct MocksTests {
    @Test
    func theNoopClientIsSilent() async {
        #expect(await SpeechClient.noop.isSpeaking() == false)
    }

    @Test
    func theNoopClientEndsSpeakingAtOnce() async {
        #expect(await SpeechClient.noop.speakInLanguage("chat", SpeechClient.Language(code: "en-US")))
    }
}
