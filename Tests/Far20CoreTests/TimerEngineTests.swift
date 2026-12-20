import Foundation
import Testing
@testable import Far20Core

final class FakeClock: ClockProvider, @unchecked Sendable {
    private let lock = NSLock()
    private var current: Date

    init(_ start: Date = Date(timeIntervalSince1970: 1_700_000_000)) {
        self.current = start
    }

    func now() -> Date {
        lock.withLock { current }
    }

    func advance(by seconds: TimeInterval) {
        lock.withLock {
            current = current.addingTimeInterval(seconds)
        }
    }
}

@MainActor
struct TimerEngineTests {
    @Test func fullCycleTransitionsFocusToRestAndBackWithChime() {
        let clock = FakeClock()
        let engine = TimerEngine(config: .standard, clock: clock, defaults: nil)

        var restStartCount = 0
        var restCompleteCount = 0
        engine.onRestStarted = { restStartCount += 1 }
        engine.onRestCompleted = { restCompleteCount += 1 }

        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 1200)
        #expect(engine.menuBarText == "20m")
        #expect(engine.dialText == "20:00")

        // Advance 10 minutes
        clock.advance(by: 600)
        engine.tick()
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 600)
        #expect(engine.menuBarText == "10m")
        #expect(engine.dialText == "10:00")

        // Advance remaining 10 minutes -> enters 20s rest
        clock.advance(by: 600)
        engine.tick()
        #expect(engine.phase == .resting)
        #expect(engine.remainingSeconds == 20)
        #expect(engine.menuBarText == "20s")
        #expect(engine.dialText == "20")
        #expect(restStartCount == 1)
        #expect(restCompleteCount == 0)

        // Advance 12s into rest
        clock.advance(by: 12)
        engine.tick()
        #expect(engine.phase == .resting)
        #expect(engine.remainingSeconds == 8)
        #expect(engine.menuBarText == "8s")
        #expect(engine.dialText == "8")

        // Advance final 8s -> completes rest, fires chime, starts fresh 20m focus
        clock.advance(by: 8)
        engine.tick()
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 1200)
        #expect(restCompleteCount == 1)
    }

    @Test func manualPausePreservesRemainingAndSurvivesLockUnlock() {
        let clock = FakeClock()
        let engine = TimerEngine(config: .standard, clock: clock, defaults: nil)

        clock.advance(by: 300)
        engine.tick()
        #expect(engine.remainingSeconds == 900)

        engine.togglePause()
        #expect(engine.phase == .paused)
        #expect(engine.menuBarText == "")
        #expect(engine.remainingSeconds == 900)

        // Screen lock / unlock and idle events must NOT override manual pause
        engine.handleSystemInactive()
        #expect(engine.phase == .paused)
        engine.handleSystemActive()
        #expect(engine.phase == .paused)
        engine.handleIdleDuration(500)
        #expect(engine.phase == .paused)
        engine.handleIdleDuration(0)
        #expect(engine.phase == .paused)

        // Resume picks up from 900s
        clock.advance(by: 120)
        engine.togglePause()
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 900)
    }

    @Test func skipAndSnoozeBehaveCorrectlyDuringRest() {
        let clock = FakeClock()
        let engine = TimerEngine(config: .standard, clock: clock, defaults: nil)

        var completed = 0
        engine.onRestCompleted = { completed += 1 }

        // Trigger rest now and skip -> resets to full 20m without chime
        engine.startRestNow()
        #expect(engine.phase == .resting)
        engine.skipRest()
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 1200)
        #expect(completed == 0)

        // Trigger rest now and snooze -> sets 5m focus without chime
        engine.startRestNow()
        engine.snoozeRest()
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 300)
        #expect(engine.menuBarText == "5m")
        #expect(completed == 0)
    }

    @Test func screenLockAndIdleAutoPauseThenResetOnReturn() {
        let clock = FakeClock()
        let engine = TimerEngine(config: .standard, clock: clock, defaults: nil)

        clock.advance(by: 500)
        engine.tick()
        #expect(engine.remainingSeconds == 700)

        // System lock pauses to idlePaused
        engine.handleSystemInactive()
        #expect(engine.phase == .idlePaused)
        #expect(engine.menuBarText == "")

        // Unlock resets to fresh 20m focus
        clock.advance(by: 600)
        engine.handleSystemActive()
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 1200)

        // HID idle >= 180s transitions to idlePaused
        clock.advance(by: 400)
        engine.tick()
        engine.handleIdleDuration(179)
        #expect(engine.phase == .focusing)
        engine.handleIdleDuration(180)
        #expect(engine.phase == .idlePaused)

        // Input resumes (< 2s idle) -> fresh 20m focus
        engine.handleIdleDuration(0.2)
        #expect(engine.phase == .focusing)
        #expect(engine.remainingSeconds == 1200)
    }

    @Test func menuBarFormattingAtBoundaries() {
        #expect(TimerFormatting.menuBarText(phase: .focusing, remainingSeconds: 1200) == "20m")
        #expect(TimerFormatting.menuBarText(phase: .focusing, remainingSeconds: 1199) == "19m")
        #expect(TimerFormatting.menuBarText(phase: .focusing, remainingSeconds: 119) == "1m")
        #expect(TimerFormatting.menuBarText(phase: .focusing, remainingSeconds: 60) == "1m")
        #expect(TimerFormatting.menuBarText(phase: .focusing, remainingSeconds: 59) == "59s")
        #expect(TimerFormatting.menuBarText(phase: .focusing, remainingSeconds: 1) == "1s")
        #expect(TimerFormatting.menuBarText(phase: .resting, remainingSeconds: 20) == "20s")
        #expect(TimerFormatting.menuBarText(phase: .resting, remainingSeconds: 0.2) == "1s")
        #expect(TimerFormatting.menuBarText(phase: .paused, remainingSeconds: 600) == "")
        #expect(TimerFormatting.menuBarText(phase: .idlePaused, remainingSeconds: 1200) == "")
    }
}
