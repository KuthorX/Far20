# AGENTS.md

Guidance for coding agents working in the **Far20** repository.

## Product Invariants

1. **20-20-20 only**: Keep scope strictly focused on the 20-minute focus / 20-second far-gaze cycle. Do not add preferences panels, onboarding tours, statistics dashboards, or extra timers unless explicitly requested.
2. **Pictogram-first, zero-prose UI**: Do not add explanatory sentences, marketing copy, or text labels to visible surfaces. Communicate solely with custom vector glyphs, SF Symbols, calibrated dials, and tabular numbers. Keep brief accessibility labels and `.help(...)` tooltips for macOS VoiceOver/hover ergonomics.
3. **Dual presence**: Far20 must work simultaneously as a persistent Menu Bar utility (`NSStatusItem` + `NSPopover`) and a standalone Dock/Spotlight desktop window (`NSWindow`).
   - Do **not** set `LSUIElement = true` in `Resources/Info.plist`.
   - Closing the standalone window (`applicationShouldTerminateAfterLastWindowClosed`) must return `false` so the Menu Bar timer keeps running.
   - Reopening via Dock or Spotlight (`applicationShouldHandleReopen`) must restore the standalone window.
4. **Zero external dependencies**: Use only Apple system frameworks (`Foundation`, `Observation`, `AVFoundation`, `AppKit`, `SwiftUI`, `CoreGraphics`). Do not bundle external audio or image assets when programmatic synthesis/vector rendering keeps the app clean and self-contained.
5. **No special macOS privacy prompts**: Idle detection uses `CGEventSource.secondsSinceLastEventType(.combinedSessionState, eventType: CGEventType(rawValue: UInt32.max)!)` plus workspace/distributed lock notifications—never introduce global event taps or APIs requiring Accessibility permission.

## Architecture

- **`Sources/Far20Core` (library)**: UI-free, `@MainActor` + Swift 6 strict-concurrency-clean state machine (`TimerEngine`), formatting helpers (`TimerFormatting`), and synthesized audio (`ChimePlayer`). All time calculations use an injectable `ClockProvider` and wall-clock target deadlines (never decrementing counters per tick) so App Nap / timer coalescing cannot introduce drift.
- **`Sources/Far20App` (executable)**: Thin AppKit shell (`Far20App.swift`, `StatusBarController`, `StatusBarIconRenderer`, `RestOverlayController`, `IdleMonitor`) hosting SwiftUI views under `Sources/Far20App/Views/`.
- **`Tests/Far20CoreTests` (tests)**: Swift Testing (`import Testing`) deterministic suite using `FakeClock`.

## Key State Machine Rules

- **Manual pause is sacred**: `handleSystemInactive()`, `handleSystemActive()`, and `handleIdleDuration(_:)` must **never** transition out of `.paused`. Only explicit user actions (`togglePause()`, `resetFocus()`, `startRestNow()`) leave `.paused`.
- **Auto-pause resets on return**: Leaving via lock/sleep/idle (`>= 180s`) enters `.idlePaused`; unlocking, waking, or resuming input (`< 2s`) starts a fresh full `20:00` focus cycle.
- **Rest overlay covers all screens**: `RestOverlayController` creates one `.screenSaver`-level `NSPanel` per `NSScreen` with `[.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]` and renders skip/snooze controls on every display.

## Commands

```bash
# Run unit tests (fast, < 1s)
swift test

# Debug build
swift build

# Release build + icon generation + ad-hoc signing -> build/Far20.app
./scripts/build_app.sh

# Build and overwrite /Applications/Far20.app
./scripts/build_app.sh --install
```

## Implementation Notes & Gotchas

- **Swift 6 concurrency**: Package targets Swift 6 (`swift-tools-version: 6.0`). All UI/engine classes are `@MainActor`; notification callbacks bounce cleanly via `Task { @MainActor in ... }`.
- **CoreGraphics `kCGAnyInputEventType`**: In Swift 6 SDK headers, `CGEventType` does not expose `.anyInputEventType`; construct via `CGEventType(rawValue: UInt32.max)`.
- **SwiftUI `Canvas` shading**: `GraphicsContext.Shading` does not support `.opacity(_:)`. Copy `var muted = context; muted.opacity = ...` before stroking.
- **Menu bar icon rendering**: `StatusBarIconRenderer` produces `isTemplate = true` `18×18` images so macOS handles Light/Dark menu bar tinting automatically. Bucket progress updates in `StatusBarController` to avoid needless redraws.
- **Sanitization**: Never hardcode personal usernames, local filesystem paths, personal bundle IDs, or developer team IDs in tracked files. Keep `CFBundleIdentifier` neutral (`app.far20.desktop`).
