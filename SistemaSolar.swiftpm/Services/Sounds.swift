import AudioToolbox
import Foundation

enum Sound {
    case pop, success, boing, fanfare
}

/// Efectos cortos. Todo lo que cambie al pasar a archivos CC0 vive en este archivo.
enum Sounds {
    /// Mismo valor que leería `@AppStorage("sonidoApagado")` (para el área de papás).
    static var isMuted: Bool {
        get { UserDefaults.standard.bool(forKey: "sonidoApagado") }
        set { UserDefaults.standard.set(newValue, forKey: "sonidoApagado") }
    }

    static func play(_ sound: Sound) {
        guard !isMuted else { return }
        AudioServicesPlaySystemSound(systemSoundID(for: sound))
    }

    // shortcut: sonidos del sistema (no suenan con el switch de silencio); al tener 4 archivos CC0 en
    // Resources/, cambiar play(_:) por AVAudioPlayer(contentsOf: Bundle.main.url(forResource:withExtension:)).
    private static func systemSoundID(for sound: Sound) -> SystemSoundID {
        switch sound {
        case .pop: return 1104      // "Tock" del teclado: toque corto
        case .success: return 1057  // "Tink": campanita breve
        case .boing: return 1053    // tono suave de aviso, no de error
        case .fanfare: return 1025  // "Fanfare.caf"
        }
    }
}
