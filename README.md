<p align="center">
  <img src="chefe/chefe/Assets.xcassets/AppIcon.appiconset/AppIcon.jpg" width="96" alt="Naco app icon">
</p>

# Naco

An iOS cooking companion that combines step-by-step instructions, visual demonstrations, assisted reading, and Portuguese voice commands.

Naco explores how people can follow a recipe with less dependence on touching the screen. It was developed collaboratively during an Academy challenge and is now being improved through focused refactoring, explicit audio-session management, and automated tests.

**Swift · SwiftUI · Speech · AVFoundation · WebKit**

[![CI](https://github.com/JoaoPioltini/naco-app/actions/workflows/ci.yml/badge.svg?branch=dev)](https://github.com/JoaoPioltini/naco-app/actions/workflows/ci.yml)

## Experience

<p align="center">
  <img src="docs/screenshots/catalog.png" width="260" alt="Naco recipe catalog">
  <img src="docs/screenshots/recipe.png" width="260" alt="Recipe ingredients and preparation controls">
</p>

Screenshots captured from the running app on an iPhone 17 simulator, iOS 26.0.

- Browse six bundled recipes and search by name.
- Review ingredients, quantities, utensils, and preparation information.
- Follow individual steps with text and remote GIF demonstrations.
- Listen to recorded instructions; when a recording is missing, the app reads the step text using system speech synthesis.
- Navigate with explicit Portuguese voice commands, with confirmation before leaving a recipe.
- Use Dynamic Type and controls labeled for VoiceOver. Accessibility validation with users remains a next step.

[Original demo video](videos.md)

## Run locally

1. Check out `dev` for the current refactoring work. `main` retains the previous published code.
2. Open `chefe/chefe.xcodeproj` in Xcode 26 or later and select the shared **chefe** scheme.
3. Run on an iPhone/iPad simulator or a device running **iOS 17.6 or later**. Device builds require your own signing team.
4. Enable the microphone from the voice options menu when you want to try commands. Grant both microphone and speech-recognition permissions.

The JSON catalog and recorded narration are bundled. GIF demonstrations require network access; the written instruction remains available if a demonstration fails to load.

## Voice commands

| Screen | Examples |
| --- | --- |
| Catalog | “Sanduíche”, “abrir receita banana com canela” |
| Recipe details | “começar a preparar”, “sair” |
| Cooking | “próxima etapa”, “etapa anterior”, “repetir etapa”, “sair” |

The recognizer uses **`SFSpeechRecognizer`**, preserving the existing API and deployment target. On-device recognition is preferred when the device supports the locale; otherwise, the system may use Apple's recognition service. The app does not upload recordings to a custom backend.

Listening is suspended during app narration and stops when the app enters the background. Commands use complete hypotheses after a short stabilization period, rather than text-length differences between partial results. The stabilization interval and recovery behavior still require device testing in realistic environments.

## Engineering

- A pure `VoiceCommandParser` converts explicit phrases into commands and matches complete recipe names.
- `CookingSession` owns step bounds and completion behavior, shared by buttons and voice actions.
- `SpeechRecognitionService` manages permissions, capture, cancellation, interruptions, and bounded recovery.
- `NarrationService` coordinates playback and speech synthesis with listening.
- `JSONRecipeRepository` validates the bundled catalog off the main actor; UI view models publish loading and failure states on the main actor.
- GIF loading is keyed by source, avoiding reloads on unrelated view updates.

See [architecture and decisions](docs/architecture.md), [verification](docs/testing.md), and [integration history](docs/integration.md).

## Tests

```sh
# Pure domain and repository tests, no simulator required
swift test

# Validate assets, run core tests, and run the UI suite on an available simulator
./scripts/verify.sh
```

The suite currently includes **16 core tests** and **6 UI tests**. UI tests cover recipe opening, step navigation, exit confirmation, completion, accessibility text sizes, narration controls, and missing-recording fallback.

For a specific simulator, set `NACO_SIMULATOR_UDID`. Set `NACO_VERIFICATION_DIR` to keep build products and the `.xcresult` bundle at a chosen location. CI runs the same verification script.

## Project history and next steps

The original app and collaborative history are preserved in Git. [Contributors](https://github.com/JoaoPioltini/naco-app/graphs/contributors) remain credited through their commits.

Current work focuses on reliability and maintainability. Device validation with kitchen noise, microphone interruptions, Bluetooth accessories, VoiceOver, and real users is still required before describing the experience as production validated. A future migration to Apple's newer Speech APIs can be evaluated separately.
