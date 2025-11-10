//
//  SpeechViewModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 03/11/25.
//
import Combine
import SwiftUI

class SpeechViewModel: ObservableObject{
    @StateObject var speechAnalyzer = SpeechAnalyzer.shared
    @Published var recognizedText: String?
    @Published var isProcessing: Bool = false
    
    func start(){
        speechAnalyzer.start()
    }
    
    func stop(){
        speechAnalyzer.stop()
    }
    
    func clearRecognizedText(){
        speechAnalyzer.clearRecognizedText()
    }
    
     func nextStep(stepCount: inout Int, nextCount: inout Int, previousCount: inout Int, keepCount: inout Int, recipe: Recipe) {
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


