//
//  SpecificationView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI
//
struct SpecificationView: View {
    var img: String = "suco de uva"
    @State var recipe: Recipe
    @State var isPresented: Bool = false
    @EnvironmentObject var speechAnalyzer: SpeechAnalyzer
    @Environment(\.dismiss) var dismiss
    @Binding var audio: Bool
    var body: some View {
        GeometryReader{ geo in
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
                    StepView(recipe: $recipe, audio: $audio)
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
            .frame(width: geo.size.width * 1, height: geo.size.height * 1.87)
            
            .onReceive(speechAnalyzer.deltaText){ delta in
                if speechAnalyzer.isOn, speechAnalyzer.isProcessing{
                    voiceCommands(delta: delta)
                }
                
            }
        }}
    
    func voiceCommands(delta: String){
        let tokens = delta
            .split(separator: " ")
            .map { String($0) }
        
        let backKeyWords = ["sair"]
        let startKeyWords = ["comecar", "comeca", "iniciar", "inicia", "preparar", "cozinhar"]
        
        let backTotalMatches = tokens.contains{ backKeyWords.contains($0) }
        let startTotalMatches = tokens.contains{ startKeyWords.contains($0) }
        
        if backTotalMatches{
            dismiss()
        }
        if startTotalMatches{
            isPresented = true
        }
        
    }
    
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "Cenoura", quantity: "1", unit: "1", image: "carrot")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    SpecificationView(recipe: Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: []), audio: .constant(true))
        .environmentObject(SpeechAnalyzer.shared)
    
}






