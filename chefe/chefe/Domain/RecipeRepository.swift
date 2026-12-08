import Foundation

protocol RecipeRepository: Sendable {
    func loadRecipes() async throws -> [Recipe]
}

enum RecipeLoadingError: LocalizedError, Equatable {
    case missingFile, invalidData
    var errorDescription: String? {
        switch self {
        case .missingFile: return "O catálogo de receitas não foi encontrado."
        case .invalidData: return "Não foi possível ler o catálogo de receitas."
        }
    }
}

struct JSONRecipeRepository: RecipeRepository {
    private let loadData: @Sendable () throws -> Data

    init(bundle: Bundle = .main) {
        let url = bundle.url(forResource: "jsonformatter", withExtension: "json")
        loadData = {
            guard let url else { throw RecipeLoadingError.missingFile }
            return try Data(contentsOf: url)
        }
    }

    init(loadData: @escaping @Sendable () throws -> Data) { self.loadData = loadData }

    func loadRecipes() async throws -> [Recipe] {
        let loadData = self.loadData
        let recipes = try await Task.detached(priority: .userInitiated) {
            do { return try Self.decode(loadData()) }
            catch let error as RecipeLoadingError { throw error }
            catch { throw RecipeLoadingError.invalidData }
        }.value
        try Task.checkCancellation()
        return recipes
    }

    static func decode(_ data: Data) throws -> [Recipe] {
        let recipes: [Recipe]
        do { recipes = try JSONDecoder().decode([Recipe].self, from: data) }
        catch { throw RecipeLoadingError.invalidData }
        guard Set(recipes.map(\.id)).count == recipes.count,
              recipes.allSatisfy({ recipe in
                  !recipe.name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty &&
                  !recipe.steps.isEmpty &&
                  recipe.steps.map(\.order) == Array(1...recipe.steps.count) &&
                  recipe.steps.allSatisfy { !$0.desc.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty }
              }) else { throw RecipeLoadingError.invalidData }
        return recipes
    }
}
