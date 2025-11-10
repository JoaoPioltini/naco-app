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
    @EnvironmentObject var speechAnalyzer: SpeechAnalyzer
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
                                NavigationLink(destination: SpecificationView(recipe: recipe, audio: $audio).toolbar(.hidden, for: .tabBar)){
                                    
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
        .onReceive(speechAnalyzer.deltaText){ delta in
            if speechAnalyzer.isOn, speechAnalyzer.isProcessing{
                voiceCommands(delta: delta)
            }
        }
    }
    private func voiceCommands(delta: String) {
        
        let normDelta = speechAnalyzer.normalize(delta)
        guard normDelta.isEmpty == false else { return }
        speechBuffer += " " + normDelta
        let haystack = speechBuffer
        
        let candidates: [(recipe: Recipe, norm: String, tokens: [String])] = vm.recipes.map { r in
            let n = speechAnalyzer.normalize(r.name)
            return (r, n, n.split(separator: " ").map(String.init))
        }
        
        let sorted = candidates.sorted { $0.norm.count > $1.norm.count }
        
        let minTokenMatchesDefault = 2
        
        if let hit = sorted.first(where: { cand in
            if haystack.contains(cand.norm) {
                return true
            }
            let tokens = cand.tokens
            let minTokenMatches = max(minTokenMatchesDefault, tokens.count == 1 ? 1 : minTokenMatchesDefault)
            let matches = tokens.filter { haystack.contains($0) }.count
            return matches >= minTokenMatches
        }) {
            selectedRecipe = hit.recipe
            speechBuffer = ""
        }
        
        if speechBuffer.count > 300 {
            speechBuffer.removeFirst(speechBuffer.count - 300)
        }
    }
    
    private func assetExists(_ name: String) -> Bool {
        guard !name.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else { return false }
        return UIImage(named: name) != nil
    }
    
}


#Preview {
    RecipesView()
        .environmentObject(SpeechAnalyzer.shared)
}
