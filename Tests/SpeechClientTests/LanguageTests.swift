import SpeechClient
import Testing

struct LanguageTests {
    @Test(arguments: [
        ("Good morning, how are you today?", "en"),
        ("Xin chào, hôm nay bạn thế nào?", "vi"),
        ("おはようございます", "ja"),
    ])
    func aSentenceIsRecognizedInItsLanguage(
        sentence: String,
        code: String
    ) {
        #expect(SpeechClient.Language(recognizedIn: sentence)?.code == code)
    }

    @Test(arguments: ["", "12345", "?!"])
    func wordsInNoLanguageAreNotRecognized(text: String) {
        #expect(SpeechClient.Language(recognizedIn: text) == nil)
    }

    @Test(arguments: [
        ("en", "en-US"),
        ("vi", "vi-VN"),
        ("ja", "ja-JP"),
        ("zh-Hans", "zh-CN"),
        ("zh-Hant", "zh-TW"),
        ("en-GB", "en-GB"),
        ("qaa", "qaa"),
    ])
    func aLanguageTakesItsLikeliestRegionOrKeepsItsCode(
        code: String,
        regionalCode: String
    ) {
        #expect(SpeechClient.Language(code: code).regionalCode == regionalCode)
    }
}
