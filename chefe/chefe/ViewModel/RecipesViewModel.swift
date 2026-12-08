import Foundation
import Combine

@MainActor
final class RecipesViewModel: ObservableObject {
    enum State: Equatable { case idle, loading, loaded, empty, failed(String) }
    @Published private(set) var recipes: [Recipe] = []
    @Published private(set) var state: State = .idle
    private let repository: any RecipeRepository

    init(repository: any RecipeRepository = JSONRecipeRepository()) { self.repository = repository }

    func loadRecipes(force: Bool = false) async {
        guard state != .loading else { return }
        if !force, state == .loaded || state == .empty { return }
        state = .loading
        do {
            recipes = try await repository.loadRecipes()
            state = recipes.isEmpty ? .empty : .loaded
        } catch is CancellationError {
            state = .idle
        } catch {
            state = .failed(error.localizedDescription)
        }
    }
}
