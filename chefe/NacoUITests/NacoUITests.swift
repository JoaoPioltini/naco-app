import XCTest

final class NacoUITests: XCTestCase {
    private var app: XCUIApplication!

    override func setUpWithError() throws {
        continueAfterFailure = false
        app = XCUIApplication()
        // Navigation tests exercise the existing unavailable-media fallback, without external downloads.
        app.launchEnvironment["NACO_UI_TEST_OFFLINE_MEDIA"] = "1"
        app.launchArguments = ["-AppleLanguages", "(pt-BR)", "-AppleLocale", "pt_BR"]
        app.launch()
    }

    func testCatalogOpensRecipeWithIngredients() {
        XCTAssertTrue(app.buttons["Sanduíche"].waitForExistence(timeout: 10))
        attachScreenshot("catalog")
        openSandwich()
        XCTAssertTrue(app.staticTexts["Ingredientes"].waitForExistence(timeout: 5))
        XCTAssertTrue(app.buttons["Começar a preparar"].exists)
        attachScreenshot("recipe")
    }

    func testCookingButtonsAndExitConfirmation() {
        openSandwich()
        app.buttons["Começar a preparar"].tap()
        XCTAssertTrue(app.staticTexts["Etapa 1 de 9"].waitForExistence(timeout: 5))
        attachScreenshot("cooking")
        XCTAssertFalse(app.buttons["Etapa anterior"].isEnabled)
        app.buttons["Próxima etapa"].tap()
        XCTAssertTrue(app.staticTexts["Etapa 2 de 9"].exists)
        app.buttons["Etapa anterior"].tap()
        XCTAssertTrue(app.staticTexts["Etapa 1 de 9"].exists)
        app.buttons["Sair da receita"].tap()
        XCTAssertTrue(app.alerts["Sair da receita?"].waitForExistence(timeout: 5))
        app.alerts.buttons["Continuar"].tap()
        XCTAssertTrue(app.staticTexts["Etapa 1 de 9"].exists)
        app.buttons["Sair da receita"].tap()
        app.alerts.buttons["Sair"].tap()
        XCTAssertTrue(app.buttons["Começar a preparar"].waitForExistence(timeout: 5))
    }

    func testLastStepCompletesWithoutAdvancingOutOfBounds() {
        openSandwich()
        app.buttons["Começar a preparar"].tap()
        XCTAssertTrue(app.staticTexts["Etapa 1 de 9"].waitForExistence(timeout: 5))
        for _ in 0..<8 { app.buttons["Próxima etapa"].tap() }
        XCTAssertTrue(app.staticTexts["Etapa 9 de 9"].exists)
        XCTAssertFalse(app.buttons["Próxima etapa"].isEnabled)
        app.buttons["Concluir receita"].tap()
        XCTAssertTrue(app.alerts["Receita concluída"].waitForExistence(timeout: 5))
    }

    func testLargeTextKeepsCookingControlsVisible() {
        app.terminate()
        app.launchArguments += ["-UIPreferredContentSizeCategoryName", "UICTContentSizeCategoryAccessibilityXXXL"]
        app.launch()
        openSandwich()
        app.buttons["Começar a preparar"].tap()
        let next = app.buttons["Próxima etapa"]
        XCTAssertTrue(next.waitForExistence(timeout: 5))
        XCTAssertTrue(next.isHittable)
        XCTAssertTrue(app.buttons["Sair da receita"].isHittable)
        let screenshot = XCTAttachment(screenshot: app.screenshot())
        screenshot.name = "Cooking with accessibility text size"
        screenshot.lifetime = .keepAlways
        add(screenshot)
    }

    func testNarrationCanBeStopped() {
        openSandwich()
        app.buttons["Opções de voz e leitura"].tap()
        app.descendants(matching: .any).matching(identifier: "narrationToggle").firstMatch.tap()
        app.buttons["Começar a preparar"].tap()
        XCTAssertTrue(app.buttons["Repetir etapa"].waitForExistence(timeout: 5))
        app.buttons["Repetir etapa"].tap()
        let stop = app.buttons["Parar leitura"]
        XCTAssertTrue(stop.waitForExistence(timeout: 2))
        stop.tap()
        XCTAssertFalse(stop.exists)
    }

    func testMissingRecordingFallsBackToStepText() {
        openSandwich()
        app.buttons["Opções de voz e leitura"].tap()
        app.descendants(matching: .any).matching(identifier: "narrationToggle").firstMatch.tap()
        app.buttons["Começar a preparar"].tap()
        XCTAssertTrue(app.buttons["Próxima etapa"].waitForExistence(timeout: 5))
        for _ in 0..<8 { app.buttons["Próxima etapa"].tap() }
        XCTAssertTrue(app.staticTexts["Etapa 9 de 9"].exists)
        XCTAssertTrue(app.buttons["Parar leitura"].waitForExistence(timeout: 2))
        XCTAssertFalse(app.alerts["Leitura assistida"].exists)
        app.buttons["Parar leitura"].tap()
    }

    private func attachScreenshot(_ name: String) {
        let attachment = XCTAttachment(screenshot: app.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }

    private func openSandwich() {
        let sandwich = app.buttons["Sanduíche"]
        XCTAssertTrue(sandwich.waitForExistence(timeout: 10))
        sandwich.tap()
    }
}
