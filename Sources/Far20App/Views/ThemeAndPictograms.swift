import AppKit
import Far20Core
import SwiftUI

enum OpticalPalette {
    static let focusAccent = Color(nsColor: NSColor(name: nil) { appearance in
        let isDark = appearance.bestMatch(from: [.darkAqua, .aqua]) == .darkAqua
        return isDark
            ? NSColor(red: 0.52, green: 0.75, blue: 0.64, alpha: 1.0)
            : NSColor(red: 0.27, green: 0.48, blue: 0.39, alpha: 1.0)
    })

    static let restAccent = Color(red: 0.77, green: 0.90, blue: 0.84)
    static let restBackdrop = Color(red: 0.06, green: 0.11, blue: 0.10)

    static func accent(for phase: TimerPhase) -> Color {
        switch phase {
        case .focusing:
            return focusAccent
        case .resting:
            return restAccent
        case .paused, .idlePaused:
            return Color.secondary.opacity(0.65)
        }
    }
}

/// Wraps AppKit's NSVisualEffectView for crisp native macOS vibrancy.
struct VisualEffectBackground: NSViewRepresentable {
    var material: NSVisualEffectView.Material
    var blendingMode: NSVisualEffectView.BlendingMode
    var forcedAppearance: NSAppearance.Name? = nil

    func makeNSView(context: Context) -> NSVisualEffectView {
        let view = NSVisualEffectView()
        view.material = material
        view.blendingMode = blendingMode
        view.state = .active
        if let forcedAppearance {
            view.appearance = NSAppearance(named: forcedAppearance)
        }
        return view
    }

    func updateNSView(_ nsView: NSVisualEffectView, context: Context) {
        nsView.material = material
        nsView.blendingMode = blendingMode
        nsView.state = .active
        if let forcedAppearance {
            nsView.appearance = NSAppearance(named: forcedAppearance)
        }
    }
}

/// Custom optical eye outline pictogram (screen focus / eye icon).
struct EyeApertureGlyph: View {
    var size: CGFloat = 16
    var lineWidth: CGFloat = 1.5

    var body: some View {
        ZStack {
            EyeContourShape()
                .stroke(style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
            Circle()
                .frame(width: size * 0.24, height: size * 0.24)
        }
        .frame(width: size, height: size * 0.64)
    }
}

struct EyeContourShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let left = CGPoint(x: rect.minX, y: rect.midY)
        let right = CGPoint(x: rect.maxX, y: rect.midY)
        let topCtrl1 = CGPoint(x: rect.width * 0.28, y: rect.minY)
        let topCtrl2 = CGPoint(x: rect.width * 0.72, y: rect.minY)
        let botCtrl1 = CGPoint(x: rect.width * 0.72, y: rect.maxY)
        let botCtrl2 = CGPoint(x: rect.width * 0.28, y: rect.maxY)

        path.move(to: left)
        path.addCurve(to: right, control1: topCtrl1, control2: topCtrl2)
        path.addCurve(to: left, control1: botCtrl1, control2: botCtrl2)
        path.closeSubpath()
        return path
    }
}

/// Custom distant horizon & twin mountain ridges pictogram (look ~6m away).
struct HorizonHillsGlyph: View {
    var size: CGFloat = 22
    var lineWidth: CGFloat = 1.6

    var body: some View {
        Canvas { context, canvasSize in
            let w = canvasSize.width
            let h = canvasSize.height

            // Soft distant sun cleanly separated above the right slope
            var sun = Path()
            sun.addArc(
                center: CGPoint(x: w * 0.74, y: h * 0.22),
                radius: w * 0.085,
                startAngle: .degrees(0),
                endAngle: .degrees(360),
                clockwise: false
            )
            context.stroke(sun, with: .foreground, style: StrokeStyle(lineWidth: lineWidth * 0.85))

            // Primary distant mountain ridge
            var ridge = Path()
            ridge.move(to: CGPoint(x: w * 0.08, y: h * 0.80))
            ridge.addLine(to: CGPoint(x: w * 0.38, y: h * 0.28))
            ridge.addLine(to: CGPoint(x: w * 0.57, y: h * 0.62))
            ridge.addLine(to: CGPoint(x: w * 0.72, y: h * 0.47))
            ridge.addLine(to: CGPoint(x: w * 0.92, y: h * 0.80))
            context.stroke(
                ridge,
                with: .foreground,
                style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
            )

            // Calm base horizon line
            var base = Path()
            base.move(to: CGPoint(x: w * 0.04, y: h * 0.84))
            base.addLine(to: CGPoint(x: w * 0.96, y: h * 0.84))
            var mutedContext = context
            mutedContext.opacity = 0.45
            mutedContext.stroke(
                base,
                with: .foreground,
                style: StrokeStyle(lineWidth: lineWidth * 0.8, lineCap: .round)
            )
        }
        .frame(width: size, height: size * 0.72)
    }
}

/// Zero-prose distance pictogram: [Eye] · · · → [Horizon] 6m
struct FarGazeCueView: View {
    var body: some View {
        HStack(spacing: 12) {
            EyeApertureGlyph(size: 18, lineWidth: 1.4)
                .foregroundStyle(OpticalPalette.restAccent.opacity(0.85))

            HStack(spacing: 5) {
                Circle().frame(width: 2.5, height: 2.5).opacity(0.35)
                Circle().frame(width: 3.0, height: 3.0).opacity(0.55)
                Circle().frame(width: 3.5, height: 3.5).opacity(0.75)
                Image(systemName: "chevron.right")
                    .font(.system(size: 10, weight: .semibold))
                    .opacity(0.8)
            }
            .foregroundStyle(OpticalPalette.restAccent)

            HorizonHillsGlyph(size: 24, lineWidth: 1.5)
                .foregroundStyle(OpticalPalette.restAccent.opacity(0.95))

            Text("6m")
                .font(.system(size: 13, weight: .medium, design: .rounded))
                .monospacedDigit()
                .foregroundStyle(OpticalPalette.restAccent.opacity(0.72))
        }
        .accessibilityElement(children: .ignore)
        .accessibilityLabel("Look 6 meters away")
    }
}
