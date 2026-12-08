//
//  StepView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 23/10/25.
//

import Foundation
import SwiftUI
import AVFoundation
import AVKit


struct StepView: View {
    @Environment(\.horizontalSizeClass) var hSize
    @EnvironmentObject var speechAnalyzer: SpeechRecognitionService
    @EnvironmentObject private var narration: NarrationService
    @Binding var recipe: Recipe
    @Environment(\.dismiss) var dismiss
    @StateObject private var sessionVM: CookingSessionViewModel
    private var stepCount: Int { sessionVM.session.stepIndex }
    private var left: Bool { !sessionVM.session.canGoBack }
    private var right: Bool { !sessionVM.session.canGoForward }

    init(recipe: Binding<Recipe>, audio: Binding<Bool>, isLoading: Bool = true) {
        _recipe = recipe
        _audio = audio
        _isLoading = State(initialValue: isLoading)
        _sessionVM = StateObject(wrappedValue: CookingSessionViewModel(stepTotal: recipe.wrappedValue.steps.count))
    }
    @State var alert: Bool = false
    @Binding var audio: Bool
    @State var microphone: Bool = false
    @State var isLoading: Bool = true
    var body: some View {
        GeometryReader{ geo in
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
                                .lineLimit(1)
                                .minimumScaleFactor(0.7)
                            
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
                        
                        
                        
                        if recipe.steps.indices.contains(stepCount){
                            
                            GifView(source: recipe.steps[stepCount].video, isLoading: $isLoading)
                                .overlay(RoundedRectangle(cornerRadius: 15).stroke(Color.mainGreen, lineWidth: 3))
                                .frame(maxWidth: 900, maxHeight: 300)
                                .padding(.horizontal)
                                
                            
                            
                        }
                        
                        Group {
                            if hSize == .regular {
                                
                                ZStack(alignment: .center) {
                                    Image("chef")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxWidth: 480)
                                        .layoutPriority(0)
                                    
                                    if recipe.steps.indices.contains(stepCount) {
                                        Text(recipe.steps[stepCount].desc)
                                            .font(.system(.title3, design: .rounded))
                                            .multilineTextAlignment(.center)
                                            .padding(.vertical, 14)
                                            .padding(.horizontal, 16)
                                            .frame(maxWidth: 520)
                                            .fixedSize(horizontal: false, vertical: true)
                                            .layoutPriority(1)
                                    }
                                }
                                .padding(.horizontal)
                            } else {
                                
                                ZStack {
                                    Image("chef")
                                        .resizable()
                                        .scaledToFit()
                                        .frame(maxHeight: 240)
                                        .padding(.trailing)
                                    
                                    if recipe.steps.indices.contains(stepCount) {
                                        Text(recipe.steps[stepCount].desc)
                                            .font(.system(.body, design: .rounded))
                                            .multilineTextAlignment(.center)
                                            .padding(.bottom, 15)
                                            .padding(.leading, 90)
                                            .frame(maxWidth: 230)
                                            .fixedSize(horizontal: false, vertical: true)
                                    }
                                }
                                //                            .padding(.horizontal)
                            }
                        }
                        .padding(.top, 6)
                        ProgressView(
                            value: Double(min(stepCount + 1, recipe.steps.count)),
                            total: Double(max(1, recipe.steps.count))
                        )
                        .progressViewStyle(GaugeProgressStyle())
                        .frame(maxWidth: 800)
                        .padding(.horizontal)
                        
                        HStack(spacing: 32){
                            Button{
                                sessionVM.previous()
                            }
                            label:{
                                ZStack{
                                    Circle()
                                        .frame(maxWidth: 60)
                                        .foregroundStyle(!left ? Color(.mainGreen) : Color(.white))
                                    Image(systemName: "arrow.left")
                                        .foregroundStyle(!left ? Color(.white) : Color(.black))
                                }
                            }
                            .disabled(left)
                            Button{
                                
                                if(stepCount == recipe.steps.count-1){
                                    sessionVM.finish()
                                }
                                
                                else if audio, recipe.steps.indices.contains(stepCount) {
                                    narration.play(resource: "\(recipe.id)_\(recipe.steps[stepCount].order)")
                                }
                                
                            }
                            label: {
                                if(stepCount == recipe.steps.count - 1){
                                    ZStack{
                                        Circle()
                                            .frame(maxWidth: 100)
                                            .foregroundStyle(.mainGreen)
                                        Image(systemName: "checkmark")
                                            .font(Font.custom("", size: 32))
                                            .foregroundStyle(.white)
                                    }
                                }
                                else{
                                    ZStack{
                                        Circle()
                                            .frame(maxWidth: 100)
                                            .foregroundStyle(.mainGreen)
                                        Image(systemName: "arrow.trianglehead.clockwise")
                                            .font(Font.custom("", size: 32))
                                            .foregroundStyle(.white)
                                    }
                                }
                            }
                            
                            Button{
                                sessionVM.next()
                            }
                            label:{
                                ZStack{
                                    Circle()
                                        .frame(maxWidth: 60)
                                        .foregroundStyle(!right ? Color(.mainGreen) : Color(.white))
                                    Image(systemName: "arrow.right")
                                        .foregroundStyle(!right ? Color(.white) : Color(.black))
                                }
                            }
                            .disabled(right)
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        
                        .alert("Você tem certeza que quer sair da receita?", isPresented: $alert) {
                            Button("Sim", role: .destructive) {
                                dismiss()
                            }
                            Button("Não", role: .cancel) {
                                
                            }
                        }
                        .alert("Gostaria de voltar ao menu?", isPresented: Binding(
                            get: { sessionVM.session.isCompletionPresented },
                            set: { if !$0 { sessionVM.dismissCompletion() } }
                        )){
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
        }
        
        .speechFeedback()
        .onChange(of: stepCount){ _, _ in
            if audio, recipe.steps.indices.contains(stepCount){
                narration.play(resource: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            }
            
        }
        .onAppear(){
            if audio, recipe.steps.indices.contains(stepCount){
                narration.play(resource: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            }

        }
        .onChange(of: audio) { _, enabled in
            if enabled, recipe.steps.indices.contains(stepCount) {
                narration.play(resource: "\(recipe.id)_\(recipe.steps[stepCount].order)")
            } else { narration.stop() }
        }
        .onDisappear { narration.stop() }
        .alert("Leitura assistida", isPresented: Binding(
            get: { narration.errorMessage != nil },
            set: { if !$0 { narration.errorMessage = nil } }
        )) {
            Button("OK", role: .cancel) { narration.errorMessage = nil }
        } message: { Text(narration.errorMessage ?? "") }
        .onReceive(speechAnalyzer.utterances) { text in
            guard speechAnalyzer.isOn, !narration.isPlaying, !alert, !sessionVM.session.isCompletionPresented else { return }
            switch sessionVM.command(from: text) {
            case .nextStep: sessionVM.next()
            case .previousStep: sessionVM.previous()
            case .repeatStep:
                if audio, recipe.steps.indices.contains(stepCount) {
                    narration.play(resource: "\(recipe.id)_\(recipe.steps[stepCount].order)")
                }
            case .exit: alert = true
            default: break
            }
        }
    }

}


#Preview {
    
    @Previewable let ingredients: [Ingredients] = [Ingredients(name: "a", quantity: "1", unit: "1", image: "suco de uva")]
    @Previewable let tool: [Tool] = [Tool(name: "microondas", image: "microwave"),
                                     Tool(name: "microondas", image: "microwave")]
    @Previewable let step: [Steps] = [Steps(order: 1, desc: "é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 2, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: ""), Steps(order: 3, desc: "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,", video: "suco de uva", textVoice: "", voiceOver: "", speech: "")]
    StepView(recipe: .constant(Recipe(id: 1, name: "Ovo mexido simples", time: "", recipeImage: "suco de uva", security: [], tool: tool, nutrients: [], ingredients: ingredients, steps: step)), audio: .constant(true), isLoading: true)
        .environmentObject(SpeechRecognitionService())
        .environmentObject(NarrationService(speech: SpeechRecognitionService()))
}
