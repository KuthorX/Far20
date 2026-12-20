import Foundation

public enum TimerPhase: String, Sendable, Equatable {
    case focusing
    case resting
    case paused
    case idlePaused
}

public struct TimerConfig: Sendable, Equatable {
    public let focusDuration: TimeInterval
    public let restDuration: TimeInterval
    public let snoozeDuration: TimeInterval
    public let idleThreshold: TimeInterval
    public let idleResumeWindow: TimeInterval

    public static let standard = TimerConfig(
        focusDuration: 20 * 60,
        restDuration: 20,
        snoozeDuration: 5 * 60,
        idleThreshold: 180,
        idleResumeWindow: 2
    )

    public init(
        focusDuration: TimeInterval = 20 * 60,
        restDuration: TimeInterval = 20,
        snoozeDuration: TimeInterval = 5 * 60,
        idleThreshold: TimeInterval = 180,
        idleResumeWindow: TimeInterval = 2
    ) {
        self.focusDuration = focusDuration
        self.restDuration = restDuration
        self.snoozeDuration = snoozeDuration
        self.idleThreshold = idleThreshold
        self.idleResumeWindow = idleResumeWindow
    }
}

public protocol ClockProvider: Sendable {
    func now() -> Date
}

public struct SystemClock: ClockProvider {
    public init() {}
    public func now() -> Date { Date() }
}

public enum TimerFormatting {
    /// Calm menu-bar label:
    /// - Focusing >= 60s: whole minutes ("20m", "19m", ... "1m") without per-second flicker
    /// - Focusing < 60s: seconds ("59s" ... "1s")
    /// - Resting: seconds ("20s" ... "1s")
    /// - Paused / IdlePaused: empty string (icon-only)
    public static func menuBarText(phase: TimerPhase, remainingSeconds: TimeInterval) -> String {
        switch phase {
        case .focusing:
            let sec = max(0, Int(ceil(remainingSeconds)))
            if sec >= 60 {
                return "\(sec / 60)m"
            } else {
                return "\(max(1, sec))s"
            }
        case .resting:
            let sec = max(0, Int(ceil(remainingSeconds)))
            return "\(sec)s"
        case .paused, .idlePaused:
            return ""
        }
    }

    /// Primary dial numeric readout:
    /// - Resting: clean integer seconds ("20" .. "0")
    /// - Focusing / Paused / IdlePaused: tabular "MM:SS"
    public static func dialText(phase: TimerPhase, remainingSeconds: TimeInterval, focusDuration: TimeInterval) -> String {
        switch phase {
        case .resting:
            return "\(max(0, Int(ceil(remainingSeconds))))"
        case .focusing, .paused:
            let total = max(0, Int(ceil(remainingSeconds)))
            let mins = total / 60
            let secs = total % 60
            return String(format: "%02d:%02d", mins, secs)
        case .idlePaused:
            let total = max(0, Int(ceil(focusDuration)))
            let mins = total / 60
            let secs = total % 60
            return String(format: "%02d:%02d", mins, secs)
        }
    }

    public static func progress(
        phase: TimerPhase,
        remainingSeconds: TimeInterval,
        config: TimerConfig
    ) -> Double {
        let ratio: Double
        switch phase {
        case .focusing, .paused:
            ratio = config.focusDuration > 0 ? remainingSeconds / config.focusDuration : 0
        case .resting:
            ratio = config.restDuration > 0 ? remainingSeconds / config.restDuration : 0
        case .idlePaused:
            ratio = 1.0
        }
        return min(1.0, max(0.0, ratio))
    }
}
