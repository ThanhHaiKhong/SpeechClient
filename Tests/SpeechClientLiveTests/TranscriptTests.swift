import Testing

@testable import SpeechClientLive

// Intent (0.4.0): the words heard so far are the settled phrases in order, then the phrase still
// being revised, which each revision replaces, with single spaces between words.
struct TranscriptTests {
    @Test
    func aRevisionReplacesThePhraseStillBeingRevised() {
        var transcript = Transcript()

        transcript.revise("con")
        transcript.revise("con mèo")

        #expect(transcript.words == "con mèo")
    }

    @Test
    func settledPhrasesStayInOrderBeforeTheRevisedOne() {
        var transcript = Transcript()

        transcript.settle("The weather")
        transcript.revise("is love")
        transcript.revise(" is lovely")

        #expect(transcript.words == "The weather is lovely")
    }

    @Test
    func settlingClearsTheRevisedPhrase() {
        var transcript = Transcript()

        transcript.revise("hôm nay")
        transcript.settle("Hôm nay ")

        #expect(transcript.words == "Hôm nay")
    }

    @Test
    func nothingHeardIsNoWords() {
        #expect(Transcript().words.isEmpty)
    }
}
