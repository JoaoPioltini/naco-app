import SwiftUI

struct StepView: View {
    @EnvironmentObject private var speech: SpeechRecognitionService
    @EnvironmentObject private var narration: NarrationService
    @Environment(\.dismiss) private var dismiss
    @Binding var recipe: Recipe
    @Binding var audio: Bool
    @StateObject private var sessionVM: CookingSessionViewModel
    @State private var confirmsExit = false
    @State private var isLoading = true
    private var index: Int { sessionVM.session.stepIndex }

    init(recipe: Binding<Recipe>, audio: Binding<Bool>) {
        _recipe = recipe
        _audio = audio
        _sessionVM = StateObject(wrappedValue: CookingSessionViewModel(stepTotal: recipe.wrappedValue.steps.count))
    }

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(spacing: 20) {
                    VoiceStatus()
                    if recipe.steps.indices.contains(index) {
                        Text("Etapa \(index + 1) de \(recipe.steps.count)")
                            .font(.headline)
                            .accessibilityAddTraits(.isHeader)
                        GifView(source: recipe.steps[index].video, isLoading: $isLoading)
                            .frame(height: 240)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            .overlay { if isLoading { ProgressView().controlSize(.regular) } }
                            .accessibilityHidden(true)
                        Text(recipe.steps[index].desc)
                            .font(.title3)
                            .multilineTextAlignment(.leading)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .textSelection(.enabled)
                    } else {
                        ContentUnavailableView("Esta receita não tem etapas", systemImage: "book.closed")
                    }
                    ProgressView(value: Double(min(index + 1, recipe.steps.count)), total: Double(max(1, recipe.steps.count)))
                        .tint(.mainGreen)
                        .accessibilityLabel("Progresso da receita")
                        .accessibilityValue("Etapa \(recipe.steps.isEmpty ? 0 : index + 1) de \(recipe.steps.count)")
                    if narration.isPlaying {
                        Button("Parar leitura", systemImage: "stop.circle") { narration.stop() }
                            .frame(minHeight: 44)
                    }
                }
                .padding()
                .frame(maxWidth: 800)
                .frame(maxWidth: .infinity)
            }
            .navigationTitle(recipe.name)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    Button("Sair da receita", systemImage: "xmark.circle") { confirmsExit = true }
                        .labelStyle(.iconOnly)
                        .frame(minWidth: 44, minHeight: 44)
                }
                ToolbarItem(placement: .topBarTrailing) { VoiceOptions(audio: $audio) }
            }
            .safeAreaInset(edge: .bottom) {
                HStack(spacing: 24) {
                    Button("Etapa anterior", systemImage: "arrow.left") { sessionVM.previous() }
                        .disabled(!sessionVM.session.canGoBack)
                    Button(index == recipe.steps.count - 1 ? "Concluir receita" : "Repetir etapa",
                           systemImage: index == recipe.steps.count - 1 ? "checkmark" : "arrow.clockwise") {
                        if index == recipe.steps.count - 1 { sessionVM.finish() }
                        else { playCurrentStep() }
                    }
                    .disabled(!sessionVM.session.hasSteps)
                    Button("Próxima etapa", systemImage: "arrow.right") { sessionVM.next() }
                        .disabled(!sessionVM.session.canGoForward)
                }
                .labelStyle(.iconOnly)
                .buttonStyle(.bordered)
                .controlSize(.large)
                .tint(.mainGreen)
                .padding()
                .frame(maxWidth: .infinity)
                .background(.regularMaterial)
            }
        }
        .speechFeedback()
        .onAppear { playCurrentStep() }
        .onChange(of: index) { _, _ in playCurrentStep() }
        .onChange(of: audio) { _, enabled in
            if enabled { playCurrentStep() } else { narration.stop() }
        }
        .onDisappear { narration.stop() }
        .alert("Sair da receita?", isPresented: $confirmsExit) {
            Button("Sair", role: .destructive) { dismiss() }
            Button("Continuar", role: .cancel) { }
        }
        .alert("Receita concluída", isPresented: Binding(
            get: { sessionVM.session.isCompletionPresented },
            set: { if !$0 { sessionVM.dismissCompletion() } }
        )) {
            Button("Continuar na receita", role: .cancel) { }
            Button("Voltar às receitas") { dismiss() }
        }
        .alert("Leitura assistida", isPresented: Binding(
            get: { narration.errorMessage != nil },
            set: { if !$0 { narration.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { narration.errorMessage = nil }
        } message: { Text(narration.errorMessage ?? "") }
        .onReceive(speech.utterances) { text in
            guard speech.isOn, !narration.isPlaying, !confirmsExit, !sessionVM.session.isCompletionPresented else { return }
            switch sessionVM.command(from: text) {
            case .nextStep: sessionVM.next()
            case .previousStep: sessionVM.previous()
            case .repeatStep: playCurrentStep()
            case .exit: confirmsExit = true
            default: break
            }
        }
    }

    private func playCurrentStep() {
        guard audio, recipe.steps.indices.contains(index) else { return }
        narration.play(resource: "\(recipe.id)_\(recipe.steps[index].order)", fallbackText: recipe.steps[index].desc)
    }
}
