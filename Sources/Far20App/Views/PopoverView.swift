import Far20Core
import SwiftUI

/// Compact Menu Bar popover with zero clutter: dial, 4 pictogram actions, and corner window/quit icons.
struct PopoverView: View {
    let engine: TimerEngine
    let onOpenWindow: () -> Void
    let onQuit: () -> Void

    var body: some View {
        VStack(spacing: 14) {
            // Subtle top utility strip (icon-only)
            HStack {
                Circle()
                    .fill(OpticalPalette.accent(for: engine.phase))
                    .frame(width: 6, height: 6)
                    .opacity(engine.isRunning ? 0.9 : 0.35)

                Spacer()

                HStack(spacing: 10) {
                    MicroCornerIconButton(
                        systemName: "macwindow",
                        help: "Open Window",
                        action: onOpenWindow
                    )
                    MicroCornerIconButton(
                        systemName: "power",
                        help: "Quit",
                        action: onQuit
                    )
                }
            }
            .padding(.horizontal, 14)
            .padding(.top, 12)

            PrecisionDialView(
                phase: engine.phase,
                progress: engine.progress,
                readout: engine.dialText,
                diameter: 132
            )

            PictogramControlBar(engine: engine, buttonSize: 32)
                .padding(.bottom, 16)
        }
        .frame(width: 228, height: 248)
    }
}

private struct MicroCornerIconButton: View {
    let systemName: String
    let help: String
    let action: () -> Void

    @State private var isHovered = false

    var body: some View {
        Button(action: action) {
            Image(systemName: systemName)
                .font(.system(size: 11.5, weight: .medium))
                .foregroundStyle(Color.primary.opacity(isHovered ? 0.9 : 0.42))
                .frame(width: 22, height: 22)
                .background(
                    RoundedRectangle(cornerRadius: 6, style: .continuous)
                        .fill(Color.primary.opacity(isHovered ? 0.08 : 0))
                )
        }
        .buttonStyle(.plain)
        .onHover { hovering in
            withAnimation(.easeOut(duration: 0.12)) {
                isHovered = hovering
            }
        }
        .help(help)
        .accessibilityLabel(help)
    }
}
