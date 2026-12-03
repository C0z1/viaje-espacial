import SwiftUI

/// Contrato compartido entre diseño (Theme/) y funcionalidad (Views/). No cambiar campos sin avisar.
struct Planet: Identifiable, Hashable {
    let id: Int            // 1 = Mercurio ... 8 = Neptuno (orden desde el Sol)
    let name: String
    let color: Color       // color principal
    let accent: Color      // color secundario (bandas, manchas)
    let relativeSize: CGFloat  // 0.3...1.0, solo para dibujo (no a escala real)
    let hasRings: Bool
    // El orden de estos campos es el del init memberwise de `Planet.all`.
    let voicePitch: Float  // 0.5...2.0 para AVSpeechUtterance (Mercurio agudo, Júpiter grave)
    let voiceRate: Float   // multiplica la velocidad normal de la voz (Mercurio rápido, Júpiter lento)
    let facts: [String]    // 3 frases cortas en primera persona, para leerse en voz alta a niños de 5-10 años

    /// Compatibilidad con el contrato anterior.
    var fact: String { facts[0] }

    static let all: [Planet] = [
        Planet(id: 1, name: "Mercurio", color: Color(red: 0.62, green: 0.60, blue: 0.58), accent: Color(red: 0.45, green: 0.43, blue: 0.42), relativeSize: 0.38, hasRings: false, voicePitch: 1.5, voiceRate: 1.0,
               facts: ["Soy Mercurio, el más cerquita del Sol. ¡Doy la vuelta al Sol súper rápido!", "Soy Mercurio, el planeta más pequeño. ¡Soy apenas un poquito más grande que la Luna!", "Soy Mercurio y casi no tengo aire. ¡De día hace muchísimo calor y de noche muchísimo frío!"]),
        Planet(id: 2, name: "Venus", color: Color(red: 0.93, green: 0.80, blue: 0.50), accent: Color(red: 0.85, green: 0.65, blue: 0.35), relativeSize: 0.55, hasRings: false, voicePitch: 1.3, voiceRate: 0.9,
               facts: ["Soy Venus, el planeta más caliente. ¡Mis nubes atrapan el calor!", "Soy Venus y giro al revés que casi todos los planetas. ¡Aquí el Sol sale por el oeste!", "Soy Venus, ¡casi del mismo tamaño que la Tierra! Por eso me dicen su gemela."]),
        Planet(id: 3, name: "Tierra", color: Color(red: 0.25, green: 0.55, blue: 0.95), accent: Color(red: 0.30, green: 0.75, blue: 0.40), relativeSize: 0.58, hasRings: false, voicePitch: 1.1, voiceRate: 0.85,
               facts: ["Soy la Tierra, ¡tu casa! Soy el único planeta con agua para nadar y vida.", "Soy la Tierra y tengo una Luna que me acompaña siempre.", "Soy la Tierra. ¡La mayor parte de mí está cubierta de océanos!"]),
        Planet(id: 4, name: "Marte", color: Color(red: 0.88, green: 0.38, blue: 0.22), accent: Color(red: 0.65, green: 0.25, blue: 0.15), relativeSize: 0.45, hasRings: false, voicePitch: 1.2, voiceRate: 0.9,
               facts: ["Soy Marte, el planeta rojo. ¡Tengo el volcán más grande de todos!", "Soy Marte y soy rojo porque mi suelo tiene óxido, ¡como un clavo viejo!", "Soy Marte y tengo dos lunas chiquitas: Fobos y Deimos."]),
        Planet(id: 5, name: "Júpiter", color: Color(red: 0.85, green: 0.68, blue: 0.50), accent: Color(red: 0.70, green: 0.45, blue: 0.30), relativeSize: 1.0, hasRings: false, voicePitch: 0.7, voiceRate: 0.7,
               facts: ["Soy Júpiter, el más grande. ¡Dentro de mí caben más de mil Tierras!", "Soy Júpiter y tengo la Gran Mancha Roja: ¡una tormenta más grande que la Tierra!", "Soy Júpiter y no tengo piso. ¡Estoy hecho de gas!"]),
        Planet(id: 6, name: "Saturno", color: Color(red: 0.93, green: 0.83, blue: 0.58), accent: Color(red: 0.80, green: 0.68, blue: 0.45), relativeSize: 0.88, hasRings: true, voicePitch: 0.85, voiceRate: 0.78,
               facts: ["Soy Saturno y tengo anillos hechos de hielo y rocas. ¡Qué bonitos!", "Soy Saturno y soy tan ligero que, en una tina gigante, ¡flotaría en el agua!", "Soy Saturno, el segundo planeta más grande, después de Júpiter."]),
        Planet(id: 7, name: "Urano", color: Color(red: 0.55, green: 0.85, blue: 0.90), accent: Color(red: 0.45, green: 0.75, blue: 0.82), relativeSize: 0.70, hasRings: false, voicePitch: 1.0, voiceRate: 0.8,
               facts: ["Soy Urano y giro acostado, ¡como una pelota rodando!", "Soy Urano y soy azul verdoso por un gas que se llama metano.", "Soy Urano, ¡el planeta más frío de todos! Brrr."]),
        Planet(id: 8, name: "Neptuno", color: Color(red: 0.25, green: 0.40, blue: 0.90), accent: Color(red: 0.18, green: 0.28, blue: 0.70), relativeSize: 0.68, hasRings: false, voicePitch: 0.9, voiceRate: 0.75,
               facts: ["Soy Neptuno, el más lejano. ¡Aquí soplan los vientos más fuertes!", "Soy Neptuno y tardo 165 años en dar una vuelta al Sol.", "Soy Neptuno y estoy tan lejos que necesitas un telescopio para verme."]),
    ]
}

