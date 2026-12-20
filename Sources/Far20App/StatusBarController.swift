import AppKit
import Far20Core
import SwiftUI

/// Controls the persistent macOS Menu Bar item and its compact pictogram popover.
@MainActor
final class StatusBarController: NSObject {
    private let engine: TimerEngine
    private let onOpenWindow: () -> Void
    private let onQuit: () -> Void

    private let statusItem: NSStatusItem
    private let popover: NSPopover

    private var lastRenderedKey: String = ""

    init(
        engine: TimerEngine,
        onOpenWindow: @escaping () -> Void,
        onQuit: @escaping () -> Void
    ) {
        self.engine = engine
        self.onOpenWindow = onOpenWindow
        self.onQuit = onQuit

        self.statusItem = NSStatusBar.system.statusItem(withLength: NSStatusItem.variableLength)
        self.popover = NSPopover()
        super.init()

        configurePopover()
        configureStatusButton()
        updateStatusItem()
    }

    private func configurePopover() {
        popover.behavior = .transient
        popover.animates = true
        popover.contentSize = NSSize(width: 228, height: 248)
        popover.contentViewController = NSHostingController(
            rootView: PopoverView(
                engine: engine,
                onOpenWindow: { [weak self] in
                    self?.closePopover()
                    self?.onOpenWindow()
                },
                onQuit: { [weak self] in
                    self?.closePopover()
                    self?.onQuit()
                }
            )
        )
    }

    private func configureStatusButton() {
        guard let button = statusItem.button else { return }
        button.imagePosition = .imageLeading
        button.target = self
        button.action = #selector(togglePopover(_:))
        button.sendAction(on: [.leftMouseUp, .rightMouseUp])
        button.setAccessibilityLabel("Far20")
    }

    func updateStatusItem() {
        guard let button = statusItem.button else { return }
        let label = engine.menuBarText
        // Bucket progress to 24 steps so template icon redraws stay ultra-lightweight
        let progressBucket = Int((engine.progress * 24).rounded())
        let key = "\(engine.phase.rawValue)|\(label)|\(progressBucket)"
        guard key != lastRenderedKey else { return }
        lastRenderedKey = key

        button.image = StatusBarIconRenderer.render(
            phase: engine.phase,
            progress: engine.progress
        )

        if label.isEmpty {
            button.attributedTitle = NSAttributedString(string: "")
        } else {
            let font = NSFont.monospacedDigitSystemFont(ofSize: 12, weight: .medium)
            let attributes: [NSAttributedString.Key: Any] = [
                .font: font,
                .baselineOffset: 0.2
            ]
            button.attributedTitle = NSAttributedString(string: " \(label)", attributes: attributes)
        }
    }

    func closePopover() {
        if popover.isShown {
            popover.performClose(nil)
        }
    }

    @objc private func togglePopover(_ sender: AnyObject?) {
        guard let button = statusItem.button else { return }
        if popover.isShown {
            popover.performClose(sender)
        } else {
            popover.show(relativeTo: button.bounds, of: button, preferredEdge: .minY)
            popover.contentViewController?.view.window?.makeKey()
        }
    }
}
