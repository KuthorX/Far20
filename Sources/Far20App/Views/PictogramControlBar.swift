import Far20Core
import SwiftUI

/// Minimal icon-only tactile control row shared by the Popover and Standalone Window.
struct PictogramControlBar: View {
    let engine: TimerEngine
    var buttonSize: CGFloat = 34

    var body: some View {
        HStack(spacing: buttonSize * 0.32) {
            // Play / Pause
            PictogramCircleButton(
                size: buttonSize,
                isProminent: true,
                accent: OpticalPalette.accent(for: engine.phase),
                help: engine.phase == .focusing ? "Pause" : "Resume",
                action: { engine.togglePause() }
            ) {
                Image(systemName: engine.phase == .focusing ? "pause.fill" : "play.fill")
                    .font(.system(size: buttonSize * 0.38, weight: .semibold))
                    .offset(x: engine.phase == .focusing ? 0 : 0.8)
            }

            // Reset to 20:00
            PictogramCircleButton(
                size: buttonSize,
                help: "Reset 20:00",
                action: { engine.resetFocus() }
            ) {
                Image(systemName: "arrow.counterclockwise")
                    .font(.system(size: buttonSize * 0.38, weight: .medium))
            }

            // Trigger 20s far-gaze rest immediately
            PictogramCircleButton(
                size: buttonSize,
                help: "Look Far (20s)",
                action: { engine.startRestNow() }
            ) {
                HorizonHillsGlyph(size: buttonSize * 0.48, lineWidth: 1.35)
            }

            // Toggle completion chime
            PictogramCircleButton(
                size: buttonSize,
                help: engine.isSoundEnabled ? "Mute Chime" : "Enable Chime",
                action: { engine.toggleSound() }
            ) {
                Image(systemName: engine.isSoundEnabled ? "speaker.wave.2" : "speaker.slash")
                    .font(.system(size: buttonSize * 0.37, weight: .medium))
                    .foregroundStyle(engine.isSoundEnabled ? Color.primary : Color.secondary.opacity(0.65))
            }
        }
    }
}

struct PictogramCircleButton<Content: View>: View {
    let size: CGFloat
    var isProminent: Bool = false
    var accent: Color = .primary
    let help: String
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            content()
                .foregroundStyle(isProminent ? Color.white : Color.primary.opacity(isHovered ? 1.0 : 0.78))
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(backgroundColor)
                )
                .overlay(
                    Circle()
                        .strokeBorder(
                            Color.primary.opacity(isProminent ? 0.0 : (isHovered ? 0.16 : 0.09)),
                            lineWidth: 1
                        )
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.15)) {
                isHovered = hovering
            }
        }
        .help(help)
        .accessibilityLabel(help)
    }

    private var backgroundColor: Color {
        if isProminent {
            return isHovered ? accent.opacity(0.88) : accent
        }
        return Color.primary.opacity(isHovered ? 0.10 : 0.045)
    }
}
