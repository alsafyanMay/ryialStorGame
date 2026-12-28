import Foundation
import AVFoundation
import SwiftData

@MainActor
final class VoicePlayer {
    static let shared = VoicePlayer()
    private var player: AVAudioPlayer?
    private(set) var lastKey: String = "home_welcome"

    func play(key: String, voices: [Voice]) { //تشغل الصوت بعد مانمرر الكويري لها
        lastKey = key
        guard let voice = voices.first(where: { $0.key == key }) else {
            print("❌ ما فيه صوت بالمفتاح \(key) - عدد الأصوات: \(voices.count)")
            return
        }
        playAudioNamed(voice.audio)
    }

    // نسخة إضافية لزميلاتك لو ما معهم مصفوفة جاهزة في الـ View
    func play(key: String, context: ModelContext) { // لو ماعندك الكويري جاهزه
        lastKey = key
        let descriptor = FetchDescriptor<Voice>(predicate: #Predicate { $0.key == key })
        guard let voice = try? context.fetch(descriptor).first else {
            print("❌ ما فيه صوت بالمفتاح \(key)")
            return
        }
        playAudioNamed(voice.audio)
    }

    private func playAudioNamed(_ name: String) {
        let url = Bundle.main.url(forResource: name, withExtension: nil)
            ?? Bundle.main.url(forResource: name, withExtension: "mp3")
            ?? Bundle.main.url(forResource: name, withExtension: "m4a")
            ?? Bundle.main.url(forResource: name, withExtension: "wav")

        guard let url else {
            print("❌ ملف الصوت ناقص: \(name)")
            return
        }

        do {
            // يشتغل الصوت حتى لو الجهاز على الصامت
            try AVAudioSession.sharedInstance().setCategory(.playback)
            try AVAudioSession.sharedInstance().setActive(true)

            player?.stop()
            player = try AVAudioPlayer(contentsOf: url)
            player?.prepareToPlay()
            let started = player?.play() ?? false
            print(started ? "▶️ يشغّل: \(url.lastPathComponent)" : "❌ ما بدأ التشغيل: \(url.lastPathComponent)")
        } catch {
            print("❌ خطأ في الصوت: \(error)")
        }
    }

    func stop() {
        player?.stop()
    }

    /// كل شاشة توقف أصواتها هي بس، عشان ما تقطع صوت الشاشة اللي بعدها.
    func stop(ifKeyStartsWith prefix: String) {
        if lastKey.hasPrefix(prefix) { stop() }
    }
}
