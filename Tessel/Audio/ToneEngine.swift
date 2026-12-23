import AVFoundation
import Foundation

/// Synthesized glass and marimba tones. No audio files are bundled.
final class ToneEngine {
    private let engine = AVAudioEngine()
    private let player = AVAudioPlayerNode()
    private var started = false

    init() {
        engine.attach(player)
        let format = AVAudioFormat(standardFormatWithSampleRate: 44_100, channels: 1)
        if let format {
            engine.connect(player, to: engine.mainMixerNode, format: format)
        }
        engine.mainMixerNode.outputVolume = 0.55
    }

    func tap() {
        play(frequency: 784, duration: 0.09, brightness: 0.35)
    }

    func seam() {
        play(frequency: 988, duration: 0.12, brightness: 0.55)
    }

    func locked() {
        play(frequency: 196, duration: 0.08, brightness: 0.1)
    }

    func solved() {
        play(frequency: 523.25, duration: 0.18, brightness: 0.4)
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.12) { [weak self] in
            self?.play(frequency: 659.25, duration: 0.2, brightness: 0.45)
        }
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.24) { [weak self] in
            self?.play(frequency: 783.99, duration: 0.28, brightness: 0.5)
        }
    }

    private func play(frequency: Double, duration: Double, brightness: Double) {
        startIfNeeded()
        guard started, let buffer = makeBuffer(frequency: frequency, duration: duration, brightness: brightness) else {
            return
        }
        player.scheduleBuffer(buffer, completionHandler: nil)
        if !player.isPlaying {
            player.play()
        }
    }

    private func startIfNeeded() {
        guard !started else { return }
        do {
            try AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try AVAudioSession.sharedInstance().setActive(true)
            try engine.start()
            started = true
        } catch {
            started = false
        }
    }

    private func makeBuffer(frequency: Double, duration: Double, brightness: Double) -> AVAudioPCMBuffer? {
        let sampleRate = 44_100.0
        let frames = AVAudioFrameCount(sampleRate * duration)
        guard let format = AVAudioFormat(standardFormatWithSampleRate: sampleRate, channels: 1),
              let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frames),
              let samples = buffer.floatChannelData?[0]
        else {
            return nil
        }
        buffer.frameLength = frames
        for i in 0..<Int(frames) {
            let t = Double(i) / sampleRate
            let envelope = exp(-t * (7.5 - brightness * 2))
            let fundamental = sin(2 * .pi * frequency * t)
            let partial = sin(2 * .pi * frequency * 2.01 * t) * brightness
            let glass = sin(2 * .pi * frequency * 3.02 * t) * brightness * 0.25
            samples[i] = Float((fundamental + partial + glass) * envelope * 0.22)
        }
        return buffer
    }
}
