//
//  StepView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 23/10/25.
//

import Foundation
import SwiftUI
import AVFoundation


struct StepView: View {
    @EnvironmentObject var speechAnalyzer: SpeechAnalyzer
    @Binding var recipe: Recipe
    @Environment(\.dismiss) var dismiss
    @State var stepCount = 1
    @State var alert: Bool = false
    @State var audio: Bool = false
    @State var microphone: Bool = false
    @State var left: Bool = true
    @State var right: Bool = false
    @State var endRecipe: Bool = false
    var body: some View {
        NavigationStack{
            ZStack{
                Image("Background")
                    .resizable()
                    .opacity(0.8)
                    .ignoresSafeArea(.all)
                
                VStack{
                    HStack(spacing: .zero){
                        Button{
                            alert.toggle()
                        }
                        label: {
                            Image(systemName: "x.circle")
                                .font(Font.custom("SF Pro", size: 38))
                                .foregroundStyle(.mainGreen)
                        }
                        .padding(.leading, 16)
                        Spacer()
                        Text("\(recipe.name)")
                            .font(Font.custom("SF Pro", size: 28))
                            .foregroundStyle(.mainGreen)
                        Spacer()
                        Menu("",systemImage: "ellipsis"){
                            MicrofoneToggle(microphone: $microphone)
                            Button(){
                                audio.toggle()
                            }
                            label:{
                                if(audio == true){
                                    Image(systemName: "speaker.wave.2.fill")
                                    Text("Leitura ligada")
                                }
                                else{
                                    HStack{
                                        Image(systemName: "speaker.slash.fill")
                                        Text("Leitura desligada")
                                    }
                                }
                            }
                        }
                        .menuStyle(.borderlessButton)
                        .font(Font.custom("SF Pro", size: 22))
                        .foregroundStyle(Color.mainGreen)
                        .padding(.trailing, 19)
                        
                    }
                    
                    ZStack{
                   
                        GifImageView("\(recipe.id)_\(recipe.steps[stepCount].order)")
                            
                            
                            //.resizable()
                            //.border(.red)
                            .scaledToFit()
                            //.scaleEffect(1)
//                            .aspectRatio(contentMode: .fill)
                            .frame(width: 360)
                            
//                            .clipShape(RoundedRectangle(cornerRadius: 15))
                            //.padding(.vertical, )
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(.mainGreen), lineWidth: 3)
                            .frame(width: 332,height: 252)
                            .padding(.top, -80)
                            
                        //Image(recipe.steps[0].video)
                        
                    }
                    ZStack{
                        Image("chef")
                            .frame(width: 350,height: 200)
                            .scaleEffect(0.33)
                            .padding(.trailing, 16)
                            .padding(.top,30)
                        
                        Text("\(recipe.steps[0].desc)")
                            .font(Font.custom("SF Pro", size: 20))
                            .frame(width: 219, height: 118)
                            .multilineTextAlignment(.center)
                            .padding(.leading, 95)
                    }
                    ProgressView(value: Double(stepCount), total: Double(recipe.steps.count))
                        .progressViewStyle(GaugeProgressStyle())
                        .padding(.bottom, 32)
                    HStack{
                        Button{
                            if(stepCount > 0){
                                stepCount -= 1
                                right = false
                                if (stepCount == 0){
                                    left = true
                                }
                            }
                            
                        }
                        label:{
                            ZStack{
                                Circle()
                                    .frame(width: 46)
                                    .foregroundStyle(!left ? Color(.mainGreen) : Color(.white))
                                Image(systemName: "arrow.left")
                                    .foregroundStyle(!left ? Color(.white) : Color(.black))
                            }
                        }
                        .disabled(left)
                        Button{
                            if(stepCount == recipe.steps.count){
                                endRecipe.toggle()
                            }
                            else{
                                if audio{
                                    playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
                                }
                            }
                        }
                        label: {
                            if(stepCount == recipe.steps.count){
                                ZStack{
                                    Circle()
                                        .frame(width: 86)
                                        .foregroundStyle(.mainGreen)
                                    Image(systemName: "checkmark")
                                        .font(Font.custom("", size: 32))
                                        .foregroundStyle(.white)
                                }
                            }
                            else{
                                ZStack{
                                    Circle()
                                        .frame(width: 86)
                                        .foregroundStyle(.mainGreen)
                                    Image(systemName: "arrow.trianglehead.clockwise")
                                        .font(Font.custom("", size: 32))
                                        .foregroundStyle(.white)
                                }
                            }
                        }
                        
                        Button{
                            if(stepCount < recipe.steps.count ){
                                stepCount += 1
                                left = false
                                if(stepCount == recipe.steps.count){
                                    right = true
                                }
                            }
                        }
                        label:{
                            ZStack{
                                Circle()
                                    .frame(width: 46)
                                    .foregroundStyle(!right ? Color(.mainGreen) : Color(.white))
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(!right ? Color(.white) : Color(.black))
                            }
                        }
                        .disabled(right)
                    }
                    .alert("Você tem certeza que quer sair da receita?", isPresented: $alert) {
                        Button("Sim", role: .destructive) {
                            dismiss()
                        }
                        Button("Não", role: .cancel) {
                            
                        }
                    }
                    .alert("Gostaria de voltar ao menu?", isPresented: $endRecipe){
                        Button("Continuar na receita", role: .cancel){
                            
                        }
                        Button("Voltar ao menu"){
                            dismiss()
                        }
                    }
                    Spacer()
                }
            }
        }
        
        
        .onChange(of: stepCount){ _ in
            if stepCount > 0 && stepCount < recipe.steps.count && audio{
                playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            }
            
        }
        .onAppear(){
            if audio{
                playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            }
        }
        .onReceive(speechAnalyzer.deltaText){ delta in
            if speechAnalyzer.isOn, speechAnalyzer.isProcessing{
                voiceCommands(delta: delta)
            }
            
        }
    }
    private func voiceCommands(delta: String){
        var tokens = delta
            .split(separator: " ")
            .map { String($0) }
        
        let nextKeywords = [
            "proximo", "proxima", "seguinte",
            "pula", "depois", "frente", "pronto"
        ]
        
        let prevKeywords = [
            "volta", "voltar", "anterior",
            "antes", "atras", "retorna", "retornar"
        ]
        
        let keepKeywords = [
            "repete", "mantem", "novamente",
            "refaz", "refazer", "replay"
        ]
        
        
        let totalNextMatches = tokens.contains{ nextKeywords.contains($0) }
        let totalPrevMatches = tokens.contains { prevKeywords.contains($0) }
        let totalKeepMatches = tokens.contains{ keepKeywords.contains($0) }
        
        
        let securityDificulty = recipe.security.compactMap{ $0.dificulty}
        
        if totalNextMatches && securityDificulty[0] > 0{
            stepCount+=1
        }
        if totalPrevMatches{
            if stepCount > 0 {
                stepCount-=1
            }
        }
        if totalKeepMatches && audio{
            playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            
        }
        
        if tokens.contains("sair"){
            dismiss()
        }
    }
}


#Preview {
    
    @Previewable let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    @Previewable let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                                     Tool(name: "microondas", image: "microwave")]
    @Previewable let step: [Steps] = [Steps(order: 1, desc: "é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 2, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 3, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: "")]
    StepView(recipe: .constant(Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: step)))
        .environmentObject(SpeechAnalyzer.shared)
}
