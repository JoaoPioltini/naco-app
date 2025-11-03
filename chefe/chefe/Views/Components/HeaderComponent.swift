//
//  HeaderComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 03/11/25.
//

import SwiftUI
import Combine

struct HeaderComponent: View{
    @Binding var microphone: Bool
    @Binding var audio: Bool
    @StateObject var vm = DataViewModel()
    @StateObject private var speechAnalyzer = SpeechAnalyzer()
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    @State var count: Int = 0
    
    var body: some View{
        HStack{
            Text("Receitas")
                .font(Font.custom("SF Pro", size: 34))
                .foregroundStyle(.mainGreen)
                .padding(.horizontal)
            Spacer()
            Menu("",systemImage: "ellipsis"){
                Button{
                    microphone.toggle()
                    if microphone{
                        speechAnalyzer.start()
                        speechAnalyzer.clearRecognizedText()
                    }
                    else{
                        speechAnalyzer.stop()
                    }
                }
                label:{
                    if(microphone == true){
                        
                        Image(systemName: "microphone.fill")
                        Text("Controle por voz")
                    }
                    else{
                        Image(systemName: "microphone.slash.fill")
                        Text("Controle por voz")
                    }
                }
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
        .onReceive(timer){ _ in
            speech()
        }
        .task{
            await vm.loadRecipes()
        }
        
    }
    func speech(){
        guard let rawText = speechAnalyzer.recognizedText,
              rawText.isEmpty == false else {
            print("nextStep: sem texto, saindo")
            return
        }
        
        let cleaned = rawText
            .lowercased()
            .replacingOccurrences(of: ",", with: " ")
            .replacingOccurrences(of: ".", with: " ")
            .replacingOccurrences(of: "!", with: " ")
            .replacingOccurrences(of: "?", with: " ")
            .replacingOccurrences(of: "á", with: "a")
            .replacingOccurrences(of: "à", with: "a")
            .replacingOccurrences(of: "â", with: "a")
            .replacingOccurrences(of: "ã", with: "a")
            .replacingOccurrences(of: "é", with: "e")
            .replacingOccurrences(of: "ê", with: "e")
            .replacingOccurrences(of: "í", with: "i")
            .replacingOccurrences(of: "ó", with: "o")
            .trimmingCharacters(in: .whitespacesAndNewlines)
        
        var tokens = cleaned
            .split(separator: " ")
            .map { String($0) }
        
        var recipesName: [String] = []
        for receita in vm.recipes{
            recipesName.append(receita.name)
        }
       
        let totalMatches = tokens.filter { recipesName.contains($0) }.count
        let verify = totalMatches - count
        
        if verify>0{
            let Matches = tokens.filter { recipesName.contains($0) }.last
            print("matches: ", Matches)
        }
 
    }
}



