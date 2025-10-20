
import Foundation
import Combine

class ViewModel: ObservableObject {
    @Published var recipes: [Recipe] = Recipe.loadCSV(from: "Receita-Tabela")
    @Published var ingredients: [Ingredients] = Ingredients.loadCSV(from: "Ingredientes-Tabela")
//
    func FilterIngredients(id: String) -> [Ingredients]{
        return ingredients.filter{ ingredient in
            ingredient.id == id
            
        }
        
    }
    
    
}
