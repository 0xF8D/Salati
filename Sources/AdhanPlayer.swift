// صلاتي — © 0xF8D · Voidenns

import AVFoundation
import Foundation

/// تجربة صوت الأذان من الإعدادات
final class AdhanPlayer: NSObject, ObservableObject, AVAudioPlayerDelegate {
    static let shared = AdhanPlayer()

    @Published private(set) var playing = false
    private var player: AVAudioPlayer?

    func toggle() {
        if playing { stop() } else { play() }
    }

    func play() {
        guard let url = Bundle.main.url(forResource: "adhan", withExtension: "wav") else { return }
        try? AVAudioSession.sharedInstance().setCategory(.playback, mode: .default)
        try? AVAudioSession.sharedInstance().setActive(true)
        player = try? AVAudioPlayer(contentsOf: url)
        player?.delegate = self
        player?.play()
        playing = player?.isPlaying ?? false
    }

    func stop() {
        player?.stop()
        player = nil
        playing = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
    }

    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        DispatchQueue.main.async { self.stop() }
    }
}
