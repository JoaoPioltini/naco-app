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
    @Binding var recipe: Recipe
    @Environment(\.dismiss) var dismiss
    @State var stepCount = 0
    @State var alert: Bool = false
    @State var audio: Bool = false
    @State var microphone: Bool = false
    @State var left: Bool = true
    @State var right: Bool = false
    var body: some View {
        
        NavigationStack{
            ZStack{
                Image("Background")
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
                            MicrofoneToggle(microphone: $microphone, stepCount: $stepCount, recipe: $recipe)
                            
                            Button(){
                                audio.toggle()
                            }
                            label:{
                                if(audio == true){
                                    Image(systemName: "speaker.wave.2.fill")
                                    Text("Leitura Assistida")
                                }
                                else{
                                    HStack{
                                        Image(systemName: "speaker.slash.fill")
                                        Text("Leitura Assistida")
                                    }
                                }
                                
                            }
                        }
                        .menuStyle(.borderlessButton)
                        .font(Font.custom("SF Pro", size: 22))
                        .foregroundStyle(Color.mainGreen)
                        .padding(.trailing, 19)
                        
                    }
                    let _ = print(stepCount)
                    ZStack{
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(.mainGreen), lineWidth: 2)
                            .frame(width: 363,height: 346)
                        
                        Image(recipe.steps[0].video)
                            .resizable()
                            .frame(width: 362,height: 345)
                            .clipShape(RoundedRectangle(cornerRadius: 15))
                    }
                    ZStack{
                        //                    RoundedRectangle(cornerRadius: 15)
                        //                        .stroke(Color(.mainGreen), lineWidth: 1)
                        //                        .foregroundStyle(.clear)
                        //                        .frame(width: 360, height: 150)
                        Image("balao")
                        Spacer()
                        Text("\(recipe.steps[0].desc)")
                            .font(Font.custom("SF Pro", size: 20))
                            .frame(width: 219, height: 118)
                            .multilineTextAlignment(.center)
                            .padding(.leading, 95)
                    }
                    .padding(.bottom, 31)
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
                                alert.toggle()
                            }
                            else{
                                playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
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
                    .alert("Gostaria de desistir da receita?", isPresented: $alert) {
                        Button("desistir realmente", role: .destructive) {
                            dismiss()
                        }
                        Button("continuar", role: .cancel) {
                            
                        }
                    }
                    Spacer()
                }
                .padding(.top, 40)
            }
         
            
        }
      
        
        .onChange(of: stepCount){ _ in
            playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            
        }
        .onAppear(){
            playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
        }
    }
}







#Preview {
    @Previewable let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    @Previewable let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                                     Tool(name: "microondas", image: "microwave")]
    @Previewable let step: [Steps] = [Steps(order: 1, desc: "é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 2, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 3, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: "")]
    StepView(recipe: .constant(Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: step)))
}
