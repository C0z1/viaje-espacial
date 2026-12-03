import XCTest

/// "¡Salta en otros mundos!" completo, a ritmo humano (se graba en video).
final class JumpUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        app.launchArguments = ["-pantalla", "saltar"]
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

    func test3_SaltaEnOtrosMundos() {
        sleep(2)
        // segundos de espera tras cada salto: en la Luna está ~5 s en el aire
        let worlds: [(id: String, wait: UInt32)] = [("tierra", 4), ("luna", 9), ("marte", 6), ("jupiter", 3)]
        for (index, world) in worlds.enumerated() {
            tap("saltar-mundo-\(world.id)")
            sleep(3)
            tap("saltar-escena")
            sleep(world.wait)
            if index < worlds.count - 1 {
                tap("saltar-cambiar-mundo")
                sleep(2)
            }
        }

        XCTAssertTrue(element("juego-terminado").waitForExistence(timeout: 5))
        XCTAssertTrue(element("boton-otra-vez").waitForExistence(timeout: 5))
        sleep(4)

        tap("boton-otra-vez")
        XCTAssertTrue(element("saltar-mundo-tierra").waitForExistence(timeout: 5))
        sleep(1)
    }
}
