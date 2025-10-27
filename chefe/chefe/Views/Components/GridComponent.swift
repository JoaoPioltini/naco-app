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
        ZStack{
            Image(recipe.recipeImage)
                .resizable()
                .frame(width: 160, height: 138)
                .clipShape(RoundedRectangle(
                    cornerRadius: 16)
                )
            VStack(spacing: 62){
                ZStack{
                    UnevenRoundedRectangle(bottomLeadingRadius: 29)
                        .frame(width: 48, height: 48)
                        .foregroundStyle(.white)
                        .border(.red)
                    Image(systemName: "exclamationmark.triangle.fill")
                        .foregroundStyle(.green)
                        .font(.largeTitle)
                        .padding(.leading, 8)
                        .padding(.bottom, 12)
                }
                .padding(.leading, 112)
                
                
                ZStack{
                    UnevenRoundedRectangle(topTrailingRadius: 20)
                        .frame(width: 100, height: 28)
                        .border(.red)
                        .foregroundStyle(.white)
                        .padding(.trailing, 60)
                    let securityDificulty = recipe.security.compactMap{ $0.dificulty}
                    if !securityDificulty.isEmpty{
                        HStack(spacing: 0){
                        ForEach(0...5, id: \.self){ i in
                            if(i < securityDificulty[0]){
                                    Image(systemName: "flame.fill")
                                        .foregroundStyle(Color.black)
                                    
                                }
                            }
                            
                        }
                        .padding(.trailing)
                    }
                    
                }
            }
        }
    }
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    var security: Security = Security(dificulty: 3, supervision: true)
    GridComponent(recipe: Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [security], tool: tool, nutrients: [], ingredients: ingredients, steps: []))
}
