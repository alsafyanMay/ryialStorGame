import Foundation
import AVFoundation
import SwiftData

@MainActor
final class VoicePlayer {
    static let shared = VoicePlayer()
    private var player: AVAudioPlayer?
    private(set) var lastKey: String = "home_welcome"

    func play(key: String, voices: [Voice]) {
        lastKey = key
        guard let voice = voices.first(where: { $0.key == key }) else { return }
        playAudioNamed(voice.audio)
    }

    // نسخة إضافية لزميلاتك لو ما معهم مصفوفة جاهزة في الـ View
    func play(key: String, context: ModelContext) {
        lastKey = key
        let descriptor = FetchDescriptor<Voice>(predicate: #Predicate { $0.key == key })
        guard let voice = try? context.fetch(descriptor).first else { return }
        playAudioNamed(voice.audio)
    }

    private func playAudioNamed(_ name: String) {
        let url = Bundle.main.url(forResource: name, withExtension: nil)
            ?? Bundle.main.url(forResource: name, withExtension: "mp3")
            ?? Bundle.main.url(forResource: name, withExtension: "m4a")

        guard let url else { return }

        player?.stop()
        player = try? AVAudioPlayer(contentsOf: url)
        player?.prepareToPlay()
        player?.play()
    }
}
