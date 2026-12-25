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

    @Test
    func theNoopClientHearsNothing() async throws {
        let english = SpeechClient.Language(code: "en-US")

        #expect(await SpeechClient.noop.canListen(english) == false)
        #expect(try await Self.heard(by: .noop, in: english).isEmpty)
    }

    @Test
    func theHearingClientHearsItsWordsThenEnds() async throws {
        let vietnamese = SpeechClient.Language(code: "vi-VN")
        let client = SpeechClient.hearing("con mèo")

        #expect(await client.canListen(vietnamese))
        #expect(try await Self.heard(by: client, in: vietnamese) == ["con mèo"])
    }

    private static func heard(
        by client: SpeechClient,
        in language: SpeechClient.Language
    ) async throws -> [String] {
        try await client.listen(language).reduce(into: []) { $0.append($1) }
    }
}
