# Architecture and decisions

## Ownership

`chefeApp` creates one `SpeechRecognitionService` and one `NarrationService`, passing the same speech instance to narration. They are injected into SwiftUI's environment. There is no global audio player or shared speech singleton.

| Layer | Responsibilities |
| --- | --- |
| Domain | `VoiceCommandParser`, `CookingSession`, recipe models and repository contract |
| View models | `RecipesViewModel` and `CookingSessionViewModel`, isolated to the main actor |
| Services | Legacy Speech capture, audio narration, and source-keyed web GIF loading |
| Views | Display data, route user actions, and present confirmations |

## Recognition and commands

```mermaid
flowchart LR
    A[Microphone] --> B[SFSpeechRecognizer]
    B --> C[Complete utterance]
    C --> D[VoiceCommandParser]
    D --> E[Active screen]
    E --> F[CookingSession]
```

Speech capture remains on `SFSpeechRecognizer`. All state transitions are serialized on the main actor. An identity per session prevents callbacks from a canceled task from modifying a newer task. Start requests are idempotent; permission denial, missing audio input, and unavailable recognition produce user-facing errors.

Partial transcriptions are complete hypotheses, not append-only strings. The service emits a full utterance on a final result or after 900 ms without a changed result. It then renews recognition. This is a pragmatic command-boundary heuristic, not semantic intent recognition; its responsiveness and error rate must be measured on devices.

Sessions renew after final results and periodically at 50 seconds. Recovery after recognition errors is limited to two consecutive attempts without a result. Interruptions pause capture, and resumption respects the system's resume option. Entering the background clears the user's listening intent, requiring an explicit restart when returning.

The grammar accepts explicit commands rather than common conversational words. Recipe selection requires one unambiguous full-name match. Catalog and detail screens ignore voice actions when their child screen is presented. Each cooking command takes one route through the same bounded session model used by buttons; exiting always asks for confirmation.

## Audio coordination

Narration suspends recognition before activating playback. Only the service that activated an audio session deactivates it. Playback completion, cancellation, failure, and leaving the cooking screen release narration; listening resumes only if the user still wants it and system conditions allow it.

Recorded `.m4a` files are preferred. Missing recordings fall back to `AVSpeechSynthesizer` reading the current step description. Original recordings remain in the repository; their editorial correspondence with recipe text should be reviewed before release.

## Data and media

`JSONRecipeRepository` uses one async throwing contract. It reads and decodes away from the main actor, rejects duplicate recipe IDs, blank recipe names, recipes with no steps, blank instructions, and nonsequential step ordering. Cancellation is checked before returning data to the UI. The view model exposes explicit loading, empty, loaded, and failed states.

Images are presentation resources: a missing image does not remove a valid recipe from the catalog. The three broken image references were repaired with unambiguous ASCII filenames, preserving original image bytes.

`GifView` reloads only when `source` changes. Image load/failure messages carry a generation token so events from an older page cannot finish a newer loading state. Written step instructions remain the accessible alternative to the demonstration.

## Compatibility

The app target remains iOS 17.6. The project uses explicit main-actor boundaries rather than applying main-actor isolation to every type, allowing repository decoding to run off the UI actor. New `SpeechAnalyzer`/`SpeechTranscriber` APIs are intentionally deferred.
