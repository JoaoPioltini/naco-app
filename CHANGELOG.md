# Changelog

## Current development version

### Changed

- Preserve `SFSpeechRecognizer` and iOS 17.6 while adding permission handling, session cancellation, interruptions, bounded recovery and background cleanup.
- Interpret complete utterances through an explicit command grammar and share bounded cooking navigation between voice and buttons.
- Coordinate app narration with microphone listening; add system speech synthesis when a step recording is unavailable.
- Validate bundled recipes through an injected repository with explicit loading and error states.
- Improve Dynamic Type layouts, VoiceOver labels, ingredient quantities and source-keyed GIF loading.
- Repair original image asset references without changing their image data.

### Added

- 16 core tests and 6 iOS UI tests, a shared verification script and GitHub Actions workflow.
- Portfolio README with screenshots from the running app, architecture decisions, integration history and a device-validation checklist.

### Release status

Module changes are integrated through `dev` and published to `main`. Previous app code remains available in Git history. Live voice recognition, audio routing and accessibility with users still require device validation before a release.
