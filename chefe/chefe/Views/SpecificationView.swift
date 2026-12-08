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
    @State private var confirmsExit = false
    @EnvironmentObject var speechAnalyzer: SpeechRecognitionService
    @Environment(\.dismiss) var dismiss
    @Binding var audio: Bool
    var body: some View {
        GeometryReader{ geo in
            
            ZStack{
                VStack{
                    Image(recipe.recipeImage)
                        .resizable()
                        .frame(maxWidth: geo.size.width * 1, maxHeight: 255)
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
           
            .frame(width: geo.size.width * 1, height: geo.size.height * 1.9)
            
            .onReceive(speechAnalyzer.utterances) { text in
                guard speechAnalyzer.isOn, !isPresented, !confirmsExit else { return }
                switch VoiceCommandParser().command(from: text) {
                case .exit: confirmsExit = true
                case .startCooking: isPresented = true
                default: break
                }
            }
            .alert("Sair da receita?", isPresented: $confirmsExit) {
                Button("Sair", role: .destructive) { dismiss() }
                Button("Continuar", role: .cancel) { }
            }
        }
    }
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "Cenoura", quantity: "1", unit: "1", image: "carrot")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    SpecificationView(recipe: Recipe(id: 1, name: "ovo mexico", time: "", recipeImage: "sanduiche", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: []), audio: .constant(true))
        .environmentObject(SpeechRecognitionService())
    
}






