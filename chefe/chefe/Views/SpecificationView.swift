import SwiftUI

struct SpecificationView: View {
    @State var recipe: Recipe
    @Binding var audio: Bool
    @State private var isCooking = false
    @State private var confirmsExit = false
    @EnvironmentObject private var speech: SpeechRecognitionService
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        ScrollView {
            VStack(spacing: 20) {
                if let image = UIImage(named: recipe.recipeImage) {
                    Image(uiImage: image).resizable().scaledToFit()
                        .frame(maxHeight: 260)
                        .clipShape(RoundedRectangle(cornerRadius: 16))
                        .accessibilityHidden(true)
                }
                VoiceStatus()
                StatsComponent(recipe: $recipe)
                IngredientsComponents(recipe: $recipe)
                ToolComponents(recipe: $recipe)
            }
            .padding()
            .frame(maxWidth: 800)
            .frame(maxWidth: .infinity)
        }
        .navigationTitle(recipe.name)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar { VoiceOptions(audio: $audio) }
        .safeAreaInset(edge: .bottom) {
            Button("Começar a preparar") { isCooking = true }
                .font(.headline)
                .frame(maxWidth: .infinity, minHeight: 44)
                .buttonStyle(.borderedProminent)
                .tint(.mainGreen)
                .disabled(recipe.steps.isEmpty)
                .padding()
                .background(.regularMaterial)
        }
        .fullScreenCover(isPresented: $isCooking) { StepView(recipe: $recipe, audio: $audio) }
        .onReceive(speech.utterances) { text in
            guard speech.isOn, !isCooking, !confirmsExit else { return }
            switch VoiceCommandParser().command(from: text) {
            case .exit: confirmsExit = true
            case .startCooking: if !recipe.steps.isEmpty { isCooking = true }
            default: break
            }
        }
        .alert("Sair da receita?", isPresented: $confirmsExit) {
            Button("Sair", role: .destructive) { dismiss() }
            Button("Continuar", role: .cancel) { }
        }
    }
}
