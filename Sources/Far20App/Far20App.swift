import AppKit
import Far20Core
import SwiftUI

@main
@MainActor
struct Far20Main {
    static func main() {
        let app = NSApplication.shared
        let delegate = AppDelegate()
        app.delegate = delegate
        app.setActivationPolicy(.regular)
        app.run()
    }
}

@MainActor
final class AppDelegate: NSObject, NSApplicationDelegate {
    private let engine = TimerEngine()
    private let chimePlayer = ChimePlayer()

    private var statusBarController: StatusBarController?
    private var restOverlayController: RestOverlayController?
    private var idleMonitor: IdleMonitor?
    private var standaloneWindow: NSWindow?
    private var heartbeatTimer: Timer?
    private var activityToken: NSObjectProtocol?

    func applicationDidFinishLaunching(_ notification: Notification) {
        configureMainMenu()

        // Prevent App Nap from stalling the 20-minute focus clock
        activityToken = ProcessInfo.processInfo.beginActivity(
            options: [.userInitiatedAllowingIdleSystemSleep, .latencyCritical],
            reason: "Maintain accurate 20-20-20 eye care timer"
        )

        let overlay = RestOverlayController(engine: engine)
        self.restOverlayController = overlay

        let statusBar = StatusBarController(
            engine: engine,
            onOpenWindow: { [weak self] in self?.showStandaloneWindow() },
            onQuit: { NSApp.terminate(nil) }
        )
        self.statusBarController = statusBar

        engine.onStateDidChange = { [weak self] in
            self?.statusBarController?.updateStatusItem()
            self?.restOverlayController?.syncVisibility()
        }
        engine.onRestStarted = { [weak self] in
            self?.statusBarController?.closePopover()
            self?.restOverlayController?.syncVisibility()
        }
        engine.onRestCompleted = { [weak self] in
            guard let self else { return }
            if self.engine.isSoundEnabled {
                self.chimePlayer.playCompletionChime()
            }
        }

        let monitor = IdleMonitor(
            onSystemInactive: { [weak self] in
                self?.engine.handleSystemInactive()
            },
            onSystemActive: { [weak self] in
                self?.engine.handleSystemActive()
            },
            onIdleSample: { [weak self] seconds in
                self?.engine.handleIdleDuration(seconds)
            }
        )
        monitor.start()
        self.idleMonitor = monitor

        // 0.25s heartbeat for crisp second boundary alignment with negligible CPU overhead
        let timer = Timer(timeInterval: 0.25, repeats: true) { [weak self] _ in
            Task { @MainActor in
                self?.heartbeat()
            }
        }
        timer.tolerance = 0.05
        RunLoop.main.add(timer, forMode: .common)
        self.heartbeatTimer = timer

        showStandaloneWindow()
    }

    func applicationWillTerminate(_ notification: Notification) {
        heartbeatTimer?.invalidate()
        idleMonitor?.stop()
        if let activityToken {
            ProcessInfo.processInfo.endActivity(activityToken)
        }
    }

    func applicationShouldTerminateAfterLastWindowClosed(_ sender: NSApplication) -> Bool {
        // Keep running quietly in the top Menu Bar when the standalone window is closed
        false
    }

    func applicationShouldHandleReopen(_ sender: NSApplication, hasVisibleWindows flag: Bool) -> Bool {
        if !flag {
            showStandaloneWindow()
        } else {
            standaloneWindow?.makeKeyAndOrderFront(nil)
        }
        return true
    }

    private func heartbeat() {
        idleMonitor?.sampleIdleTime()
        engine.tick()
    }

    private func showStandaloneWindow() {
        if standaloneWindow == nil {
            let window = NSWindow(
                contentRect: NSRect(x: 0, y: 0, width: 280, height: 332),
                styleMask: [.titled, .closable, .miniaturizable, .fullSizeContentView],
                backing: .buffered,
                defer: false
            )
            window.title = "Far20"
            window.titleVisibility = .hidden
            window.titlebarAppearsTransparent = true
            window.isOpaque = false
            window.backgroundColor = .clear
            window.isMovableByWindowBackground = true
            window.isReleasedWhenClosed = false
            window.standardWindowButton(.zoomButton)?.isHidden = true
            window.contentViewController = NSHostingController(
                rootView: StandaloneWindowView(engine: engine)
            )
            window.center()
            self.standaloneWindow = window
        }

        standaloneWindow?.makeKeyAndOrderFront(nil)
        NSApp.activate(ignoringOtherApps: true)
    }

    private func configureMainMenu() {
        let mainMenu = NSMenu()

        let appMenuItem = NSMenuItem()
        let appMenu = NSMenu()
        appMenu.addItem(
            withTitle: "Quit Far20",
            action: #selector(NSApplication.terminate(_:)),
            keyEquivalent: "q"
        )
        appMenuItem.submenu = appMenu
        mainMenu.addItem(appMenuItem)

        let windowMenuItem = NSMenuItem()
        let windowMenu = NSMenu(title: "Window")
        windowMenu.addItem(
            withTitle: "Close",
            action: #selector(NSWindow.performClose(_:)),
            keyEquivalent: "w"
        )
        windowMenuItem.submenu = windowMenu
        mainMenu.addItem(windowMenuItem)

        NSApp.mainMenu = mainMenu
    }
}
