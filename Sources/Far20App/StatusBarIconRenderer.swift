import AppKit
import Far20Core

/// Renders crisp, retina-native 18x18 template pictograms for the macOS Menu Bar.
enum StatusBarIconRenderer {
    static func render(phase: TimerPhase, progress: Double) -> NSImage {
        let size = NSSize(width: 18, height: 18)
        let image = NSImage(size: size, flipped: false) { rect in
            let center = NSPoint(x: rect.midX, y: rect.midY)
            let radius: CGFloat = 6.7

            switch phase {
            case .focusing:
                // Subtle background ring track
                let track = NSBezierPath()
                track.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
                track.lineWidth = 1.6
                NSColor.black.withAlphaComponent(0.24).setStroke()
                track.stroke()

                // Remaining time clockwise arc starting from 12 o'clock (90 deg in AppKit coords)
                let clamped = max(0.02, min(1.0, progress))
                let startAngle: CGFloat = 90
                let endAngle: CGFloat = 90 - CGFloat(clamped) * 360
                let arc = NSBezierPath()
                arc.appendArc(withCenter: center, radius: radius, startAngle: startAngle, endAngle: endAngle, clockwise: true)
                arc.lineWidth = 1.9
                arc.lineCapStyle = .round
                NSColor.black.setStroke()
                arc.stroke()

                // Optical pupil dot at center
                let pupilSize: CGFloat = 3.2
                let pupilRect = NSRect(
                    x: center.x - pupilSize / 2,
                    y: center.y - pupilSize / 2,
                    width: pupilSize,
                    height: pupilSize
                )
                NSColor.black.setFill()
                NSBezierPath(ovalIn: pupilRect).fill()

            case .resting:
                // Minimal horizon & open eye crest (signaling "look far")
                let arc = NSBezierPath()
                arc.move(to: NSPoint(x: 2.2, y: 9.2))
                arc.curve(
                    to: NSPoint(x: 15.8, y: 9.2),
                    controlPoint1: NSPoint(x: 5.5, y: 14.5),
                    controlPoint2: NSPoint(x: 12.5, y: 14.5)
                )
                arc.lineWidth = 1.7
                arc.lineCapStyle = .round
                NSColor.black.setStroke()
                arc.stroke()

                // Distant twin hill silhouette below
                let hills = NSBezierPath()
                hills.move(to: NSPoint(x: 2.8, y: 5.0))
                hills.line(to: NSPoint(x: 7.4, y: 9.2))
                hills.line(to: NSPoint(x: 10.2, y: 6.8))
                hills.line(to: NSPoint(x: 12.6, y: 8.6))
                hills.line(to: NSPoint(x: 15.4, y: 5.0))
                hills.lineWidth = 1.6
                hills.lineCapStyle = .round
                hills.lineJoinStyle = .round
                NSColor.black.setStroke()
                hills.stroke()

            case .paused, .idlePaused:
                // Softened outer ring
                let ring = NSBezierPath()
                ring.appendArc(withCenter: center, radius: radius, startAngle: 0, endAngle: 360)
                ring.lineWidth = 1.5
                NSColor.black.withAlphaComponent(0.45).setStroke()
                ring.stroke()

                // Crisp pause bars inside
                let barWidth: CGFloat = 1.7
                let barHeight: CGFloat = 5.4
                let gap: CGFloat = 2.0
                let leftBar = NSRect(
                    x: center.x - gap / 2 - barWidth,
                    y: center.y - barHeight / 2,
                    width: barWidth,
                    height: barHeight
                )
                let rightBar = NSRect(
                    x: center.x + gap / 2,
                    y: center.y - barHeight / 2,
                    width: barWidth,
                    height: barHeight
                )
                NSColor.black.withAlphaComponent(0.75).setFill()
                NSBezierPath(roundedRect: leftBar, xRadius: 0.7, yRadius: 0.7).fill()
                NSBezierPath(roundedRect: rightBar, xRadius: 0.7, yRadius: 0.7).fill()
            }

            return true
        }
        image.isTemplate = true
        return image
    }
}
