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
    @EnvironmentObject var speechAnalyzer: SpeechRecognitionService
    let columns = [
        GridItem(),
        GridItem()
    ]
    
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.mainGreen]
        
    }
    @State var path = NavigationPath()
    @State private var searchText = ""
    @State private var searchActive = false
    @State private var audio: Bool = false
    @State var count: Int = 0
    @State var speechBuffer: String = ""
    @State var selectedRecipe: Recipe? = nil
    
    var safeSearchResults: [Recipe] {
        searchResults.filter { assetExists($0.recipeImage) }
    }
    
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
        GeometryReader{ geo in
            NavigationStack{
                ZStack{
                    Image("Background")
                        .resizable()
                        .opacity(0.5)
                        .ignoresSafeArea(.all)
                    
                    ScrollView{
                        LazyVGrid(columns: columns, spacing: 16){
                            ForEach(safeSearchResults){ recipe in
                                Button { selectedRecipe = recipe } label: {
                                    
                                    GridComponent(recipe: recipe)
                                }
                                
                            }
                        }
                        .padding(.horizontal)
                    }
                    
                    .toolbar{
                        
                        Menu{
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
                                Label(speechAnalyzer.isOn ? "Microfone ligado" : "Microfone desligado",
                                      systemImage: speechAnalyzer.isOn ? "microphone.fill" : "microphone.slash.fill")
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
                        label: {
                            Image(systemName: "ellipsis")
                                .foregroundStyle(.mainGreen)
                        }
                        
                        .menuStyle(.borderlessButton)
                        .font(Font.custom("SF Pro", size: 22))
                        
                        
                        
                    }
                    
                    .searchable(text: $searchText, isPresented: $searchActive, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "pesquise")
                    .navigationTitle("Receitas")
                    
                    .toolbarTitleDisplayMode(.inlineLarge)
                    //
                    
                }
                
                .task{
                    await vm.loadRecipes()
                }
                .navigationDestination(item: $selectedRecipe){ recipe in
                    SpecificationView(recipe: recipe, audio: $audio)
                    
                }
                
            }
        }
        .onReceive(speechAnalyzer.utterances) { text in
            guard speechAnalyzer.isOn, selectedRecipe == nil else { return }
            if let id = VoiceCommandParser().recipeID(from: text, recipes: vm.recipes) {
                selectedRecipe = vm.recipes.first { $0.id == id }
            }
        }
    }

    private func assetExists(_ name: String) -> Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        return UIImage(named: name) != nil
    }
    
}


#Preview {
    RecipesView()
        .environmentObject(SpeechRecognitionService())
}
