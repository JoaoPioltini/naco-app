//
//  SpeechViewModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 03/11/25.
//

import Combine
import Foundation

///enum with all the actions that the app can do with the user's speech
enum SpeechCommand {
    case openRecipe(Recipe)
    case startCooking
    case nextStep
    case previousStep
    case repeatStep
    case exit
    case none
}

/// Interprets recognized speech and converts it into app commands.
final class SpeechViewModel: ObservableObject {
    /// Shared speech recognition service used to start, stop and clear recognition.
    private let speechAnalyzer = SpeechAnalyzer.shared
    private var speechBuffer = ""

    private let nextKeywords = [
        "proximo", "proxima", "seguinte",
        "pula", "depois", "frente", "pronto"
    ]

    private let previousKeywords = [
        "volta", "voltar", "anterior",
        "antes", "atras", "retorna", "retornar"
    ]

    private let repeatKeywords = [
        "repete", "mantem", "novamente",
        "refaz", "refazer", "replay"
    ]

    private let startKeywords = [
        "comecar", "comeca", "iniciar",
        "inicia", "preparar", "cozinhar"
    ]

    private let exitKeywords = [
        "sair", "fechar"
    ]

    func start() {
        speechAnalyzer.start()
    }

    func stop() {
        speechAnalyzer.stop()
    }

    func clearRecognizedText() {
        speechAnalyzer.clearRecognizedText()
    }

    func command(from delta: String) -> SpeechCommand {
        ///splits text into tokens
        let tokens = tokenize(delta)

        if containsAny(tokens, in: exitKeywords) {
            return .exit
        }

        if containsAny(tokens, in: startKeywords) {
            return .startCooking
        }

        if containsAny(tokens, in: nextKeywords) {
            return .nextStep
        }

        if containsAny(tokens, in: previousKeywords) {
            return .previousStep
        }

        if containsAny(tokens, in: repeatKeywords) {
            return .repeatStep
        }

        return .none
    }

    /// The method normalizes the recognized text, appends it to an internal

     /// buffer and compares the result with the available recipe names.
    func recipeCommand(from delta: String, recipes: [Recipe]) -> SpeechCommand {
        let normalizedDelta = normalize(delta)

        guard normalizedDelta.isEmpty == false else {
            return .none
        }
        guard speechAnalyzer.isOn, speechAnalyzer.isProcessing else {
               return .none
           }
        //accumulates in the buffer
        speechBuffer += " " + normalizedDelta
        trimBuffer()

        let candidates = recipes.map { recipe in
            let normalizedName = normalize(recipe.name)
            let tokens = normalizedName.split(separator: " ").map(String.init)

            return (recipe: recipe, name: normalizedName, tokens: tokens)
        }
        .sorted { $0.name.count > $1.name.count }

        for candidate in candidates {
            if speechBuffer.contains(candidate.name) {
                speechBuffer = ""
                return .openRecipe(candidate.recipe)
            }

            let requiredMatches = candidate.tokens.count == 1 ? 1 : 2

            let matches = candidate.tokens.filter {
                speechBuffer.contains($0)
            }.count

            if matches >= requiredMatches {
                speechBuffer = ""
                return .openRecipe(candidate.recipe)
            }
        }

        return .none
    }

    /// Normalizes text to improve speech command matching.
    func normalize(_ text: String) -> String {
        text
            .lowercased()
            .folding(options: .diacriticInsensitive, locale: .current)
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: ".", with: " ")
            .replacingOccurrences(of: "!", with: " ")
            .replacingOccurrences(of: "?", with: " ")
            .trimmingCharacters(in: .whitespacesAndNewlines)
    }

    /// Splits a normalized text into individual word tokens.
    private func tokenize(_ text: String) -> [String] {
        normalize(text)
            .split(separator: " ")
            .map(String.init)
    }

    ///checks if there is any word present in the keywords
    private func containsAny(_ tokens: [String], in keywords: [String]) -> Bool {
        tokens.contains { keywords.contains($0) }
    }

    /// Keeps the speech buffer within a safe size limit.
    private func trimBuffer() {
        if speechBuffer.count > 300 {
            speechBuffer.removeFirst(speechBuffer.count - 300)
        }
    }
}
