import AVFoundation
import Foundation

enum Sound: String, CaseIterable {
    case pop, success, boing, fanfare
}

/// Efectos cortos: 4 .wav propios (sintetizados, sin licencias) en Resources/.
/// Suenan aunque el iPad esté en silencio, porque Speaker configura la sesión como .playback.
@MainActor
enum Sounds {
    /// Mismo valor que `@AppStorage("sonidoApagado")` (área de papás).
    static var isMuted: Bool {
        get { UserDefaults.standard.bool(forKey: "sonidoApagado") }
        set { UserDefaults.standard.set(newValue, forKey: "sonidoApagado") }
    }

    private static var players: [Sound: AVAudioPlayer] = {
        #if SWIFT_PACKAGE
        let bundle = Bundle.module
        #else
        let bundle = Bundle.main
        #endif
        var result: [Sound: AVAudioPlayer] = [:]
        for sound in Sound.allCases {
            guard let url = bundle.url(forResource: sound.rawValue, withExtension: "wav"),
                  let player = try? AVAudioPlayer(contentsOf: url) else { continue }
            player.volume = 0.7
            player.prepareToPlay()
            result[sound] = player
        }
        return result
    }()

    static func play(_ sound: Sound) {
        guard !isMuted, let player = players[sound] else { return }
        player.currentTime = 0
        player.play()
    }
}
