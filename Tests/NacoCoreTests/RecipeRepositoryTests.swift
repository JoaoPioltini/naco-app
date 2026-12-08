import XCTest
@testable import NacoCore

final class RecipeRepositoryTests: XCTestCase {
    func testBundledCatalogIsValid() throws {
        let root = URL(fileURLWithPath: #filePath).deletingLastPathComponent().deletingLastPathComponent().deletingLastPathComponent()
        let data = try Data(contentsOf: root.appendingPathComponent("chefe/chefe/jsonformatter.json"))
        let recipes = try JSONRecipeRepository.decode(data)
        XCTAssertEqual(recipes.count, 6)
        XCTAssertEqual(recipes.first?.name, "Sanduíche")
    }
    func testRepositoryLoadsInjectedData() async throws {
        let data = try JSONEncoder().encode([recipe()])
        let repository = JSONRecipeRepository(loadData: { data })
        let recipes = try await repository.loadRecipes()
        XCTAssertEqual(recipes.count, 1)
    }
    func testMissingFileKeepsActionableError() async {
        let repository = JSONRecipeRepository(loadData: { throw RecipeLoadingError.missingFile })
        do {
            _ = try await repository.loadRecipes()
            XCTFail("Missing file must fail")
        } catch { XCTAssertEqual(error as? RecipeLoadingError, .missingFile) }
    }
    func testMalformedJSONFails() {
        XCTAssertThrowsError(try JSONRecipeRepository.decode(Data("invalid".utf8)))
    }
    func testDuplicateIDsFail() throws {
        let data = try JSONEncoder().encode([recipe(), recipe()])
        XCTAssertThrowsError(try JSONRecipeRepository.decode(data))
    }
    func testRecipeWithoutStepsFails() throws {
        let data = try JSONEncoder().encode([recipe(steps: [])])
        XCTAssertThrowsError(try JSONRecipeRepository.decode(data))
    }
    func testOutOfOrderStepsFail() throws {
        let data = try JSONEncoder().encode([recipe(steps: [step(order: 2)])])
        XCTAssertThrowsError(try JSONRecipeRepository.decode(data))
    }
    func testEmptyCatalogIsValid() throws {
        XCTAssertTrue(try JSONRecipeRepository.decode(Data("[]".utf8)).isEmpty)
    }
    func testCancelledLoadDoesNotDeliverRecipes() async throws {
        let data = try JSONEncoder().encode([recipe()])
        let task = Task {
            withUnsafeCurrentTask { $0?.cancel() }
            return try await JSONRecipeRepository(loadData: { data }).loadRecipes()
        }
        do { _ = try await task.value; XCTFail("Cancelled load must not succeed") }
        catch { XCTAssertTrue(error is CancellationError) }
    }
    private func recipe(steps: [Steps]? = nil) -> Recipe {
        Recipe(id: 1, name: "Receita", time: "1 min", recipeImage: "", security: [], tool: [], nutrients: [], ingredients: [], steps: steps ?? [step(order: 1)])
    }
    private func step(order: Int) -> Steps {
        Steps(order: order, desc: "Misture os ingredientes", video: "", textVoice: "", voiceOver: "", speech: "")
    }
}
