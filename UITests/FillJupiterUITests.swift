import XCTest

/// "¿Cuántas Tierras caben?" completo, a ritmo humano (se graba en video).
final class FillJupiterUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-pantalla", "jupiter"]
        app.launchArguments += ["-uitest", "1"]
        app.launch()
    }

    private func element(_ id: String) -> XCUIElement {
        app.descendants(matching: .any)[id]
    }

    private func tap(_ id: String, file: StaticString = #filePath, line: UInt = #line) {
        let target = element(id)
        XCTAssertTrue(target.waitForExistence(timeout: 5), "No apareció \(id)", file: file, line: line)
        target.tap()
    }

    func test4_CuantasTierrasCaben() {
        sleep(3)
        // 10 Tierras a mano: después aparece "¡Llénalo!"
        for _ in 1...10 {
            tap("jupiter-area")
            sleep(1)
        }
        sleep(2)

        tap("jupiter-llenar")
        XCTAssertTrue(element("juego-terminado").waitForExistence(timeout: 20))
        XCTAssertTrue(element("boton-otra-vez").waitForExistence(timeout: 5))
        sleep(8)  // la voz cuenta lo de las mil trescientas Tierras y el Sol
        // el número que se queda es el real, no el de las Tierritas dibujadas
        XCTAssertTrue(element("jupiter-contador").label.hasPrefix("1,300+"), element("jupiter-contador").label)

        tap("boton-otra-vez")
        XCTAssertTrue(element("jupiter-area").waitForExistence(timeout: 5))
        XCTAssertFalse(element("jupiter-llenar").exists)
        sleep(1)
    }
}
