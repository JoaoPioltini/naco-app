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
    @State var isPresented: Bool = false
    var body: some View {
        ScrollView{
            VStack{
                Image(recipe.recipeImage)
                    .resizable()
                    .frame(maxWidth: .infinity, maxHeight: 250)
                
                Text(recipe.name)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .padding(.leading)
                    .font(.largeTitle)
                Rectangle()
                    .frame(height: 4)
                    .foregroundStyle(Color.green)
                
                StatsComponent(recipe: $recipe)
                    .padding(.top)
                VStack(spacing: 13){
                    IngredientsComponents(recipe: $recipe)
                        .padding(.top)
                    ToolComponents(recipe: $recipe)
                }
                
                Button{
                    isPresented.toggle()
                    
                }
                
                label: {
                    
                    ZStack{
                        RoundedRectangle(cornerRadius: 30)
                            .frame(width: 352, height: 50)
                            .foregroundStyle(Color.green)
                        Text("Começar a preparar")
                            .foregroundStyle(Color.white)
                            .font(.title2)
                    }
                    
                }
                .fullScreenCover(isPresented: $isPresented){
                    StepView(recipe: $recipe)
                }
                
                .padding(.top)
                
                
                
                
            }
            
        }
        .ignoresSafeArea(.all)
        
       
    }
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    SpecificationView(recipe: Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: []))
    
}
