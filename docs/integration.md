# Module integration

The refactor integrates each module into `dev` with a merge commit, then publishes the completed work to `main`. Previous versions remain preserved in Git history. Module branches are pushed before integration and removed after a successful push of `dev`. No history is rewritten.

| Module branch | Change | Validation |
| --- | --- | --- |
| `fix/speech-session-lifecycle` | Permissions, session identity, cancellation, interruptions, bounded recovery and background stop | Simulator build |
| `refactor/voice-commands-cooking-session` | Full utterances, explicit parser, recipe-name matching, bounded cooking session and app-owned speech instance | 7 initial core tests and simulator build |
| `fix/narration-listening-coordination` | App-owned narration service, pause/resume listening and cleanup on leaving the screen | Simulator build |
| `fix/recipe-loading-assets` | Async throwing repository, catalog validation, UI loading states and original image-reference repairs | 16 core tests and simulator build |
| `fix/media-accessibility` | Adaptive recipe screens, accessibility labels, source-keyed GIFs, audio ownership fixes, synthesized fallback, app display name and UI regression suite | 6 UI tests and final simulator build |
| `chore/portfolio-docs-ci` | Portfolio README, actual app screenshots, architecture, device checklist and shared local/CI verification | Resource validator, core tests and verification script |

A startup dependency-injection issue in the shared speech-error presenter was found by UI tests and corrected in the media/accessibility module before that module was integrated.

## Existing branches

`feature/chef` was deleted after confirming that its tip was an ancestor of `dev`. Deletion used the expected remote SHA to avoid removing a concurrently updated branch.

The older branches `feature/navegatioTitle`, `feature/steps`, and `hotfix/general` have commits that are not ancestors of `dev`. They are retained to avoid silently discarding work; a separate review can decide whether to integrate or archive them. Their presence does not mean their implementation was adopted by this refactor.

The current implementation is published to `main`. App Store releases and release tags remain separate from this portfolio update and require device validation.
