import AVFoundation
import UIKit

class SoundManager {
    static let shared = SoundManager()

    private var players: [String: AVAudioPlayer] = [:]
    private var enabled: Bool = true

    private init() {
        setupAudioSession()
        preloadSounds()
    }

    private func setupAudioSession() {
        try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
    }

    var isEnabled: Bool {
        get { enabled }
        set { enabled = newValue }
    }

    private func preloadSounds() {
        // We generate synthetic sounds via system sounds since no audio assets are bundled
        // Real audio assets can replace these
    }

    func playSelect() {
        guard enabled else { return }
        AudioServicesPlaySystemSound(1104)
    }

    func playPush() {
        guard enabled else { return }
        AudioServicesPlaySystemSound(1105)
    }

    func playChainCollision() {
        guard enabled else { return }
        AudioServicesPlaySystemSound(1106)
    }

    func playHonorFall() {
        guard enabled else { return }
        AudioServicesPlaySystemSound(1107)
    }

    func playFlowerExplosion() {
        guard enabled else { return }
        AudioServicesPlaySystemSound(1109)
    }

    func playAllFallen() {
        guard enabled else { return }
        // Use a success-ish system sound
        AudioServicesPlaySystemSound(1016)
    }

    func playStarReveal(count: Int) {
        guard enabled else { return }
        let delay = Double(count - 1) * 0.2
        DispatchQueue.main.asyncAfter(deadline: .now() + delay) {
            AudioServicesPlaySystemSound(1057)
        }
    }
}
