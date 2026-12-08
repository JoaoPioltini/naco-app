import XCTest
@testable import NacoCore

final class VoiceAndCookingTests: XCTestCase {
    private let parser = VoiceCommandParser()

    func testCommandsHandleAccentsCaseAndPunctuation() {
        XCTAssertEqual(parser.command(from: "PRÓXIMA etapa!"), .nextStep)
        XCTAssertEqual(parser.command(from: "  repetir   passo "), .repeatStep)
    }
    func testConversationDoesNotAdvanceRecipe() {
        for text in ["depois", "antes", "pronto", "não ir para próxima etapa", "próxima etapa e voltar", ""] {
            XCTAssertNil(parser.command(from: text), text)
        }
    }
    func testExplicitNavigationCommands() {
        XCTAssertEqual(parser.command(from: "etapa anterior"), .previousStep)
        XCTAssertEqual(parser.command(from: "começar a preparar"), .startCooking)
        XCTAssertEqual(parser.command(from: "sair da receita"), .exit)
    }
    func testRecipeSelectionRequiresUnambiguousFullName() {
        let recipes = [recipe(1, "Pão com Requeijão"), recipe(2, "Banana com canela")]
        XCTAssertEqual(parser.recipeID(from: "Abrir receita PÃO COM REQUEIJÃO", recipes: recipes), 1)
        XCTAssertEqual(parser.recipeID(from: "banana com canela", recipes: recipes), 2)
        XCTAssertNil(parser.recipeID(from: "com canela", recipes: recipes))
        XCTAssertNil(parser.recipeID(from: "pão", recipes: recipes))
        XCTAssertNil(parser.recipeID(from: "banana com canela", recipes: [recipe(1, "Banana com canela"), recipe(2, "Banana com canela")]))
    }
    func testEmptyRecipeCannotAdvanceOrFinish() {
        var session = CookingSession(stepTotal: 0)
        session.next()
        session.previous()
        session.finish()
        XCTAssertEqual(session.stepIndex, 0)
        XCTAssertFalse(session.isCompletionPresented)
        XCTAssertFalse(session.hasSteps)
    }
    func testNavigationNeverLeavesRecipeBounds() {
        var session = CookingSession(stepTotal: 2)
        session.previous()
        XCTAssertEqual(session.stepIndex, 0)
        session.next()
        XCTAssertEqual(session.stepIndex, 1)
        XCTAssertFalse(session.canGoForward)
        session.next()
        XCTAssertEqual(session.stepIndex, 1)
        XCTAssertTrue(session.isCompletionPresented)
        session.dismissCompletion()
        session.previous()
        XCTAssertEqual(session.stepIndex, 0)
        XCTAssertFalse(session.isCompletionPresented)
    }
    func testSingleStepRecipeFinishesWithoutInvalidIndex() {
        var session = CookingSession(stepTotal: 1)
        session.next()
        XCTAssertEqual(session.stepIndex, 0)
        XCTAssertTrue(session.isCompletionPresented)
    }
    private func recipe(_ id: Int, _ name: String) -> Recipe {
        Recipe(id: id, name: name, time: "", recipeImage: "", security: [], tool: [], nutrients: [], ingredients: [], steps: [])
    }
}
