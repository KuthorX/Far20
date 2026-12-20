import AVFoundation
import Foundation

/// Synthesizes a soft, warm singing-bowl chime on the fly with zero bundled audio files.
@MainActor
public final class ChimePlayer {
    private var engine: AVAudioEngine?
    private var playerNode: AVAudioPlayerNode?
    private var cachedBuffer: AVAudioPCMBuffer?

    public init() {}

    public func playCompletionChime() {
        do {
            let engine = self.engine ?? AVAudioEngine()
            let player = self.playerNode ?? AVAudioPlayerNode()

            let sampleRate: Double = 44_100
            guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1) else {
                return
            }

            if self.engine == nil {
                engine.attach(player)
                engine.connect(player, to: engine.mainMixerNode, format: format)
                self.engine = engine
                self.playerNode = player
            }

            let buffer = cachedBuffer ?? makeHarmonicBuffer(format: format, duration: 0.95)
            cachedBuffer = buffer
            guard let buffer else { return }

            if !engine.isRunning {
                try engine.start()
            }

            player.stop()
            player.scheduleBuffer(buffer, at: nil, options: []) { [weak self] in
                Task { @MainActor in
                    self?.stopIfIdle()
                }
            }
            player.play()
        } catch {
            // Audio output may be unavailable (e.g., headless CI); fail silently.
        }
    }

    private func stopIfIdle() {
        guard let player = playerNode, !player.isPlaying else { return }
        engine?.pause()
    }

    private func makeHarmonicBuffer(format: AVAudioFormat, duration: Double) -> AVAudioPCMBuffer? {
        let sampleRate = format.sampleRate
        let frameCount = AVAudioFrameCount(sampleRate * duration)
        guard let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount) else {
            return nil
        }
        buffer.frameLength = frameCount
        guard let channelData = buffer.floatChannelData?[0] else { return nil }

        // Soft 528 Hz fundamental + subtle octave & fifth overtones (calm acoustic bell)
        let f1 = 528.0
        let f2 = 1056.0
        let f3 = 792.0
        let attackTime = 0.018

        for i in 0..<Int(frameCount) {
            let t = Double(i) / sampleRate
            let attack = t < attackTime ? 0.5 * (1.0 - cos(.pi * t / attackTime)) : 1.0
            let decay1 = exp(-3.4 * t)
            let decay2 = exp(-5.6 * t)
            let decay3 = exp(-4.8 * t)

            let s1 = sin(2.0 * .pi * f1 * t) * 0.14 * decay1
            let s2 = sin(2.0 * .pi * f2 * t) * 0.035 * decay2
            let s3 = sin(2.0 * .pi * f3 * t) * 0.025 * decay3

            channelData[i] = Float((s1 + s2 + s3) * attack)
        }

        return buffer
    }
}
