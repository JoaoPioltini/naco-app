//
//  SpecificationView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI

struct SpecificationView: View {
//    @StateObject var vm = ViewModel()
    var img: String = "suco de uva"
    @State var recipe: Recipe
    var body: some View {
        ScrollView{
            VStack{
                Image(recipe.recipeImage)
                    .resizable()
                    .frame(maxWidth: .infinity, maxHeight: 250)
                
                Text("Nome da receita")
                Rectangle()
                    .frame(height: 2)
                    .foregroundStyle(Color.green)
                
                StatsComponent()
                VStack(spacing: 13){
                    IngredientsComponents(recipe: $recipe)
                    ToolComponents(recipe: $recipe)
                }
            }
        }
            .ignoresSafeArea(.all)
    }
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    SpecificationView(recipe: Recipe(id: 1, name: "", time: "", recipeImage: "suco de uva", security: [], tool: [], nutrients: [], ingredients: ingredients, steps: []))
  
}
