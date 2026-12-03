import SwiftUI

/// Contrato compartido entre diseño (Theme/) y funcionalidad (Views/). No cambiar campos sin avisar.
struct Planet: Identifiable, Hashable {
    let id: Int            // 1 = Mercurio ... 8 = Neptuno (orden desde el Sol)
    let name: String
    let color: Color       // color principal
    let accent: Color      // color secundario (bandas, manchas)
    let relativeSize: CGFloat  // 0.3...1.0, solo para dibujo (no a escala real)
    let hasRings: Bool
    let fact: String       // una frase corta, para leerse en voz alta a niños de 5-10 años

    static let all: [Planet] = [
        Planet(id: 1, name: "Mercurio", color: Color(red: 0.62, green: 0.60, blue: 0.58), accent: Color(red: 0.45, green: 0.43, blue: 0.42), relativeSize: 0.38, hasRings: false, fact: "Soy Mercurio, el más cerquita del Sol. ¡Doy la vuelta al Sol súper rápido!"),
        Planet(id: 2, name: "Venus", color: Color(red: 0.93, green: 0.80, blue: 0.50), accent: Color(red: 0.85, green: 0.65, blue: 0.35), relativeSize: 0.55, hasRings: false, fact: "Soy Venus, el planeta más caliente. ¡Mis nubes atrapan el calor!"),
        Planet(id: 3, name: "Tierra", color: Color(red: 0.25, green: 0.55, blue: 0.95), accent: Color(red: 0.30, green: 0.75, blue: 0.40), relativeSize: 0.58, hasRings: false, fact: "Soy la Tierra, ¡tu casa! Soy el único planeta con agua para nadar y vida."),
        Planet(id: 4, name: "Marte", color: Color(red: 0.88, green: 0.38, blue: 0.22), accent: Color(red: 0.65, green: 0.25, blue: 0.15), relativeSize: 0.45, hasRings: false, fact: "Soy Marte, el planeta rojo. ¡Tengo el volcán más grande de todos!"),
        Planet(id: 5, name: "Júpiter", color: Color(red: 0.85, green: 0.68, blue: 0.50), accent: Color(red: 0.70, green: 0.45, blue: 0.30), relativeSize: 1.0, hasRings: false, fact: "Soy Júpiter, el más grande. ¡Dentro de mí caben más de mil Tierras!"),
        Planet(id: 6, name: "Saturno", color: Color(red: 0.93, green: 0.83, blue: 0.58), accent: Color(red: 0.80, green: 0.68, blue: 0.45), relativeSize: 0.88, hasRings: true, fact: "Soy Saturno y tengo anillos hechos de hielo y rocas. ¡Qué bonitos!"),
        Planet(id: 7, name: "Urano", color: Color(red: 0.55, green: 0.85, blue: 0.90), accent: Color(red: 0.45, green: 0.75, blue: 0.82), relativeSize: 0.70, hasRings: false, fact: "Soy Urano y giro acostado, ¡como una pelota rodando!"),
        Planet(id: 8, name: "Neptuno", color: Color(red: 0.25, green: 0.40, blue: 0.90), accent: Color(red: 0.18, green: 0.28, blue: 0.70), relativeSize: 0.68, hasRings: false, fact: "Soy Neptuno, el más lejano. ¡Aquí soplan los vientos más fuertes!"),
    ]
}
