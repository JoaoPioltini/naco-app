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
    @StateObject var speechVM = SpeechViewModel()
    @EnvironmentObject var speechAnalyzer: SpeechAnalyzer
    @Environment(\.dismiss) var dismiss
    var body: some View {
<<<<<<< Updated upstream
        
        ZStack{
            VStack{
                Image(recipe.recipeImage)
                    .resizable()
                    .frame(maxWidth: .infinity, maxHeight: 250)
                Spacer()
                
            }
            ScrollView{
=======
        GeometryReader{ geo in
            
            ZStack{
                VStack{
                    Image(recipe.recipeImage)
                        .resizable()
                        .frame(maxWidth: geo.size.width * 1, maxHeight: 255)
                    Spacer()
                }
                
                ScrollView{
>>>>>>> Stashed changes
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
<<<<<<< Updated upstream
=======
                    
                    
>>>>>>> Stashed changes
                }
            .ignoresSafeArea(.all)
<<<<<<< Updated upstream
           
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
        .onReceive(speechAnalyzer.deltaText){ delta in
            if speechAnalyzer.isOn, speechAnalyzer.isProcessing{
                voiceCommands(delta: delta)
            }
            
        }
    }
    
    func voiceCommands(delta: String){
        let tokens = delta
            .split(separator: " ")
            .map { String($0) }
        
        let backKeyWords = ["voltar", "volta", "antes", "receitas"]
        let startKeyWords = ["comecar", "comeca", "iniciar", "inicia", "preparar", "cozinhar"]
        
        let backTotalMatches = tokens.contains{ backKeyWords.contains($0) }
        let startTotalMatches = tokens.contains{ startKeyWords.contains($0) }
        
        if backTotalMatches{
            dismiss()
        }
        if startTotalMatches{
            isPresented = true
        }
  
=======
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
            
            .onReceive(speechAnalyzer.deltaText){ delta in
                switch speechVM.command(from: delta) {
                case .startCooking:
                    isPresented = true
                case .exit:
                    dismiss()
                default:
                    break
                }
            }
        }
        //
        
>>>>>>> Stashed changes
    }
    
}

#Preview {
    let ingredients: [Ingredients] = [Ingredients(name: "Cenoura", quantity: "1", unit: "1", image: "carrot")]
    let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    SpecificationView(recipe: Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: []))
    
}




<<<<<<< Updated upstream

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


=======
>>>>>>> Stashed changes
