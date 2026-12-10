<p align="center">
  <img src="chefe/chefe/Assets.xcassets/AppIcon.appiconset/AppIcon.jpg" width="96" alt="Naco app icon">
</p>

# Naco

**An iOS cooking companion built around voice interaction and accessible, step-by-step guidance.**

Naco helps people follow recipes with less reliance on touching the screen. It brings together Portuguese voice commands, assisted reading, visual demonstrations, and native accessibility features in a focused cooking experience.

Developed collaboratively during an Apple Developer Academy challenge, the project demonstrates iOS development across interface design, speech recognition, audio coordination, and application architecture.

**Swift · SwiftUI · Speech · AVFoundation · WebKit**

## The experience

<p align="center">
  <img src="docs/screenshots/catalog.png" width="260" alt="Recipe catalog with search and voice controls">
  <img src="docs/screenshots/recipe.png" width="260" alt="Recipe details with ingredients and preparation controls">
</p>

- Browse and search six recipes with ingredients, quantities, utensils, and preparation information.
- Follow instructions one step at a time, supported by text and animated demonstrations.
- Listen to recorded guidance, with system speech synthesis when a recording is unavailable.
- Move between steps using Portuguese commands such as “próxima etapa”, “etapa anterior”, and “repetir etapa”.
- Use Dynamic Type and controls labeled for VoiceOver.

[Watch the original demonstration](videos.md)

## Engineering decisions

**Reliable voice interaction.** Recognition uses `SFSpeechRecognizer`, retaining support for iOS 17.6 and later. Complete transcription hypotheses pass through an explicit command parser, avoiding navigation triggered by common conversational words. Leaving a recipe requires confirmation.

**Coordinated audio.** Narration suspends microphone recognition and releases it when playback ends. Session ownership, cancellation, interruptions, and background transitions are handled explicitly.

**Testable application logic.** A dedicated cooking-session model keeps navigation within recipe bounds. An injected repository validates catalog data away from the main actor, while view models expose loading and error states to SwiftUI.

**Resilient presentation.** GIFs reload only when their source changes. Written instructions remain available when remote media cannot load, and a missing image does not remove a recipe from the catalog.

[Architecture and technical decisions](docs/architecture.md)

## Quality and validation

The project includes **16 core tests and 6 UI tests**, covering command interpretation, recipe validation, step navigation, exit confirmation, completion, accessibility text sizes, and narration behavior. All 22 tests passed locally during the refactor. GitHub Actions runs resource validation, core tests, and simulator checks.

Live speech accuracy, audio routing, and accessibility with users still require validation on physical devices. See the [verification guide](docs/testing.md) for scope and remaining checks.

## Run the project

1. Clone this repository and open `chefe/chefe.xcodeproj` in Xcode 26 or later.
2. Select the **chefe** scheme and an iPhone or iPad running **iOS 17.6 or later**.
3. For a physical device, select your own signing team.
4. Enable voice commands from the app's options menu and grant microphone and speech-recognition permissions.

The catalog and recorded narration are bundled. Animated demonstrations require a network connection. Recognition prefers on-device processing when supported; otherwise, it may use Apple's recognition service.

```sh
# Run domain and repository tests
swift test

# Validate resources and run core and UI tests
./scripts/verify.sh
```

## Collaboration and project evolution

Naco is a collaborative project. Original contributions remain credited in the [Git history](https://github.com/JoaoPioltini/naco-app/graphs/contributors). The subsequent refactor strengthened voice-session management, separated application responsibilities, improved adaptive layouts, and introduced automated regression coverage.

See the [changelog](CHANGELOG.md) and [module integration history](docs/integration.md).
