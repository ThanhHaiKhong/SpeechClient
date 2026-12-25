import Foundation
import NaturalLanguage

extension SpeechClient {
    public enum ListeningError: Error, Equatable, Sendable {
        case microphoneDenied
        case languageUnavailable
    }
}

extension SpeechClient {
    public struct Language: Sendable, Hashable {
        public let code: String

        public init(code: String) {
            self.code = code
        }

        public init?(recognizedIn text: String) {
            let recognizer = NLLanguageRecognizer()
            recognizer.processString(text)
            guard let dominant = recognizer.dominantLanguage, dominant != .undetermined else { return nil }
            self.init(code: dominant.rawValue)
        }

        // A voice is listed under a region ("zh-CN"), a recognizer names a script ("zh-Hans").
        public var regionalCode: String {
            let likely = Locale.Language(identifier: Locale.Language(identifier: code).maximalIdentifier)
            guard let language = likely.languageCode?.identifier, let region = likely.region?.identifier else {
                return code
            }
            return "\(language)-\(region)"
        }
    }
}
