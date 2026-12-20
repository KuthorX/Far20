import Foundation
import Observation

@MainActor
@Observable
public final class TimerEngine {
    public private(set) var phase: TimerPhase
    public private(set) var remainingSeconds: TimeInterval
    public private(set) var isSoundEnabled: Bool
    public let config: TimerConfig

    @ObservationIgnored private let clock: ClockProvider
    @ObservationIgnored private let defaults: UserDefaults?
    @ObservationIgnored private var targetDeadline: Date?
    @ObservationIgnored private static let soundDefaultsKey = "far20.soundEnabled"

    @ObservationIgnored public var onRestStarted: (() -> Void)?
    @ObservationIgnored public var onRestCompleted: (() -> Void)?
    @ObservationIgnored public var onStateDidChange: (() -> Void)?

    public init(
        config: TimerConfig = .standard,
        clock: ClockProvider = SystemClock(),
        defaults: UserDefaults? = .standard,
        autoStart: Bool = true
    ) {
        self.config = config
        self.clock = clock
        self.defaults = defaults
        if let defaults, defaults.object(forKey: Self.soundDefaultsKey) != nil {
            self.isSoundEnabled = defaults.bool(forKey: Self.soundDefaultsKey)
        } else {
            self.isSoundEnabled = true
        }

        if autoStart {
            self.phase = .focusing
            self.remainingSeconds = config.focusDuration
            self.targetDeadline = clock.now().addingTimeInterval(config.focusDuration)
        } else {
            self.phase = .paused
            self.remainingSeconds = config.focusDuration
            self.targetDeadline = nil
        }
    }

    public var menuBarText: String {
        TimerFormatting.menuBarText(phase: phase, remainingSeconds: remainingSeconds)
    }

    public var dialText: String {
        TimerFormatting.dialText(
            phase: phase,
            remainingSeconds: remainingSeconds,
            focusDuration: config.focusDuration
        )
    }

    public var progress: Double {
        TimerFormatting.progress(phase: phase, remainingSeconds: remainingSeconds, config: config)
    }

    public var isRunning: Bool {
        phase == .focusing || phase == .resting
    }

    public func tick() {
        guard let deadline = targetDeadline else { return }
        let now = clock.now()
        let remaining = deadline.timeIntervalSince(now)

        if remaining > 0 {
            remainingSeconds = remaining
            onStateDidChange?()
            return
        }

        switch phase {
        case .focusing:
            enterResting(now: now)
        case .resting:
            enterFocusing(duration: config.focusDuration, now: now)
            onRestCompleted?()
        case .paused, .idlePaused:
            targetDeadline = nil
        }
    }

    public func togglePause() {
        let now = clock.now()
        switch phase {
        case .focusing:
            if let deadline = targetDeadline {
                remainingSeconds = max(1, deadline.timeIntervalSince(now))
            }
            phase = .paused
            targetDeadline = nil
            onStateDidChange?()
        case .paused:
            let resumeDuration = remainingSeconds > 0 ? remainingSeconds : config.focusDuration
            enterFocusing(duration: resumeDuration, now: now)
        case .idlePaused:
            enterFocusing(duration: config.focusDuration, now: now)
        case .resting:
            phase = .paused
            remainingSeconds = config.focusDuration
            targetDeadline = nil
            onStateDidChange?()
        }
    }

    public func resetFocus() {
        enterFocusing(duration: config.focusDuration, now: clock.now())
    }

    public func startRestNow() {
        enterResting(now: clock.now())
    }

    public func skipRest() {
        guard phase == .resting else { return }
        enterFocusing(duration: config.focusDuration, now: clock.now())
    }

    public func snoozeRest() {
        guard phase == .resting else { return }
        enterFocusing(duration: config.snoozeDuration, now: clock.now())
    }

    public func toggleSound() {
        isSoundEnabled.toggle()
        defaults?.set(isSoundEnabled, forKey: Self.soundDefaultsKey)
        onStateDidChange?()
    }

    /// Called on screen lock, display sleep, or system sleep.
    /// Respects manual `.paused` state so unlocking does not override user intent.
    public func handleSystemInactive() {
        guard phase != .paused, phase != .idlePaused else { return }
        phase = .idlePaused
        remainingSeconds = config.focusDuration
        targetDeadline = nil
        onStateDidChange?()
    }

    /// Called on screen unlock, display wake, or system wake.
    public func handleSystemActive() {
        guard phase == .idlePaused else { return }
        enterFocusing(duration: config.focusDuration, now: clock.now())
    }

    /// Called periodically with HID idle seconds from CoreGraphics.
    public func handleIdleDuration(_ idleSeconds: TimeInterval) {
        switch phase {
        case .focusing:
            if idleSeconds >= config.idleThreshold {
                phase = .idlePaused
                remainingSeconds = config.focusDuration
                targetDeadline = nil
                onStateDidChange?()
            }
        case .idlePaused:
            if idleSeconds < config.idleResumeWindow {
                enterFocusing(duration: config.focusDuration, now: clock.now())
            }
        case .paused, .resting:
            break
        }
    }

    // MARK: - Private transitions

    private func enterFocusing(duration: TimeInterval, now: Date) {
        phase = .focusing
        remainingSeconds = duration
        targetDeadline = now.addingTimeInterval(duration)
        onStateDidChange?()
    }

    private func enterResting(now: Date) {
        phase = .resting
        remainingSeconds = config.restDuration
        targetDeadline = now.addingTimeInterval(config.restDuration)
        onRestStarted?()
        onStateDidChange?()
    }
}
