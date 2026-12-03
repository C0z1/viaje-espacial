import XCTest

/// Una ronda completa de "¿Quién soy?" (con un error a propósito), a ritmo humano para el video.
final class QuizUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    /// La vista expone la respuesta correcta en el accessibilityValue de "quiz-respuesta".
    private func currentAnswer() -> String {
        let probe = app.byID("quiz-respuesta")
        XCTAssertTrue(probe.waitForExistence(timeout: 5))
        let value = probe.value as? String ?? ""
        XCTAssertFalse(value.isEmpty, "quiz-respuesta sin valor")
        return value
    }

    func test3_QuienSoy() {
        app.tapID("boton-quiz")
        sleep(3)

        app.tapID("quiz-repetir")
        sleep(3)

        // Error a propósito: cualquier opción visible que no sea la respuesta.
        let answer = currentAnswer()
        let wrong = (1...8).map(String.init).first { id in
            id != answer && app.byID("quiz-opcion-\(id)").exists
        }
        XCTAssertNotNil(wrong)
        app.tapID("quiz-opcion-\(wrong ?? "")")
        sleep(3)
        XCTAssertFalse(app.byID("juego-terminado").exists)

        for _ in 0..<5 {
            app.tapID("quiz-opcion-\(currentAnswer())")
            sleep(6)  // la vista espera 5 s (dato del planeta) antes de la siguiente pregunta
        }

        XCTAssertTrue(app.byID("juego-terminado").waitForExistence(timeout: 5))
        XCTAssertTrue(app.byID("boton-otra-vez").waitForExistence(timeout: 5))
        sleep(4)

        app.tapID("boton-otra-vez")
        XCTAssertTrue(app.byID("quiz-repetir").waitForExistence(timeout: 5))
        XCTAssertFalse(app.byID("juego-terminado").exists)
        sleep(1)

        app.goHome()
    }
}
