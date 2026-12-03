import XCTest

/// Perfil del niño (traje) y área de adultos detrás de la suma.
final class AdultUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    func test8_TrajeYAdultos() {
        XCTAssertTrue(app.byID("boton-explorar").waitForExistence(timeout: 5))
        app.tapID("astronauta")
        sleep(1)
        app.tapID("astronauta")
        sleep(1)

        // Un toque corto no abre nada: hay que mantener 2 s.
        app.tapID("boton-adultos")
        sleep(1)
        XCTAssertFalse(app.byID("puerta-pregunta").exists)

        app.byID("boton-adultos").press(forDuration: 2.5)
        let question = app.byID("puerta-pregunta")
        XCTAssertTrue(question.waitForExistence(timeout: 5))

        // Primero una respuesta mala: la puerta sigue cerrada.
        let field = app.byID("puerta-respuesta")
        field.tap()
        field.typeText("1")
        app.tapID("puerta-entrar")
        XCTAssertFalse(app.byID("adultos-edad").waitForExistence(timeout: 1))

        let numbers = question.label.components(separatedBy: " ").compactMap { Int($0) }
        XCTAssertEqual(numbers.count, 2, "Pregunta inesperada: \(question.label)")
        field.tap()
        field.typeText("\(numbers.reduce(0, +))")
        app.tapID("puerta-entrar")

        XCTAssertTrue(app.byID("adultos-edad").waitForExistence(timeout: 5))
        sleep(3)
        app.buttons["adultos-cerrar"].firstMatch.tap()
        XCTAssertTrue(app.byID("boton-explorar").waitForExistence(timeout: 5))
    }
}
