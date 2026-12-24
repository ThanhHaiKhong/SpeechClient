import SpeechClient
import Testing

struct MocksTests {
    @Test
    func theNoopClientIsSilent() async {
        #expect(await SpeechClient.noop.isSpeaking() == false)
    }
}
