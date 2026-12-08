import SwiftUI

struct RecipesView: View {
    @StateObject private var vm = RecipesViewModel()
    @EnvironmentObject private var speech: SpeechRecognitionService
    @Environment(\.dynamicTypeSize) private var typeSize
    @State private var searchText = ""
    @State private var audio = false
    @State private var selectedRecipe: Recipe?

    private var results: [Recipe] {
        searchText.isEmpty ? vm.recipes : vm.recipes.filter { $0.name.localizedStandardContains(searchText) }
    }
    private var columns: [GridItem] {
        typeSize.isAccessibilitySize ? [GridItem(.flexible())] : [GridItem(.adaptive(minimum: 150), spacing: 16)]
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 16) {
                    VoiceStatus()
                    if vm.state == .loading { ProgressView("Carregando receitas…") }
                    if case .failed(let message) = vm.state {
                        ContentUnavailableView {
                            Label("Não foi possível carregar", systemImage: "exclamationmark.triangle")
                        } description: { Text(message) } actions: {
                            Button("Tentar novamente") { Task { await vm.loadRecipes(force: true) } }
                        }
                    }
                    if vm.state == .empty {
                        ContentUnavailableView("Nenhuma receita disponível", systemImage: "book.closed")
                    } else if vm.state == .loaded, results.isEmpty {
                        ContentUnavailableView.search(text: searchText)
                    }
                    LazyVGrid(columns: columns, spacing: 20) {
                        ForEach(results) { recipe in
                            Button { selectedRecipe = recipe } label: { GridComponent(recipe: recipe) }
                                .buttonStyle(.plain)
                                .accessibilityLabel(recipe.name)
                                .accessibilityHint("Abre ingredientes e modo de preparo")
                        }
                    }
                }
                .padding()
            }
            .background(Color(.systemGroupedBackground))
            .navigationTitle("Receitas")
            .searchable(text: $searchText, prompt: "Pesquisar receitas")
            .toolbar { VoiceOptions(audio: $audio) }
            .task { await vm.loadRecipes() }
            .navigationDestination(item: $selectedRecipe) { recipe in
                SpecificationView(recipe: recipe, audio: $audio)
            }
        }
        .onReceive(speech.utterances) { text in
            guard speech.isOn, selectedRecipe == nil else { return }
            if let id = VoiceCommandParser().recipeID(from: text, recipes: vm.recipes) {
                selectedRecipe = vm.recipes.first { $0.id == id }
            }
        }
    }
}

#Preview { RecipesView().environmentObject(SpeechRecognitionService()) }
