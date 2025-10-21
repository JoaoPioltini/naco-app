
import Foundation
import Combine

class ViewModel: ObservableObject {
    @Published var recipes: [Recipe] = Recipe.loadCSV(from: "Receita-Tabela")
    @Published var ingredients: [Ingredients] = Ingredients.loadCSV(from: "Ingredientes-Tabela")
    @Published var steps: [Step] = Step.loadCSV(from: "Etapa-Tabela")
    @Published var securitys: [Security] = Security.loadCSV(from: "Seguranca-Tabela")
    
    func FilterIngredients(id: String) -> [Ingredients]{
        return ingredients.filter{ ingredient in
            ingredient.id_recipe == id
        }
    }
    func FilterStep(id: String) -> [Step]{
        return steps.filter{ step in
            step.id_recipe == id
        }
    }
    func FilterSecurity(id: String) -> [Security]{
        return securitys.filter{ security in
            security.id_recipe == id
        }
    }

}
