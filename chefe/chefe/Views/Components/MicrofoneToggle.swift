import SwiftUI

struct MicrofoneToggle: View {
    @EnvironmentObject private var speech: SpeechRecognitionService

    var body: some View {
        Button {
            if speech.isOn { speech.stop() } else { speech.start() }
        } label: {
            Label(speech.isOn ? "Desligar microfone" : "Ligar microfone",
                  systemImage: speech.isOn ? "microphone.fill" : "microphone.slash.fill")
        }
    }
}

struct VoiceOptions: View {
    @Binding var audio: Bool
    var body: some View {
        Menu {
            MicrofoneToggle()
            Toggle("Leitura assistida", isOn: $audio)
                .accessibilityIdentifier("narrationToggle")
            Text("Comandos: próxima etapa, etapa anterior, repetir etapa e sair.")
        } label: {
            Label("Opções de voz e leitura", systemImage: "ellipsis.circle")
                .labelStyle(.iconOnly)
                .frame(minWidth: 44, minHeight: 44)
        }
        .tint(.mainGreen)
    }
}

struct VoiceStatus: View {
    @EnvironmentObject private var speech: SpeechRecognitionService
    private var status: String {
        switch speech.state {
        case .idle: return "Microfone desligado"
        case .requestingPermission: return "Aguardando permissão para o microfone"
        case .listening: return "Escuta ativa"
        case .pausedForNarration: return "Escuta pausada durante a leitura"
        case .interrupted: return "Escuta interrompida"
        case .failed: return "Comandos de voz indisponíveis"
        }
    }
    var body: some View {
        Label(status, systemImage: speech.isProcessing ? "microphone.fill" : "microphone.slash.fill")
            .font(.footnote)
            .foregroundStyle(.secondary)
            .accessibilityLabel("Comandos de voz: \(status)")
    }
}

private struct SpeechFeedback: ViewModifier {
    @EnvironmentObject private var speech: SpeechRecognitionService
    func body(content: Content) -> some View {
        content.alert("Comandos de voz", isPresented: Binding(
            get: { speech.errorMessage != nil },
            set: { if !$0 { speech.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { speech.errorMessage = nil }
            if let url = URL(string: UIApplication.openSettingsURLString) {
                Link("Abrir Ajustes", destination: url)
            }
        } message: { Text(speech.errorMessage ?? "") }
    }
}

extension View {
    func speechFeedback() -> some View { modifier(SpeechFeedback()) }
}
