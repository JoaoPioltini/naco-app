//
//  GridComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 20/10/25.
//

import SwiftUI

struct GridComponent: View {
    @State var unStack: String?
    var recipe: Recipe
    var body: some View {
        VStack{
            if let image = UIImage(named: recipe.recipeImage) {
                Image(uiImage: image)
                    .resizable()
                    .frame(width: 160, height: 138)
                    .clipShape(RoundedRectangle(
                        cornerRadius: 16))
            } else {
                Image(systemName: "fork.knife")
                    .frame(width: 160, height: 138)
                    .accessibilityHidden(true)
            }
            Text("\(recipe.name)")
                .frame(width: 160)
            
                .lineLimit(1)
                .foregroundStyle(.mainGreen)
                .font(
                Font.custom("SF Pro", size: 15)
                .weight(.semibold))
            
            
        }
    }
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    var security: Security = Security(dificulty: 3, supervision: true)
    GridComponent(recipe: Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "sanduiche", security: [security], tool: tool, nutrients: [], ingredients: ingredients, steps: []))
}
