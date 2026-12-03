import SwiftUI

/// Puerta para adultos: una suma escrita que un niño de 5–6 años no resuelve por accidente.
@MainActor
struct AdultGate: View {
    @Environment(\.dismiss) private var dismiss
    @State private var a = Int.random(in: 6...9)
    @State private var b = Int.random(in: 6...9)
    @State private var answer = ""
    @State private var isOpen = false
    @State private var missed = false

    var body: some View {
        NavigationStack {
            if isOpen {
                AdultArea()
            } else {
                gate
            }
        }
        .onAppear { Speaker.shared.stop() }
    }

    private var gate: some View {
        VStack(spacing: 24) {
            Image(systemName: "lock.fill")
                .font(.system(size: 48))
                .foregroundStyle(Theme.gold)
            Text("Solo para adultos")
                .font(.title.bold())
            Text("\(a) + \(b) = ?")
                .font(.system(size: 44, weight: .bold, design: .rounded))
                .accessibilityIdentifier("puerta-pregunta")
            TextField("Respuesta", text: $answer)
                .keyboardType(.numberPad)
                .font(.title)
                .multilineTextAlignment(.center)
                .textFieldStyle(.roundedBorder)
                .frame(maxWidth: 220)
                .onSubmit(check)
                .accessibilityIdentifier("puerta-respuesta")
            if missed {
                Text("Esa no es. Prueba con esta otra.")
                    .foregroundStyle(.secondary)
            }
            Button("Entrar", action: check)
                .buttonStyle(.borderedProminent)
                .controlSize(.large)
                .accessibilityIdentifier("puerta-entrar")
        }
        .padding(32)
        .toolbar {
            ToolbarItem(placement: .cancellationAction) {
                Button("Cancelar") { dismiss() }
            }
        }
    }

    private func check() {
        if Int(answer.trimmingCharacters(in: .whitespaces)) == a + b {
            isOpen = true
        } else {
            missed = true
            answer = ""
            a = Int.random(in: 6...9)
            b = Int.random(in: 6...9)
        }
    }
}

/// Área de adultos: qué descubrió el niño, ajustes y la promesa de privacidad.
@MainActor
struct AdultArea: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage(Passport.ageKey) private var age = 1
    @AppStorage("sonidoApagado") private var muted = false
    @State private var stamps = AdultArea.readStamps()
    @State private var visited = Passport.visited
    @State private var confirmReset = false

    private static let talkAbout = [
        "¿Qué planeta te gustaría visitar y qué llevarías?",
        "¿Por qué crees que Marte es rojo?",
        "Si saltaras en la Luna, ¿hasta dónde llegarías?",
        "¿Cuántas Tierras crees que caben en Júpiter?",
        "Esta noche, ¿buscamos la Luna o Venus en el cielo?",
        "Cuando aquí es de noche, ¿dónde crees que es de día?",
    ]

    private static func readStamps() -> [Int] {
        Passport.games.map { Passport.stamps($0.key) }
    }

    var body: some View {
        Form {
            Section("Lo que descubrió") {
                LabeledContent("Planetas visitados", value: "\(visited.count) de 8")
                if !visited.isEmpty {
                    Text(visited.compactMap { id in Planet.all.first { $0.id == id }?.name }.joined(separator: ", "))
                        .foregroundStyle(.secondary)
                }
                ForEach(Array(Passport.games.enumerated()), id: \.offset) { index, game in
                    LabeledContent(game.name, value: stamps[index] == 1 ? "1 estampa" : "\(stamps[index]) estampas")
                }
            }

            Section {
                Picker("Edad", selection: $age) {
                    ForEach(0..<3, id: \.self) { index in
                        Text(Passport.ageNames[index]).tag(index)
                    }
                }
                .pickerStyle(.segmented)
                .accessibilityIdentifier("adultos-edad")
                Toggle("Efectos de sonido", isOn: Binding(get: { !muted }, set: { muted = !$0 }))
                    .accessibilityIdentifier("adultos-sonido")
            } header: {
                Text("Ajustes")
            } footer: {
                Text("La edad elige con qué tan difícil empiezan ¿Quién soy?, Memorama y ¿Quién es más grande? La voz siempre suena: guía a quien todavía no lee.")
            }

            Section("Para platicar después de jugar") {
                ForEach(AdultArea.talkAbout, id: \.self) { Text($0) }
            }

            Section {
                Button("Borrar progreso", role: .destructive) { confirmReset = true }
                    .accessibilityIdentifier("adultos-borrar")
            } footer: {
                Text("Borra estampas y planetas visitados. La edad y el color del traje se quedan.")
            }

            Section("Nuestra promesa") {
                Label("Sin anuncios", systemImage: "nosign")
                Label("Sin compras", systemImage: "cart.badge.minus")
                Label("Sin internet", systemImage: "wifi.slash")
                Label("Sin recolectar datos: todo se queda en este iPad", systemImage: "lock.shield")
            }
        }
        .navigationTitle("Área de adultos")
        .toolbar {
            ToolbarItem(placement: .confirmationAction) {
                Button("Listo") { dismiss() }
                    .accessibilityIdentifier("adultos-cerrar")
            }
        }
        .confirmationDialog("¿Borrar todo el progreso?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Borrar", role: .destructive) {
                Passport.reset()
                stamps = AdultArea.readStamps()
                visited = Passport.visited
            }
            Button("Cancelar", role: .cancel) {}
        }
    }
}
