import XCTest

/// Una ronda completa de "¿Quién es más grande?" (con un error a propósito), a ritmo humano para el video.
final class BiggerUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    /// La vista expone el id del planeta más grande en el accessibilityValue de "grande-respuesta".
    private func currentAnswer() -> String {
        let probe = app.byID("grande-respuesta")
        XCTAssertTrue(probe.waitForExistence(timeout: 5))
        let value = probe.value as? String ?? ""
        XCTAssertFalse(value.isEmpty, "grande-respuesta sin valor")
        return value
    }

    func test7_QuienEsMasGrande() {
        app.tapID("boton-grande")
        sleep(3)

        // Error a propósito: el chico. Se revela el tamaño real y la ronda sigue sin castigo.
        let answer = currentAnswer()
        let wrong = (1...8).map(String.init).first { id in
            id != answer && app.byID("grande-opcion-\(id)").exists
        }
        XCTAssertNotNil(wrong)
        app.tapID("grande-opcion-\(wrong ?? "")")
        sleep(3)
        XCTAssertFalse(app.byID("juego-terminado").exists)

        for _ in 0..<5 {
            app.tapID("grande-opcion-\(currentAnswer())")
            sleep(5)  // la vista espera 4 s antes de la siguiente pareja
        }

        XCTAssertTrue(app.byID("juego-terminado").waitForExistence(timeout: 5))
        XCTAssertTrue(app.byID("boton-otra-vez").waitForExistence(timeout: 5))
        sleep(4)

        app.tapID("boton-otra-vez")
        XCTAssertTrue(app.byID("grande-repetir").waitForExistence(timeout: 5))
        XCTAssertFalse(app.byID("juego-terminado").exists)
        sleep(1)

        app.goHome()
        // la estampa ganada se ve en Inicio y la tocamos en el área de adultos
    }
}
