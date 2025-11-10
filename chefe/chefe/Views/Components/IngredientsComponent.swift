
import SwiftUI

struct IngredientsComponents: View {
    @Binding var recipe: Recipe
    var body: some View {
        VStack {
            Text("Ingredientes:")
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.top, 8)
                .foregroundStyle(.mainGreen)
            
            DottedLine()
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                .frame(width: 361, height: 1)
                .foregroundStyle(.mainGreen)
            
            
            ForEach(Array(recipe.ingredients.enumerated()), id: \.offset){ index,  ingredient in
                HStack(spacing: 27){
                    Image(systemName: ingredient.image)
                        .font(.largeTitle)
                        .foregroundStyle(.mainGreen)
                    Text(ingredient.name)
                        .font(.largeTitle)
                        .foregroundStyle(.mainGreen)
                        
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.leading, -3)
                
                
                Rectangle()
                    .frame(width: 361, height: 1)
//                    .foregroundStyle(.clear)
                
            }
            
        }
        .padding(.horizontal)
        .frame(width: 361)
        .overlay(content: {
            RoundedRectangle(cornerRadius: 15)
                .stroke(Color(red: 0.1, green: 0.34, blue: 0.2), lineWidth: 1)
        })
        .clipShape(RoundedRectangle(cornerRadius: 15))
        
        
    }
}

#Preview {
    let Ingredients = [Ingredients(name: "Cenoura", quantity: "1", unit: "", image: "carrot.fill")]
    IngredientsComponents(recipe: .constant(Recipe(id: 1, name: "Cenoura", time: "", recipeImage: "", security: [], tool: [Tool(name: "microondas", image: "microwave")], nutrients: [], ingredients: Ingredients, steps: [])))
}
