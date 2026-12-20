import AppKit
import Far20Core
import SwiftUI

/// Borderless panel capable of becoming key so Esc / Space shortcuts work over fullscreen apps.
private final class RestOverlayPanel: NSPanel {
    var onEscape: (() -> Void)?
    var onSnooze: (() -> Void)?

    override var canBecomeKey: Bool { true }
    override var canBecomeMain: Bool { false }

    override func keyDown(with event: NSEvent) {
        switch event.keyCode {
        case 53: // Escape
            onEscape?()
        case 49: // Space
            onSnooze?()
        default:
            super.keyDown(with: event)
        }
    }
}

/// Presents a soothing full-screen frosted overlay on every connected display during the 20s rest.
@MainActor
final class RestOverlayController {
    private let engine: TimerEngine
    private var panels: [RestOverlayPanel] = []
    private var isShowing = false
    private var screenObserver: NSObjectProtocol?

    init(engine: TimerEngine) {
        self.engine = engine
        screenObserver = NotificationCenter.default.addObserver(
            forName: NSApplication.didChangeScreenParametersNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.rebuildIfVisible()
            }
        }
    }

    func syncVisibility() {
        if engine.phase == .resting {
            show()
        } else {
            hide()
        }
    }

    private func show() {
        guard !isShowing else { return }
        isShowing = true
        createPanelsForAllScreens(animated: true)
    }

    private func rebuildIfVisible() {
        guard isShowing else { return }
        closePanelsImmediately()
        createPanelsForAllScreens(animated: false)
    }

    private func createPanelsForAllScreens(animated: Bool) {
        let screens = NSScreen.screens
        let primaryScreen = NSScreen.main ?? screens.first

        for screen in screens {
            let panel = RestOverlayPanel(
                contentRect: screen.frame,
                styleMask: [.borderless, .nonactivatingPanel],
                backing: .buffered,
                defer: false,
                screen: screen
            )
            panel.level = .screenSaver
            panel.collectionBehavior = [.canJoinAllSpaces, .fullScreenAuxiliary, .stationary]
            panel.isOpaque = false
            panel.backgroundColor = .clear
            panel.hasShadow = false
            panel.ignoresMouseEvents = false
            panel.isReleasedWhenClosed = false
            panel.alphaValue = animated ? 0 : 1

            panel.onEscape = { [weak self] in
                self?.engine.skipRest()
            }
            panel.onSnooze = { [weak self] in
                self?.engine.snoozeRest()
            }

            let isPrimary = (screen == primaryScreen)
            let rootView = RestOverlayView(
                engine: engine,
                showControls: true,
                onSnooze: { [weak self] in self?.engine.snoozeRest() },
                onSkip: { [weak self] in self?.engine.skipRest() }
            )
            panel.contentView = NSHostingView(rootView: rootView)
            panel.setFrame(screen.frame, display: true)

            if isPrimary {
                panel.makeKeyAndOrderFront(nil)
            } else {
                panel.orderFrontRegardless()
            }

            panels.append(panel)
        }

        if animated {
            NSAnimationContext.runAnimationGroup { context in
                context.duration = 0.55
                context.timingFunction = CAMediaTimingFunction(name: .easeOut)
                for panel in panels {
                    panel.animator().alphaValue = 1
                }
            }
        }
    }

    private func hide() {
        guard isShowing else { return }
        isShowing = false
        let closingPanels = panels
        panels.removeAll()

        NSAnimationContext.runAnimationGroup({ context in
            context.duration = 0.45
            context.timingFunction = CAMediaTimingFunction(name: .easeIn)
            for panel in closingPanels {
                panel.animator().alphaValue = 0
            }
        }, completionHandler: {
            Task { @MainActor in
                for panel in closingPanels {
                    panel.orderOut(nil)
                    panel.close()
                }
            }
        })
    }

    private func closePanelsImmediately() {
        for panel in panels {
            panel.orderOut(nil)
            panel.close()
        }
        panels.removeAll()
    }
}
