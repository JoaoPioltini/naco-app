//
//  RecipesView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 20/10/25.
//

import SwiftUI
import Combine

struct RecipesView: View {
    
    @StateObject var vm = DataViewModel()
    @Environment(\.dismissSearch) var dismissSearch
    @StateObject var speechAnalyzer: SpeechAnalyzer
    let columns = [
        GridItem(),
        GridItem()
    ]
    @State var path = NavigationPath()
    @State private var searchText = ""
    @State private var searchActive = false
    @State private var audio: Bool = false
    @State var count: Int = 0
    
    
    var searchResults: [Recipe]{
        
        if searchText.isEmpty{
            return vm.recipes
        }
        else{
            return vm.recipes.filter{ $0.name.localizedStandardContains(searchText)}
        }
    }
    
    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
    
    var body: some View {
        
        NavigationStack{
            ZStack{
                Image("Background")
                    .opacity(0.5)
                    .ignoresSafeArea(.all)
                    .padding(.top, -200)
                
                ScrollView{
                    LazyVGrid(columns: columns, spacing: 20){
                        ForEach(searchResults){ recipe in
                            NavigationLink(destination: SpecificationView(recipe: recipe).toolbar(.hidden, for: .tabBar)){
                                GridComponent(recipe: recipe)
                                
                            }

                            
                        }
                    }
                    .padding(.horizontal)
                }
                
                .toolbar{
                    Menu("",systemImage: "ellipsis"){
                        Button{
                            if speechAnalyzer.isOn{
                                speechAnalyzer.stop()
                                speechAnalyzer.clearRecognizedText()
                            }
                            else{
                                speechAnalyzer.start()
                            }
                        }
                        label:{
                            Image(systemName: speechAnalyzer.isOn ? "microphone.fill": "microphone.slash.fill" )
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
                
                .searchable(text: $searchText, isPresented: $searchActive, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "pesquise")
                .navigationTitle("Receitas")
                .toolbarTitleDisplayMode(.inlineLarge)
            }
            
            .task{
                await vm.loadRecipes()
            }
            
        }
        .onReceive(timer) { _ in
            if speechAnalyzer.isOn, speechAnalyzer.isProcessing{
                speech()
                speechAnalyzer.clearRecognizedText()
        }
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
        print(recipesName)
        
        var nameTratado = ""
        for name in recipesName{
            nameTratado = name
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
        }
        

//        for token in tokens{
//            if nameTratado.contains(token){
//                print("-----", nameTratado)
//        }
        
        for name in recipesName{
            for token in tokens{
                var nameTratado = name.trimmingCharacters(in: .whitespacesAndNewlines)
                var tokenTratado = token.trimmingCharacters(in: .whitespacesAndNewlines)
//                print("name:", nameTratado)
//                print("token",token)
                if nameTratado.contains(tokenTratado){
                    print("-----", nameTratado)
                }
            }
        }
       

        
 
    }
    
}

#Preview {
    RecipesView(speechAnalyzer: .shared)
}
