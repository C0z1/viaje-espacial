import XCTest

/// Recorridos a ritmo humano (con pausas) porque se graban en video para el README.
final class ViajeEspacialUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    /// Busca por identificador sin importar el tipo (botón, otro, imagen...).
    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any)[id]
    }

    private func tap(_ id: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(id)
        XCTAssertTrue(target.waitForExistence(timeout: 5), "No apareció \(id)", file: file, line: line)
        target.tap()
    }

    /// El botón de casa se activa manteniendo presionado (0.6 s) para evitar salidas por accidente.
    private func goHome(file: StaticString = #filePath, line: UInt = #line) {
        let casa = element("boton-casa")
        XCTAssertTrue(casa.waitForExistence(timeout: 5), "No apareció boton-casa", file: file, line: line)
        casa.press(forDuration: 0.8)
        XCTAssertTrue(element("boton-explorar").waitForExistence(timeout: 5), file: file, line: line)
        sleep(1)
    }

    func test1_Explorar() {
        tap("boton-explorar")
        sleep(2)

        tap("sol")
        sleep(1)

        // El planeta se mueve: tocamos el centro de su posición actual sin exigir "hittable".
        let tierra = element("planeta-8")
        XCTAssertTrue(tierra.waitForExistence(timeout: 5))
        tierra.coordinate(withNormalizedOffset: CGVector(dx: 0.5, dy: 0.5)).tap()

        let tarjeta = element("tarjeta-planeta")
        XCTAssertTrue(tarjeta.waitForExistence(timeout: 5))
        sleep(3)

        tap("cerrar-tarjeta")
        let cerrada = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: tarjeta)
        wait(for: [cerrada], timeout: 5)
        sleep(1)

        goHome()
    }

    func test2_OrdenaLosPlanetas() {
        tap("boton-ordenar")
        sleep(2)
        tap("nivel-2")  // normal: los 8 planetas con números
        sleep(2)

        // Un error a propósito: Mercurio en el hueco 2. No hay castigo, sigue en la bandeja.
        tap("bandeja-1")
        sleep(1)
        tap("hueco-2")
        sleep(1)
        XCTAssertTrue(element("bandeja-1").exists)

        for id in 1...8 {
            tap("bandeja-\(id)")
            sleep(1)
            tap("hueco-\(id)")
            sleep(1)
        }

        XCTAssertTrue(element("juego-terminado").waitForExistence(timeout: 5))
        XCTAssertTrue(element("boton-otra-vez").waitForExistence(timeout: 5))
        sleep(4)

        tap("boton-otra-vez")
        XCTAssertTrue(element("bandeja-1").waitForExistence(timeout: 5))
        sleep(1)

        goHome()
    }
}

/// Ayudas compartidas por todas las pruebas de UI.
extension XCUIApplication {
    /// Busca por identificador sin importar el tipo (botón, otro, imagen...).
    func byID(_ id: String) -> XCUIElement {
        descendants(matching: .any)[id]
    }

    func tapID(_ id: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = byID(id)
        XCTAssertTrue(target.waitForExistence(timeout: 5), "No apareció \(id)", file: file, line: line)
        target.tap()
    }

    /// Mantener presionada la casita (0.6 s) y comprobar que volvimos a Inicio.
    func goHome(file: StaticString = #filePath, line: UInt = #line) {
        let casa = byID("boton-casa")
        XCTAssertTrue(casa.waitForExistence(timeout: 5), "No apareció boton-casa", file: file, line: line)
        casa.press(forDuration: 0.8)
        XCTAssertTrue(byID("boton-explorar").waitForExistence(timeout: 5), file: file, line: line)
        sleep(1)
    }
}
