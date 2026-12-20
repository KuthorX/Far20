import AppKit
import CoreGraphics
import Foundation

/// Monitors screen lock, display/system sleep, and HID inactivity without requiring Accessibility permissions.
@MainActor
final class IdleMonitor {
    private let onSystemInactive: () -> Void
    private let onSystemActive: () -> Void
    private let onIdleSample: (TimeInterval) -> Void

    private var workspaceObservers: [NSObjectProtocol] = []
    private var distributedObservers: [NSObjectProtocol] = []

    init(
        onSystemInactive: @escaping () -> Void,
        onSystemActive: @escaping () -> Void,
        onIdleSample: @escaping (TimeInterval) -> Void
    ) {
        self.onSystemInactive = onSystemInactive
        self.onSystemActive = onSystemActive
        self.onIdleSample = onIdleSample
    }

    func start() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        let inactiveNames: [Notification.Name] = [
            NSWorkspace.willSleepNotification,
            NSWorkspace.screensDidSleepNotification,
            NSWorkspace.sessionDidResignActiveNotification
        ]
        let activeNames: [Notification.Name] = [
            NSWorkspace.didWakeNotification,
            NSWorkspace.screensDidWakeNotification,
            NSWorkspace.sessionDidBecomeActiveNotification
        ]

        for name in inactiveNames {
            let token = workspaceCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in
                    self?.onSystemInactive()
                }
            }
            workspaceObservers.append(token)
        }

        for name in activeNames {
            let token = workspaceCenter.addObserver(forName: name, object: nil, queue: .main) { [weak self] _ in
                Task { @MainActor in
                    self?.onSystemActive()
                }
            }
            workspaceObservers.append(token)
        }

        let distributed = DistributedNotificationCenter.default()
        let lockToken = distributed.addObserver(
            forName: Notification.Name("com.apple.screenIsLocked"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.onSystemInactive()
            }
        }
        let unlockToken = distributed.addObserver(
            forName: Notification.Name("com.apple.screenIsUnlocked"),
            object: nil,
            queue: .main
        ) { [weak self] _ in
            Task { @MainActor in
                self?.onSystemActive()
            }
        }
        distributedObservers.append(contentsOf: [lockToken, unlockToken])
    }

    func sampleIdleTime() {
        guard let anyInput = CGEventType(rawValue: UInt32.max) else { return }
        let seconds = CGEventSource.secondsSinceLastEventType(
            .combinedSessionState,
            eventType: anyInput
        )
        if seconds.isFinite && seconds >= 0 {
            onIdleSample(seconds)
        }
    }

    func stop() {
        let workspaceCenter = NSWorkspace.shared.notificationCenter
        for token in workspaceObservers {
            workspaceCenter.removeObserver(token)
        }
        workspaceObservers.removeAll()

        let distributed = DistributedNotificationCenter.default()
        for token in distributedObservers {
            distributed.removeObserver(token)
        }
        distributedObservers.removeAll()
    }
}
