//
//  SpecificationView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI
//
struct SpecificationView: View {
    //    @StateObject var vm = ViewModel()
    var img: String = "suco de uva"
    @State var recipe: Recipe
    @State var isPresented: Bool = false
    var body: some View {
        
        ZStack{
            VStack{
                Image(recipe.recipeImage)
                    .resizable()
                    .frame(maxWidth: .infinity, maxHeight: 250)
                Spacer()
                
            }
            ScrollView{
                    VStack{
                        Text(recipe.name)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .padding(.leading)
                            .font(.largeTitle)
                            .bold()
                            .foregroundStyle(.mainGreen)
                            .padding(.top)
                        Rectangle()
                            .frame(height: 8)
                            .foregroundStyle(.mainGreen)
                        
                        StatsComponent(recipe: $recipe)
                            .padding(.top)
                        VStack(spacing: 13){
                            IngredientsComponents(recipe: $recipe)
                                .padding(.top)
                            ToolComponents(recipe: $recipe)
                        }
                        
                    }
                    .background{
                        Color.white
                    }
                    .padding(.vertical, 250)
                }
            .ignoresSafeArea(.all)
           
//            .scrollBounceBehavior(.basedOnSize, axes: .vertical)
           
                .fullScreenCover(isPresented: $isPresented){
                    StepView(recipe: $recipe)
                }
        }
        .ignoresSafeArea(.all)
        Button{
            isPresented.toggle()
            
        }
        label: {
            
            ZStack{
                RoundedRectangle(cornerRadius: 30)
                    .frame(width: 352, height: 50)
                    .foregroundStyle(.mainGreen)
                Text("Começar a preparar")
                    .foregroundStyle(Color.white)
                    .font(.title2)
            }
        }
    }
    
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "Cenoura", quantity: "1", unit: "1", image: "carrot")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    SpecificationView(recipe: Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: []))
    
}





//
//#Preview {
//    DoubleSidedBackgroundScrollView(topColor: .blue, bottomColor: .red) {
//        VStack {
//
//          
//        }
//        
//    }
//}


