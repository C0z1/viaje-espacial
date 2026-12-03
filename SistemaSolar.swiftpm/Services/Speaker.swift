import AVFoundation

/// Voz en español para niños que todavía no leen.
@MainActor
final class Speaker {
    static let shared = Speaker()

    private let synthesizer = AVSpeechSynthesizer()
    private let voice: AVSpeechSynthesisVoice?

    private init() {
        // .playback: suena aunque el iPad tenga el switch de silencio.
        let session = AVAudioSession.sharedInstance()
        try? session.setCategory(.playback, mode: .spokenAudio, options: [.duckOthers])
        try? session.setActive(true)

        voice = AVSpeechSynthesisVoice(language: "es-MX")
            ?? AVSpeechSynthesisVoice(language: "es-ES")
            ?? AVSpeechSynthesisVoice.speechVoices().first(where: { $0.language.hasPrefix("es") })
    }

    /// `rate` multiplica la velocidad normal; 0.85 = un poco lento para niños.
    func say(_ text: String, pitch: Float = 1.1, rate: Float = 0.85) {
        if synthesizer.isSpeaking {
            synthesizer.stopSpeaking(at: .immediate)
        }
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * rate
        utterance.pitchMultiplier = pitch
        synthesizer.speak(utterance)
    }

    func stop() {
        synthesizer.stopSpeaking(at: .immediate)
    }

    /// Agrega una frase después de la actual, sin interrumpirla.
    func queue(_ text: String, pitch: Float = 1.1, rate: Float = 0.85) {
        let utterance = AVSpeechUtterance(string: text)
        utterance.voice = voice
        utterance.rate = AVSpeechUtteranceDefaultSpeechRate * rate
        utterance.pitchMultiplier = pitch
        synthesizer.speak(utterance)
    }

    func queue(_ text: String, as planet: Planet) {
        queue(text, pitch: planet.voicePitch, rate: planet.voiceRate)
    }

    /// Habla con la voz propia del planeta.
    func say(_ text: String, as planet: Planet) {
        say(text, pitch: planet.voicePitch, rate: planet.voiceRate)
    }
}
