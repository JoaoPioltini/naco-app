import SwiftUI
import Foundation
import Combine

struct MicrofoneToggle: View {
    @EnvironmentObject var speechAnalyzer: SpeechAnalyzer
    
    @State private var nextCount: Int = 1
    @State private var previousCount: Int = 1
    @State private var keepCount: Int = 1
    @Binding var stepCount: Int
    @State private var lastFinalState = false
    @Binding var recipe: Recipe
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        VStack {
            Button {
                if speechAnalyzer.isOn {
                    speechAnalyzer.stop()
                    print("microfone desligado")
                } else {
                    speechAnalyzer.start()
                    nextCount = 0
                    previousCount = 0
                    lastFinalState = false
                    speechAnalyzer.clearRecognizedText()
                }
                
            } label: {
                Image(systemName: speechAnalyzer.isOn ? "microphone.fill": "microphone.slash.fill" )
            }
        }
        .onReceive(timer) { _ in
            let currentText = speechAnalyzer.recognizedText ?? ""
            if speechAnalyzer.isOn &&
                speechAnalyzer.isProcessing &&
                currentText.isEmpty == false  {
                nextStep()
                
                speechAnalyzer.clearRecognizedText()
            }
        }
    }
    
    private func nextStep() {
        guard let rawText = speechAnalyzer.recognizedText,
              rawText.isEmpty == false else {
            print("nextStep: sem texto, saindo")
            return
        }
        
        let cleaned = rawText
            .lowercased()
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: ".", with: " ")
            .replacingOccurrences(of: "!", with: " ")
            .replacingOccurrences(of: "?", with: " ")
            .replacingOccurrences(of: "á", with: "a")
            .replacingOccurrences(of: "à", with: "a")
            .replacingOccurrences(of: "â", with: "a")
            .replacingOccurrences(of: "ã", with: "a")
            .replacingOccurrences(of: "é", with: "e")
            .replacingOccurrences(of: "ê", with: "e")
            .replacingOccurrences(of: "í", with: "i")
            .replacingOccurrences(of: "ó", with: "o")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        var tokens = cleaned
            .split(separator: " ")
            .map { String($0) }
        
        print("nextStep: tokens =", tokens)
        
        let nextKeywords = [
            "proximo", "proxima", "seguinte",
            "pula", "depois", "frente", "pronto"
        ]
        
        let prevKeywords = [
            "volta", "voltar", "anterior",
            "antes", "atras", "retorna", "retornar"
        ]
        
        let keepKeywords = [
            "repete", "mantem", "novamente",
            "refaz", "refazer", "replay"
        ]
        
        let totalNextMatches = tokens.filter { nextKeywords.contains($0) }.count
        let totalPrevMatches = tokens.filter { prevKeywords.contains($0) }.count
        let totalKeepMatches = tokens.filter { keepKeywords.contains($0) }.count
        
        
        print("next=\(totalNextMatches) prev=\(totalPrevMatches)")
        print("counters: nextCount=\(nextCount) previousCount=\(previousCount) stepCount=\(stepCount)")
        
        let next = totalNextMatches - nextCount
        let securityDificulty = recipe.security.compactMap{ $0.dificulty}
        
        if next > 0  && next < securityDificulty[0]{
            stepCount += 1
            nextCount = totalNextMatches
            print("stepCount agora é \(stepCount)")
        }
        
        let prev = totalPrevMatches - previousCount
        if prev > 0 {
            if stepCount > 0 {
                stepCount -= 1
            }
            previousCount = totalPrevMatches
            print("stepCount agora é \(stepCount)")
        }
        
        let keep = totalKeepMatches - keepCount
        if keep>0{
            playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
        }
        
        
        tokens = [""]
    }
    
}

