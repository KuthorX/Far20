import Far20Core
import SwiftUI

/// Standalone desktop instrument window: serene vibrancy, large precision dial, and pictogram controls.
struct StandaloneWindowView: View {
    let engine: TimerEngine

    var body: some View {
        ZStack {
            VisualEffectBackground(material: .popover, blendingMode: .behindWindow)
                .ignoresSafeArea()

            VStack(spacing: 0) {
                Spacer(minLength: 36)

                PrecisionDialView(
                    phase: engine.phase,
                    progress: engine.progress,
                    readout: engine.dialText,
                    diameter: 178
                )

                Spacer(minLength: 14)

                // Ultra-subtle symbolic 20-20-20 cadence mark (zero prose)
                HStack(spacing: 10) {
                    Label("20", systemImage: "clock")
                    Text("·")
                    Label("6m", systemImage: "eye")
                    Text("·")
                    Label("20", systemImage: "timer")
                }
                .labelStyle(CompactGlyphLabelStyle())
                .font(.system(size: 10.5, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(Color.primary.opacity(0.32))
                .accessibilityElement(children: .ignore)
                .accessibilityLabel("20 minutes, 6 meters, 20 seconds")

                Spacer(minLength: 18)

                PictogramControlBar(engine: engine, buttonSize: 38)
                    .padding(.bottom, 24)
            }
            .padding(.horizontal, 24)
            .ignoresSafeArea(.container, edges: .top)
        }
        .frame(width: 280, height: 332)
    }
}

private struct CompactGlyphLabelStyle: LabelStyle {
    func makeBody(configuration: Configuration) -> some View {
        HStack(spacing: 3) {
            configuration.icon
                .font(.system(size: 9.5, weight: .medium))
            configuration.title
        }
    }
}
