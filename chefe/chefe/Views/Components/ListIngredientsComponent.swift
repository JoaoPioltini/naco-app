//
//  ListIngredientsComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI

struct mocklist: Hashable{
    var name: String
    var systemImage: String
}

struct ListIngredientsComponent: View {
    @Binding var recipe: Recipe
    var body: some View {
            ZStack{
                Rectangle()
                    .foregroundColor(.clear)
                    .background(.white)
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .inset(by: 0.5)
                            .stroke(Color(red: 0.1, green: 0.34, blue: 0.2), lineWidth: 1)
                    )
                    
                VStack{
                    Text("Ingredientes")
                    
                    Rectangle()
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
//                    let allIngredients = vm.recipes.flatMap{ $0.ingredients}
//                    Text("\(allIngredients)")
//                    ForEach(Array(allIngredients.enumerated()), id: \.offset){ index, ingredient in
//                        Text("aaaa")
//                            .foregroundStyle(Color.black)
                    
                    Text(recipe.name)
                }
            }
        
//            .border(.red)
        
    }
}

#Preview {
    ListIngredientsComponent(recipe: .constant(Recipe(id: 1, name: "aa", time: "", recipeImage: "", security: [], tool: [], nutrients: [], ingredients: [], steps: [])))
    
}
