import Foundation

enum VoiceCommand: Equatable {
    case nextStep, previousStep, repeatStep, startCooking, exit
}

/// A deliberately small grammar avoids treating narration or conversation as navigation.
struct VoiceCommandParser {
    static func normalize(_ text: String) -> String {
        text.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: Locale(identifier: "pt-BR"))
            .lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: " ", options: .regularExpression)
            .split(separator: " ").joined(separator: " ")
    }

    func command(from text: String) -> VoiceCommand? {
        switch Self.normalize(text) {
        case "proxima etapa", "proximo passo", "proximo", "proxima": return .nextStep
        case "etapa anterior", "passo anterior", "voltar", "anterior": return .previousStep
        case "repetir etapa", "repetir passo", "repetir", "repete": return .repeatStep
        case "comecar a preparar", "comecar", "iniciar receita": return .startCooking
        case "sair", "sair da receita": return .exit
        default: return nil
        }
    }

    func recipeID(from text: String, recipes: [Recipe]) -> Int? {
        var name = Self.normalize(text)
        for prefix in ["abrir receita de ", "abrir receita ", "abrir "] where name.hasPrefix(prefix) {
            name.removeFirst(prefix.count)
            break
        }
        let matches = recipes.filter { Self.normalize($0.name) == name }
        return matches.count == 1 ? matches.first?.id : nil
    }
}
