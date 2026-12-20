import Far20Core
import SwiftUI

/// Braun-inspired 20-tick tactile precision dial for both Popover and Standalone Window.
struct PrecisionDialView: View {
    let phase: TimerPhase
    let progress: Double
    let readout: String
    var diameter: CGFloat = 160

    private let tickCount = 20

    var body: some View {
        let accent = OpticalPalette.accent(for: phase)
        let ringLineWidth = max(3.0, diameter * 0.028)
        let tickRadius = diameter * 0.47

        ZStack {
            // 20 calibrated minute ticks (major marks every 5 ticks)
            ForEach(0..<tickCount, id: \.self) { index in
                let isMajor = index % 5 == 0
                let tickLength = isMajor ? diameter * 0.055 : diameter * 0.030
                let tickWidth: CGFloat = isMajor ? 1.5 : 1.0

                Capsule()
                    .fill(Color.primary.opacity(isMajor ? 0.28 : 0.13))
                    .frame(width: tickWidth, height: tickLength)
                    .offset(y: -(tickRadius - tickLength / 2))
                    .rotationEffect(.degrees(Double(index) * (360.0 / Double(tickCount))))
            }

            // Inner track circle
            Circle()
                .stroke(Color.primary.opacity(0.08), lineWidth: ringLineWidth)
                .frame(width: diameter * 0.78, height: diameter * 0.78)

            // Active progress arc (depleting smoothly clockwise from 12 o'clock)
            Circle()
                .trim(from: 0, to: max(0.005, progress))
                .stroke(
                    accent,
                    style: StrokeStyle(lineWidth: ringLineWidth, lineCap: .round)
                )
                .rotationEffect(.degrees(-90))
                .frame(width: diameter * 0.78, height: diameter * 0.78)
                .animation(.easeOut(duration: 0.35), value: progress)

            // Center pictogram + crisp tabular numeral
            VStack(spacing: diameter * 0.055) {
                phaseGlyph(accent: accent)

                Text(readout)
                    .font(
                        .system(
                            size: phase == .resting ? diameter * 0.25 : diameter * 0.195,
                            weight: .light,
                            design: .rounded
                        )
                    )
                    .monospacedDigit()
                    .foregroundStyle(phase == .paused || phase == .idlePaused ? Color.secondary : Color.primary)
                    .contentTransition(.numericText(countsDown: true))
            }
        }
        .frame(width: diameter, height: diameter)
    }

    @ViewBuilder
    private func phaseGlyph(accent: Color) -> some View {
        let iconScale = diameter / 160.0
        switch phase {
        case .focusing:
            EyeApertureGlyph(size: 18 * iconScale, lineWidth: 1.45)
                .foregroundStyle(accent)
        case .resting:
            HorizonHillsGlyph(size: 22 * iconScale, lineWidth: 1.5)
                .foregroundStyle(accent)
        case .paused:
            Image(systemName: "pause")
                .font(.system(size: 12 * iconScale, weight: .semibold))
                .foregroundStyle(Color.secondary)
        case .idlePaused:
            Image(systemName: "moon.zzz")
                .font(.system(size: 13 * iconScale, weight: .medium))
                .foregroundStyle(Color.secondary)
        }
    }
}
