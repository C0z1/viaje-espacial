import XCTest

/// Un memorama completo (con un intento fallido), a ritmo humano para el video.
final class MemoryUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    /// Cada carta expone en accessibilityValue el id de su planeta: índice de carta -> planeta.
    private func cardValues() -> [Int: String] {
        XCTAssertTrue(app.byID("memo-carta-0").waitForExistence(timeout: 5))
        var values: [Int: String] = [:]
        for index in 0..<16 {
            let card = app.byID("memo-carta-\(index)")
            guard card.exists else { break }
            values[index] = card.value as? String ?? ""
        }
        return values
    }

    func test4_Memorama() {
        app.tapID("boton-memorama")
        sleep(3)

        let values = cardValues()
        XCTAssertEqual(values.count, 6, "La primera ronda es fácil: 3 parejas")

        // Intento fallido a propósito: dos cartas de planetas distintos; se voltean solas tras 1 s.
        let first = 0
        let different = values.keys.sorted().first { values[$0] != values[first] }
        XCTAssertNotNil(different)
        app.tapID("memo-carta-\(first)")
        sleep(1)
        app.tapID("memo-carta-\(different ?? 1)")
        sleep(2)

        // Ahora todas las parejas.
        let groups = Dictionary(grouping: values.keys.sorted()) { values[$0] ?? "" }
        for planet in groups.keys.sorted() {
            let pair = groups[planet] ?? []
            XCTAssertEqual(pair.count, 2)
            for index in pair {
                app.tapID("memo-carta-\(index)")
                sleep(1)
            }
        }

        XCTAssertTrue(app.byID("juego-terminado").waitForExistence(timeout: 5))
        XCTAssertTrue(app.byID("boton-otra-vez").waitForExistence(timeout: 5))
        sleep(4)

        app.tapID("boton-otra-vez")
        XCTAssertTrue(app.byID("memo-carta-7").waitForExistence(timeout: 5), "La segunda ronda trae 4 parejas")
        sleep(1)

        app.goHome()
    }
}
