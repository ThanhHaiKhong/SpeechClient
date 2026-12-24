import SpeechClient
import Testing

@testable import SpeechClientLive

// Intent (0.3.0): speaking in a language answers whether the words were spoken to the end, so a
// caller playing several sounds in turn stops once one is cut off. The tests speak aloud.
@MainActor
@Suite(.serialized)
struct SpeakingTests {
    private static let english = SpeechClient.Language(code: "en-US")
    private static let sentence = "This sentence is long enough to still be heard when it is cut off."

    @Test func wordsSpokenToTheEndAnswerTrue() async {
        #expect(await Synthesizer.shared.speak("Hi", in: Self.english))
    }

    @Test func stopCutsTheWordsOff() async throws {
        let speaking = try await startSpeaking()

        Synthesizer.shared.stop()

        #expect(await speaking.value == false)
    }

    @Test func aNewerSpeechCutsTheWordsOff() async throws {
        let speaking = try await startSpeaking()

        let isNewerSpokenToTheEnd = await Synthesizer.shared.speak("Hi", in: Self.english)

        #expect(await speaking.value == false)
        #expect(isNewerSpokenToTheEnd)
    }

    @Test func aCancelledTaskCutsTheWordsOff() async throws {
        let speaking = try await startSpeaking()

        speaking.cancel()

        #expect(await speaking.value == false)
    }

    private func startSpeaking() async throws -> Task<Bool, Never> {
        let speaking = Task { await Synthesizer.shared.speak(Self.sentence, in: Self.english) }
        while !Synthesizer.shared.isSpeaking {
            try await Task.sleep(for: .milliseconds(10))
        }
        return speaking
    }
}