extension Planet {
    /// Pistas para "¿Quién soy?": primera persona y SIN el nombre del planeta.
    var clues: [String] { Planet.cluesByID[id] ?? [fact] }

    /// Pista que se resuelve mirando el dibujo (color, anillos, tamaño): para la fase de 2 opciones y tras un error.
    var visualClue: String { Planet.visualClueByID[id] ?? clues[0] }

    /// Familia de color a la vista: en la fase fácil los dos planetas son de familias distintas.
    var colorFamily: Int { Planet.colorFamilyByID[id] ?? id }

    private static let visualClueByID: [Int: String] = [
        1: "Soy el más pequeñito de todos, y gris como una piedra.",
        2: "Soy amarilla como la arena y estoy tapada de nubes.",
        3: "Soy azul y verde: tengo mares y bosques.",
        4: "Soy el planeta rojo.",
        5: "Soy el más grande de todos, con rayas de colores.",
        6: "Tengo unos anillos enormes a mi alrededor.",
        7: "Soy azul clarito, como el agua de una alberca.",
        8: "Soy azul oscuro, como el mar profundo.",
    ]

    /// 1 gris, 2 arena (Venus, Júpiter, Saturno), 3 azul (Tierra, Urano, Neptuno), 4 rojo.
    private static let colorFamilyByID: [Int: Int] = [1: 1, 2: 2, 3: 3, 4: 4, 5: 2, 6: 2, 7: 3, 8: 3]

    /// Nombre como se dice dentro de una frase ("la Tierra", "Marte").
    var spokenName: String { id == 3 ? "la Tierra" : name }

    private static let cluesByID: [Int: [String]] = [
        1: ["Soy el planeta más cerquita del Sol.",
            "Soy el más pequeñito, apenas más grande que la Luna.",
            "Soy el más veloz dando vueltas alrededor del Sol."],
        2: ["Soy el planeta más caliente de todos.",
            "Giro al revés, como si diera vueltas de cabeza.",
            "Brillo tanto en el cielo que me dicen el lucero de la mañana."],
        3: ["Soy tu casa: tengo océanos, árboles y a ti.",
            "Soy el único planeta con mares de agua y con vida.",
            "La Luna y yo giramos juntas como pareja de baile."],
        4: ["Soy el planeta rojo, como un clavo oxidado.",
            "Tengo el volcán más grande de todos.",
            "Tengo dos lunas chiquitas: Fobos y Deimos."],
        5: ["Soy el más grande: caben más de mil Tierras en mí.",
            "Tengo una gran mancha roja que es una tormenta.",
            "Giro tan rápido que mi día dura menos de diez horas."],
        6: ["Tengo los anillos más grandes y brillantes.",
            "Soy tan ligero que flotaría en una tina gigante.",
            "Mis anillos son millones de pedacitos de hielo y roca."],
        7: ["Giro acostado, como una pelota rodando.",
            "Soy azul verdoso y el planeta más frío.",
            "Soy azul verdoso por un gas que se llama metano."],
        8: ["Soy el planeta más lejano del Sol.",
            "En mí soplan los vientos más fuertes.",
            "Me descubrieron con matemáticas antes de verme con telescopio."],
    ]
}
