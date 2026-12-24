# SpeechClient

A TCA dependency client wrapping `AVSpeechSynthesizer` for text-to-speech synthesis. Single async `speak(_:)` call awaits until the utterance finishes or is interrupted.

## Layout

- **`SpeechClient`**: the interface, `speak(_:)`, `speakInLanguage(_:_:)`, `stop()` and `isSpeaking()`, plus `SpeechClient.Language`, which recognizes the language a text is written in (`Language(recognizedIn:)`) and names its likeliest regional code (`"zh-Hans"` gives `"zh-CN"`).
- **`SpeechClientLive`**: a `@MainActor` `Synthesizer` (`Sessions/Synthesizer.swift`) around `AVSpeechSynthesizer`. Its delegate callbacks resume one continuation per utterance, so `speak(_:)` reads as a plain `async` call.

## Behavior

- Each text is read by a voice of the language it is recognized as, else by the phone's own voice.
- `speakInLanguage(_:_:)` reads in a voice of the language it is given (`"ja"` finds a `"ja-JP"` voice); one the device has no voice for falls back as `speak(_:)` does. It returns `true` once the words were spoken to the end and `false` when `stop()`, a newer speech or a cancelled task cut them off, so a caller playing several sounds in turn knows when to stop.
- On iOS the speech runs in the system's own audio session (`usesApplicationAudioSession = false`): it ducks other audio while speaking and gives it back after, and leaves the app's session alone.
- `speak(_:)` returns when the utterance finishes, when `stop()` or a newer `speak(_:)` cuts it off, or when the calling task is cancelled, which stops the speech.

## Installation

```swift
.package(url: "https://github.com/ThanhHaiKhong/SpeechClient.git", from: "0.3.0"),
```

`SpeechClient` on feature targets; `SpeechClientLive` on the app target.

## Usage

```swift
import SpeechClient
import ComposableArchitecture

@Reducer
struct ChatBubbleFeature {
    @ObservableState
    struct State {
        let message: String
    }

    enum Action {
        case readAloudTapped
        case stopTapped
    }

    @Dependency(\.speechClient) var speech

    var body: some ReducerOf<Self> {
        Reduce { state, action in
            switch action {
            case .readAloudTapped:
                return .run { [text = state.message] _ in
                    await speech.speak(text)
                }

            case .stopTapped:
                return .run { _ in await speech.stop() }
            }
        }
    }
}
```

`speak(_:)` returns when the utterance finishes naturally OR when `stop()` interrupts it — so you can `await` it without worrying about leaking the call.

## Testing

```swift
let store = TestStore(initialState: ChatBubbleFeature.State(message: "hi")) {
    ChatBubbleFeature()
} withDependencies: {
    $0.speechClient.speak = { _ in /* no-op */ }
}
```

## Dependencies

- `swift-composable-architecture` from 1.25.5

## Platform support

- iOS 17+, macOS 14+ (AVSpeechSynthesizer is available on both; the separate audio session is iOS only)

## License

MIT — see [LICENSE](./LICENSE).
