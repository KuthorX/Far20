<p align="center">
  <img src="docs/icon.png" width="96" height="96" alt="Far20 App Icon" />
</p>

<h1 align="center">Far20</h1>

<p align="center">
  An ultra-minimalist, pictogram-first macOS app for the <strong>20-20-20</strong> eye care rule.<br/>
  Every 20 minutes, look ~20 feet (6 meters) away for 20 seconds.
</p>

<p align="center">
  <strong>English</strong> ·
  <a href="README.zh-CN.md">简体中文</a> ·
  <a href="README.zh-TW.md">繁體中文</a> ·
  <a href="README.ja.md">日本語</a>
</p>

---

## Design Philosophy

- **Single purpose**: Strictly the 20-20-20 cycle—no bloated settings, accounts, analytics, or nagging copy.
- **Pictogram-first, zero prose**: Communicates state and controls through calibrated dials, custom optical glyphs, and tabular numerals.
- **Dual macOS presence**: Lives quietly in the top **Menu Bar** and opens as a **standalone desktop window** whenever you want it. Closing the window keeps the Menu Bar timer running.
- **Calm multi-monitor rest overlay**: Fades a low-glare frosted canopy across all displays for 20 seconds with a slow breathing focal ring, `+5` snooze (`Space`), and skip (`Esc`).
- **Smart idle & lock awareness**: Automatically pauses on screen lock, display/system sleep, or 3 minutes of HID inactivity—no Accessibility permissions required—and starts a fresh 20-minute cycle when you return. Manual pauses are always respected.
- **Native & featherweight**: Pure SwiftUI + AppKit + `AVAudioEngine` (synthesized soft chime, zero third-party dependencies, ~600 KB release binary).

## Preview

| Standalone Window | Full-Screen Rest Overlay |
| :---: | :---: |
| <img src="docs/standalone.png" width="240" alt="Far20 Standalone Window" /> | <img src="docs/rest-overlay.png" width="460" alt="Far20 Rest Overlay" /> |

## Pictogram Controls

| Symbol | Action | Shortcut |
| :---: | --- | --- |
| `❚❚` / `▶` | Pause / Resume focus countdown | — |
| `↺` | Reset focus timer to `20:00` | — |
| `⛰` | Trigger a 20-second far-gaze break immediately | — |
| `🔊` / `🔇` | Toggle soft completion chime | — |
| `+5` | Snooze active break by 5 minutes (rest overlay) | `Space` |
| `✕` | Skip active break and reset `20:00` (rest overlay) | `Esc` |
| `⌘W` | Close standalone window (keeps running in Menu Bar) | `⌘W` |
| `⌘Q` | Quit Far20 | `⌘Q` |

---

## Eye Care Science: Adults vs. Minors

### Why screens tire your eyes (shared mechanism)

- **Blink rate drops by 50%+**: Concentrated screen viewing lowers blinking from ~15–20/min to ~5–7/min (often incomplete blinks), speeding up tear-film evaporation and causing dryness or grittiness.
- **Sustained ciliary muscle tension**: Prolonged near focusing keeps accommodation muscles continuously contracted, leading to orbital soreness and brief distance blur when looking up.

### For Adults (Work & Daily Screen Use)

- **Follow the 20-20-20 Rule (automated by Far20)**: Every **20 minutes**, look at something **≥ 20 feet (~6 m)** away for **20 seconds** to relax the ciliary muscle.
- **Deliberate full blinks + preservative-free artificial tears**: When dry, perform several slow, full blinks; if needed, use single-use preservative-free lubricating drops (e.g., sodium hyaluronate) and avoid overusing vasoconstrictor "redness-relief" drops.
- **Monitor & environment setup**: Place the monitor's top edge slightly below eye level (slight downward gaze slows tear evaporation), match screen brightness to room lighting, and keep AC/fan vents from blowing directly onto your face.
- **Warm compress & closed-eye rest instead of rubbing**: Apply a clean warm towel (40–45°C / 104–113°F) for 5–10 minutes to support meibomian gland oil flow, or gently massage the temples/brow bone with clean hands—never press directly on the eyeball.

### For Minors (Developing Eyes & Myopia Prevention)

- **Prioritize outdoor daylight (≥ 2 hours/day)**: Cumulative daily exposure to natural outdoor light stimulates retinal dopamine release and is the strongest evidence-backed daily habit for delaying myopia onset and progression.
- **Distance & shorter near-work intervals**: Combine the 20-20-20 rule with proper viewing distance (~33 cm+ for books, farther for screens); avoid reading or watching screens while lying down, in dim rooms, or in moving vehicles; keep non-study screen sessions short (15–20 minutes per session).
- **Sleep & routine eye exams**: Ensure adequate sleep and schedule professional refraction/axial-length checkups every 3–6 months. Follow an ophthalmologist's guidance for corrective lenses or clinical myopia control rather than unproven eye exercises or pressing on the eyeball.

> *Note: This guide is for general wellness only. Seek an ophthalmologist for persistent eye pain, sudden vision changes, light flashes, or severe redness.*

---

## Requirements

- macOS 14.0 (Sonoma) or later
- Swift 6.0+ / Xcode Command Line Tools (to build from source)

## Build & Install

```bash
# Run unit tests
swift test

# Build signed release bundle at build/Far20.app
./scripts/build_app.sh

# Build and install directly into /Applications/Far20.app
./scripts/build_app.sh --install

# Launch
open /Applications/Far20.app
```

## Project Structure

```text
Far20/
├── Package.swift
├── Resources/
│   └── Info.plist
├── Sources/
│   ├── Far20Core/                  # Testable pure Swift engine & chime synthesizer
│   │   ├── TimerState.swift        # Phases, config, formatting, progress math
│   │   ├── TimerEngine.swift       # Drift-free deadline state machine
│   │   └── ChimePlayer.swift       # Synthesized AVAudioEngine harmonic chime
│   └── Far20App/                   # Native AppKit + SwiftUI macOS client
│       ├── Far20App.swift          # AppDelegate, dual-presence lifecycle, heartbeat
│       ├── IdleMonitor.swift       # Lock/sleep/HID inactivity observer
│       ├── StatusBarController.swift
│       ├── StatusBarIconRenderer.swift
│       ├── RestOverlayController.swift
│       └── Views/
│           ├── ThemeAndPictograms.swift
│           ├── PrecisionDialView.swift
│           ├── PictogramControlBar.swift
│           ├── PopoverView.swift
│           ├── StandaloneWindowView.swift
│           └── RestOverlayView.swift
├── Tests/
│   └── Far20CoreTests/
│       └── TimerEngineTests.swift  # Deterministic state machine & formatting tests
└── scripts/
    ├── generate_icon.swift         # Programmatic vector AppIcon.icns generator
    └── build_app.sh                # Release build, bundle, ad-hoc codesign, install
```

## License

[The Unlicense](LICENSE) — released into the public domain.
