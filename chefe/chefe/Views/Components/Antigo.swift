//
//  ToolComponents.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 22/10/25.
//

import SwiftUI

struct TestView: View {
    @Binding var recipe: Recipe
    var body: some View {
        VStack{
            DottedLine()
                .stroke(style: StrokeStyle(lineWidth: 1, dash: [5]))
                .frame(height: 1)
            ZStack{
                UnevenRoundedRectangle(cornerRadii: .init(
                    topLeading: 15.0,
                    topTrailing: 15.0),
                                       style: .continuous)
                .stroke(Color(red: 0.1, green: 0.34, blue: 0.2), lineWidth: 1)
                .frame(height: 31)
                .foregroundStyle(Color.clear)
               
                
                Text("Utensílios")
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.horizontal)
            }
            ZStack{
                let toolCount = recipe.tool.count
                VStack(spacing: 0){
                    ForEach(Array(recipe.tool.enumerated()), id: \.offset){ index,  tool in
                        ZStack{
                            if index == toolCount-1{
                                
                                UnevenRoundedRectangle(cornerRadii: .init(
                                    bottomLeading: 15,
                                    bottomTrailing: 15),
                                                       style: .continuous)
                                .stroke(Color.black, lineWidth: 1)
                                .foregroundStyle(Color.clear)
                                .frame(height: 66)
                            }
                            else{
                                Rectangle()
                                    .stroke(Color.black, lineWidth: 1)
                                    .foregroundStyle(Color.clear)
                                    .frame(height: 66)
                            }
                            
                            HStack(spacing: 27){
                                Image(systemName: tool.image)
                                    .font(.largeTitle)
                                Text(tool.name)
                                    .font(.largeTitle)
                            }
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading, 17)
                        }
                    }
                }
            }
            
        .padding(.top, -10)
        }
        .frame(width: 361)
    }
}

#Preview {
    let Ingredients = [Ingredients(name: "Cenoura", quantity: "1", unit: "", image: "carrot.fill")]
    TestView(recipe: .constant(Recipe(id: 1, name: "Cenoura", time: "", recipeImage: "", security: [], tool: [Tool(name: "microondas", image: "microwave")], nutrients: [], ingredients: Ingredients, steps: [])))
}


