# Verification

## Automated checks

Run `./scripts/verify.sh` from the repository root. It validates image references, reports recorded-audio coverage, runs the `NacoCore` package tests, and executes the shared Xcode scheme's UI tests.

The 16 core tests cover command normalization, explicit command grammar, ambiguous/partial recipe names, empty and single-step cooking sessions, bounds, completion, malformed JSON, duplicate IDs, invalid step sequences, missing files, a canceled load, and the real bundled catalog.

The 6 UI tests cover opening ingredients; next/previous step behavior; canceling and confirming exit; reaching and completing the last step; visible controls at an accessibility text size; starting/stopping recorded narration; and synthesized fallback on the sandwich's last step, which has no bundled recording.

Navigation UI tests set `NACO_UI_TEST_OFFLINE_MEDIA=1` to exercise the existing unavailable-GIF fallback without external downloads. They do not validate remote GIF availability. The selected simulator is booted explicitly with a bounded wait before XCTest starts.

The simulator suite does not measure transcription accuracy or assert that audio is audibly correct. It validates app behavior and playback state; live speech, routing, and actual sound need device checks.

Local verification during this refactor used Xcode 27.0, an iPhone 17 simulator with iOS 26.0, and macOS core tests. CI selects Xcode 26.3 on macOS 15 Apple Silicon and uses an available iPhone simulator. Simulator selection is configurable through `NACO_SIMULATOR_UDID`.

## Device checks before release

These checks are pending, rather than reported as passed:

- First-use speech and microphone prompts; denying either permission; enabling permission later in Settings.
- Repeated start/stop taps and cancellation while a permission dialog is visible.
- Repeated commands, corrected partial hypotheses, long pauses, and a listening session longer than one minute.
- Silence, kitchen noise, conversational phrases, and device distance; record missed commands, accidental actions, and response latency.
- Narration followed by a command, stop narration, disable the microphone while narration is playing, and leave the recipe during playback.
- Calls and other audio interruptions; headset connection/removal and Bluetooth route changes.
- Background/foreground transitions: recording must stop and require explicit restart.
- VoiceOver focus order, announced button names, interaction with narration, large text, landscape, iPad, and contrast in both appearances.
- Review that each original recording and GIF corresponds to the current instruction; confirm the fallback voice is understandable in Brazilian Portuguese.
- Network-unavailable GIF behavior, unavailable recognition service, and supported on-device recognition.

## Evidence

UI tests attach screenshots to the `.xcresult` bundle. README screenshots were exported directly from those attachments. The workflow separates core/resource checks from iOS flows, with step timeouts and simulator discovery limited to 60 seconds. It fails when resource validation, a core test, or a UI test fails. Build products and result bundles are stored outside the working tree by default.

## Hosted-runner limitation observed

The first hosted Apple Silicon attempt could not obtain a runner because of capacity constraints. An Intel attempt compiled the app and passed its first two UI tests, but simulator execution was substantially slower than local execution and was canceled. The workflow returns to Apple Silicon and separates timed core/resource and UI steps. Local verification passed all 16 core and 6 UI tests; a fully successful hosted run is still pending.
