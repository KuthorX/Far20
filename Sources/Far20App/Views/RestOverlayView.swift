import Far20Core
import SwiftUI

/// Full-screen soothing frosted rest overlay guiding a 20-second far-gaze break with zero prose.
struct RestOverlayView: View {
    let engine: TimerEngine
    let showControls: Bool
    let onSnooze: () -> Void
    let onSkip: () -> Void

    var body: some View {
        ZStack {
            // Native dark frosted blur + deep low-glare eucalyptus canopy wash
            VisualEffectBackground(
                material: .fullScreenUI,
                blendingMode: .behindWindow,
                forcedAppearance: .darkAqua
            )
            .ignoresSafeArea()

            RadialGradient(
                colors: [
                    OpticalPalette.restBackdrop.opacity(0.68),
                    OpticalPalette.restBackdrop.opacity(0.84)
                ],
                center: .center,
                startRadius: 40,
                endRadius: 900
            )
            .ignoresSafeArea()

            VStack(spacing: 36) {
                Spacer()

                // Slow breathing horizon emblem + countdown numeral
                TimelineView(.animation(minimumInterval: 1.0 / 30.0)) { timeline in
                    let t = timeline.date.timeIntervalSinceReferenceDate
                    // Calm 4.5s breathing wave
                    let wave = (sin(t * (2.0 * .pi / 4.5)) + 1.0) * 0.5

                    ZStack {
                        // Outer soft focal expansion ring
                        Circle()
                            .stroke(
                                OpticalPalette.restAccent.opacity(0.10 + wave * 0.08),
                                lineWidth: 1.2
                            )
                            .frame(width: 210 + wave * 34, height: 210 + wave * 34)

                        // Inner subtle ring
                        Circle()
                            .stroke(
                                OpticalPalette.restAccent.opacity(0.16),
                                lineWidth: 1.4
                            )
                            .frame(width: 176, height: 176)

                        // Depleting 20-second arc
                        Circle()
                            .trim(from: 0, to: max(0.005, engine.progress))
                            .stroke(
                                OpticalPalette.restAccent.opacity(0.88),
                                style: StrokeStyle(lineWidth: 2.6, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 176, height: 176)
                            .animation(.linear(duration: 0.25), value: engine.progress)

                        VStack(spacing: 12) {
                            HorizonHillsGlyph(size: 34, lineWidth: 1.7)
                                .foregroundStyle(OpticalPalette.restAccent.opacity(0.92))

                            Text(engine.dialText)
                                .font(.system(size: 54, weight: .ultraLight, design: .rounded))
                                .monospacedDigit()
                                .foregroundStyle(Color.white.opacity(0.94))
                                .contentTransition(.numericText(countsDown: true))
                        }
                    }
                    .frame(width: 256, height: 256)
                }

                // Pure distance pictogram cue: [Eye] · · · → [Horizon] 6m
                FarGazeCueView()

                Spacer()

                if showControls {
                    HStack(spacing: 22) {
                        OverlayGlyphButton(help: "+5m (Space)", action: onSnooze) {
                            Text("+5")
                                .font(.system(size: 13, weight: .medium, design: .rounded))
                                .monospacedDigit()
                        }

                        OverlayGlyphButton(help: "Skip (Esc)", action: onSkip) {
                            Image(systemName: "xmark")
                                .font(.system(size: 13, weight: .semibold))
                        }
                    }
                    .padding(.bottom, 54)
                } else {
                    Color.clear.frame(height: 54)
                }
            }
        }
    }
}

private struct OverlayGlyphButton<Content: View>: View {
    let help: String
    let action: () -> Void
    @ViewBuilder let content: () -> Content

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            content()
                .foregroundStyle(Color.white.opacity(isHovered ? 0.95 : 0.62))
                .frame(width: 44, height: 44)
                .background(
                    Circle()
                        .fill(Color.white.opacity(isHovered ? 0.16 : 0.07))
                )
                .overlay(
                    Circle()
                        .strokeBorder(Color.white.opacity(isHovered ? 0.30 : 0.14), lineWidth: 1)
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
}
