import SwiftUI
import Foundation
import Combine

struct MicrofoneToggle: View {
    @EnvironmentObject var speechAnalyzer: SpeechRecognitionService
    @Binding var microphone: Bool
 
    var body: some View {
        VStack {
            Button {
                if speechAnalyzer.isOn {
                    speechAnalyzer.stop()
                } else {
                    speechAnalyzer.start()
                }
                
            } label: {
                HStack{
                    Image(systemName: speechAnalyzer.isOn ? "microphone.fill": "microphone.slash.fill" )
                    Text(speechAnalyzer.state == .pausedForNarration
                         ? "Escuta pausada durante a leitura"
                         : (speechAnalyzer.isOn ? "Microfone ligado" : "Microfone desligado"))
                }
            }
        }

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
            Link("Abrir Ajustes", destination: URL(string: UIApplication.openSettingsURLString)!)
        } message: {
            Text(speech.errorMessage ?? "")
        }
    }
}

extension View {
    func speechFeedback() -> some View { modifier(SpeechFeedback()) }
}
