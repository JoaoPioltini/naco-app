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
    @State var stepCount = 1
    @State var alert: Bool = false
    @State var audio: Bool = true
    
    var body: some View {
        NavigationStack{
            ZStack{
                Image("Background")
                    .opacity(0.4)
                    .ignoresSafeArea(.all)
                VStack{
                    let _ = print(stepCount)
                    RoundedRectangle(cornerRadius: 0)
                        .frame(height: 8)
                    Image(recipe.steps[0].video)
                        .resizable()
                        .frame(width: 362,height: 345)
                        .clipShape(RoundedRectangle(cornerRadius: 30))
                    ProgressView(value: Double(stepCount), total: Double(recipe.steps.count))
                        .progressViewStyle(GaugeProgressStyle())
                    ZStack{
                        RoundedRectangle(cornerRadius: 15)
                            .stroke(Color(.mainGreen), lineWidth: 1)
                            .foregroundStyle(.clear)
                            .frame(width: 360, height: 150)
                        Text("\(recipe.steps[0].desc)")
                            .font(Font.custom("SF Pro", size: 17))
                            .frame(width: 264)
                            .multilineTextAlignment(.center)
                    }
                    HStack{
                        Button{
                            
                            if(stepCount > 0){
                                stepCount -= 1
                            }
                        }
                        label:{
                            ZStack{
                                Circle()
                                    .frame(width: 46)
                                Image(systemName: "arrow.left")
                                    .foregroundStyle(.white)
                            }
                        }
                        Button{
                            
                            playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
                        }
                        label: {
                            ZStack{
                                Circle()
                                    .frame(width: 86)
                                Image(systemName: "arrow.trianglehead.counterclockwise")
                                    .foregroundStyle(.white)
                            }
                        }
                        
                        Button{
                            if(stepCount < recipe.steps.count){
                                stepCount += 1
                            }
                            else{
                                alert.toggle()
                            }
                        }
                        label:{
                            ZStack{
                                Circle()
                                    .frame(width: 46)
                                Image(systemName: "arrow.right")
                                    .foregroundStyle(.white)
                            }
                        }
                    }
                    Text("\(stepCount)/\(recipe.steps.count)")
                    
                    Button("Desistir") {
                        alert.toggle()
                    }
                    //                .buttonStyle(.glassProminent)
                    .alert("Gostaria de desistir da receita?", isPresented: $alert) {
                        Button("desistir realmente", role: .destructive) {
                            dismiss()
                        }
                        Button("continuar", role: .cancel) {
                            
                        }
                    }
                }
                
                //}
                .toolbar{
                    ToolbarItem(placement: .automatic){
                        Button{
                            audio.toggle()
                        }
                        label:{
                            if(audio == true){
                                CircleToggle(symble: "speaker.wave.2",activated: audio)
                            }
                            else{
                                CircleToggle(symble: "speaker.slash.fill",activated: audio)
                            }
                        }
                    }
                    ToolbarItem(placement: .automatic){
                        MicrofoneToggle(stepCount: $stepCount, recipe: $recipe)
                        
                    }
                }
                .navigationBarTitleDisplayMode(.automatic)
                .navigationTitle("\(recipe.name)")
            }
            .onChange(of: stepCount){ _ in
                playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
                
            }
            .onAppear(){
                playSound(sound: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            }
        }
    }
}







#Preview {
    @Previewable let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    @Previewable let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                        Tool(name: "microondas", image: "microwave")]
    @Previewable let step: [Steps] = [Steps(order: 1, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 1, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 1, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: "")]
    StepView(recipe: .constant(Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: step)))
}
