import XCTest

/// "Día y noche" completo con el botón de girar (90° por toque), entrando desde Inicio y saliendo con la casita.
final class DayNightUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    func test9_DiaYNoche() {
        app.tapID("boton-dianoche")
        sleep(3)
        XCTAssertEqual(app.byID("dianoche-ventana").label, "De día")

        // Un toque corto en la casita no saca del juego.
        app.tapID("boton-casa")
        sleep(1)
        XCTAssertTrue(app.byID("dianoche-girar").exists)

        // 4 misiones (noche, día, noche, día): 2 giros de 90° cada una.
        for _ in 0..<8 {
            app.tapID("dianoche-girar")
            sleep(2)
        }
        XCTAssertTrue(app.byID("juego-terminado").waitForExistence(timeout: 5))
        sleep(4)

        app.tapID("boton-otra-vez")
        sleep(2)
        XCTAssertFalse(app.byID("juego-terminado").exists)
        XCTAssertEqual(app.byID("dianoche-ventana").label, "De día")
        app.goHome()
    }
}
