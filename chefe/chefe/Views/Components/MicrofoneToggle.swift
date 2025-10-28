import SwiftUI
import Combine

struct MicrofoneToggle: View {
    @StateObject private var speechAnalyzer = SpeechAnalyzer()
    @State private var microphone: Bool = false
    @State private var processedNextCount: Int = 0
    @Binding var stepCount: Int
    
    let timer = Timer.publish(every: 2, on: .main, in: .common).autoconnect()

    var body: some View {
        VStack {
            Button {
                microphone.toggle()
                if microphone == true {
                    speechAnalyzer.start()
                    print("microfone ligado")
                } else {
                    speechAnalyzer.stop()
                    print("microfone desligado")
                }
            } label: {
                if microphone {
                    ZStack {
                        Circle()
                            .foregroundStyle(.green)
                            .frame(width: 35, height: 35)

                        Image(systemName: "microphone.fill")
                            .foregroundStyle(.white)
                    }
                } else {
                    ZStack {
                        Circle()
                            .stroke(Color(.green), lineWidth: 1)
                            .frame(width: 35, height: 35)

                        Image(systemName: "microphone.slash")
                            .foregroundStyle(.green)
                    }
                }
            }
        }
        .onReceive(timer) { _ in
            print(
                "mic:", microphone,
                "processing:", speechAnalyzer.isProcessing,
                "recognizedText:", speechAnalyzer.recognizedText ?? "nil"
            )

            if microphone && speechAnalyzer.isProcessing {
                NextStep()
            }
        }
    }

    private func NextStep() {
        guard let speechNormal = speechAnalyzer.recognizedText,
              speechNormal.isEmpty == false else {
            return
        }

        let speech = speechNormal
            .lowercased()
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: ".", with: " ")
            .replacingOccurrences(of: "?", with: " ")
            .replacingOccurrences(of: "!", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        let tokens = speech
            .split(separator: " ")
            .map { String($0) }

        let keys = ["proximo", "próximo", "proxima", "próxima"]

        let totalKeys =
        tokens.filter { token in
            keys.contains(token)
        }.count

        let new = totalKeys - processedNextCount

        if new > 0 {
            stepCount += 1
            processedNextCount = totalKeys

            print("stepCount agora é \(stepCount)")
        }
    }
}

// Preview
#Preview {
    MicrofoneToggle(stepCount: .constant(1))
}
