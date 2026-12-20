#!/usr/bin/env swift
import AppKit
import Foundation

guard CommandLine.arguments.count >= 2 else {
    fputs("Usage: generate_icon.swift <output_iconset_dir>\n", stderr)
    exit(1)
}

let iconsetURL = URL(fileURLWithPath: CommandLine.arguments[1], isDirectory: true)
try FileManager.default.createDirectory(at: iconsetURL, withIntermediateDirectories: true)

let specs: [(String, Int)] = [
    ("icon_16x16.png", 16),
    ("icon_16x16@2x.png", 32),
    ("icon_32x32.png", 32),
    ("icon_32x32@2x.png", 64),
    ("icon_128x128.png", 128),
    ("icon_128x128@2x.png", 256),
    ("icon_256x256.png", 256),
    ("icon_256x256@2x.png", 512),
    ("icon_512x512.png", 512),
    ("icon_512x512@2x.png", 1024)
]

func renderIcon(pixelSize: Int) -> Data {
    let size = CGFloat(pixelSize)
    guard let rep = NSBitmapImageRep(
        bitmapDataPlanes: nil,
        pixelsWide: pixelSize,
        pixelsHigh: pixelSize,
        bitsPerSample: 8,
        samplesPerPixel: 4,
        hasAlpha: true,
        isPlanar: false,
        colorSpaceName: .deviceRGB,
        bytesPerRow: 0,
        bitsPerPixel: 0
    ) else {
        fatalError("Failed to allocate bitmap")
    }

    NSGraphicsContext.saveGraphicsState()
    guard let ctx = NSGraphicsContext(bitmapImageRep: rep) else {
        fatalError("Failed to create graphics context")
    }
    NSGraphicsContext.current = ctx
    let cg = ctx.cgContext

    // Standard macOS icon padding (~10% inset for crisp squircle framing)
    let inset = size * 0.095
    let cardRect = CGRect(x: inset, y: inset, width: size - inset * 2, height: size - inset * 2)
    let cornerRadius = cardRect.width * 0.225
    let cardPath = NSBezierPath(roundedRect: cardRect, xRadius: cornerRadius, yRadius: cornerRadius)

    // Subtle soft shadow behind squircle
    cg.saveGState()
    cg.setShadow(
        offset: CGSize(width: 0, height: -size * 0.015),
        blur: size * 0.035,
        color: NSColor.black.withAlphaComponent(0.28).cgColor
    )
    NSColor(red: 0.14, green: 0.23, blue: 0.20, alpha: 1.0).setFill()
    cardPath.fill()
    cg.restoreGState()

    // Clip to squircle for internal optical matte finish
    cg.saveGState()
    cardPath.addClip()

    let gradient = NSGradient(
        starting: NSColor(red: 0.17, green: 0.29, blue: 0.24, alpha: 1.0),
        ending: NSColor(red: 0.09, green: 0.16, blue: 0.14, alpha: 1.0)
    )
    gradient?.draw(in: cardRect, angle: -90)

    // Soft top edge highlight
    let highlight = NSBezierPath(roundedRect: cardRect.insetBy(dx: size * 0.004, dy: size * 0.004), xRadius: cornerRadius, yRadius: cornerRadius)
    highlight.lineWidth = max(1.0, size * 0.008)
    NSColor.white.withAlphaComponent(0.14).setStroke()
    highlight.stroke()

    let center = CGPoint(x: size / 2, y: size / 2)

    // Outer calibrated aperture ring (subtle track + luminous sage-white arc)
    let ringRadius = size * 0.285
    let track = NSBezierPath()
    track.appendArc(withCenter: center, radius: ringRadius, startAngle: 0, endAngle: 360)
    track.lineWidth = max(1.2, size * 0.032)
    NSColor(red: 0.78, green: 0.91, blue: 0.85, alpha: 0.22).setStroke()
    track.stroke()

    // 20-minute dial arc (75% visual sweep for unmistakable timer-instrument silhouette)
    let arc = NSBezierPath()
    arc.appendArc(withCenter: center, radius: ringRadius, startAngle: 90, endAngle: -180, clockwise: true)
    arc.lineWidth = max(1.4, size * 0.038)
    arc.lineCapStyle = .round
    NSColor(red: 0.84, green: 0.94, blue: 0.89, alpha: 0.96).setStroke()
    arc.stroke()

    // Subtle 4 cardinal precision ticks outside the ring (only visible >= 64px)
    if pixelSize >= 64 {
        let tickOuter = ringRadius + size * 0.055
        let tickInner = ringRadius + size * 0.032
        NSColor(red: 0.84, green: 0.94, blue: 0.89, alpha: 0.40).setStroke()
        for idx in 0..<4 {
            let angle = CGFloat(idx) * (.pi / 2)
            let tick = NSBezierPath()
            tick.move(to: CGPoint(x: center.x + cos(angle) * tickInner, y: center.y + sin(angle) * tickInner))
            tick.line(to: CGPoint(x: center.x + cos(angle) * tickOuter, y: center.y + sin(angle) * tickOuter))
            tick.lineWidth = max(1.0, size * 0.012)
            tick.lineCapStyle = .round
            tick.stroke()
        }
    }

    // Minimalist eye-horizon silhouette in the center
    let eyeW = size * 0.30
    let eyeH = size * 0.16
    let leftPt = CGPoint(x: center.x - eyeW / 2, y: center.y)
    let rightPt = CGPoint(x: center.x + eyeW / 2, y: center.y)

    let eye = NSBezierPath()
    eye.move(to: leftPt)
    eye.curve(
        to: rightPt,
        controlPoint1: CGPoint(x: center.x - eyeW * 0.22, y: center.y + eyeH),
        controlPoint2: CGPoint(x: center.x + eyeW * 0.22, y: center.y + eyeH)
    )
    eye.curve(
        to: leftPt,
        controlPoint1: CGPoint(x: center.x + eyeW * 0.22, y: center.y - eyeH),
        controlPoint2: CGPoint(x: center.x - eyeW * 0.22, y: center.y - eyeH)
    )
    eye.close()
    eye.lineWidth = max(1.2, size * 0.026)
    eye.lineJoinStyle = .round
    NSColor(red: 0.88, green: 0.96, blue: 0.92, alpha: 0.95).setStroke()
    eye.stroke()

    // Crisp central iris/sun dot
    let pupilR = size * 0.044
    let pupilRect = CGRect(x: center.x - pupilR, y: center.y - pupilR, width: pupilR * 2, height: pupilR * 2)
    NSColor(red: 0.65, green: 0.86, blue: 0.76, alpha: 1.0).setFill()
    NSBezierPath(ovalIn: pupilRect).fill()

    cg.restoreGState()
    NSGraphicsContext.restoreGraphicsState()

    guard let png = rep.representation(using: .png, properties: [:]) else {
        fatalError("Failed to encode PNG")
    }
    return png
}

for (filename, px) in specs {
    let data = renderIcon(pixelSize: px)
    try data.write(to: iconsetURL.appendingPathComponent(filename))
}
