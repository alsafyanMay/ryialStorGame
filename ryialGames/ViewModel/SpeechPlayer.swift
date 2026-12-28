import AVFoundation

/// يشغّل التسجيلات من مجلد Sounds، وإذا ما لقى التسجيل يقرأ النص بصوت الجهاز. كله بدون إنترنت.
final class SpeechPlayer {
    private let synthesizer = AVSpeechSynthesizer()
    private var player: AVQueuePlayer?

    /// يشغّل التسجيلات ورا بعض. `text` هو البديل إذا فيه ملف ناقص.
    func play(_ recordings: [String], orSpeak text: String) {
        let urls = recordings.compactMap { Bundle.main.url(forResource: $0, withExtension: "mp3") }
        guard !urls.isEmpty, urls.count == recordings.count else {
            speak(text)
            return
        }
        stop()
        activateAudio()
        let queue = AVQueuePlayer(items: urls.map { AVPlayerItem(url: $0) })
        player = queue
        queue.play()
    }

    func speak(_ text: String) {
        stop()
        activateAudio()
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = AVSpeechSynthesisVoice(language: "ar-SA")
        utterance.rate = 0.42
        synthesizer.speak(utterance)
    }

    func stop() {
        player?.pause()
        player = nil
        synthesizer.stopSpeaking(at: .immediate)
    }

    /// يشتغل الصوت حتى لو الجهاز على الصامت، نفس `VoicePlayer`.
    private func activateAudio() {
        try? AVAudioSession.sharedInstance().setCategory(.playback)
        try? AVAudioSession.sharedInstance().setActive(true)
    }
}
