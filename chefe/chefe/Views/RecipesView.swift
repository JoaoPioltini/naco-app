//
//  RecipesView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 20/10/25.
//

import SwiftUI
import Combine


struct RecipesView: View {
    
    @StateObject var vm = RecipesViewModel()
    @Environment(\.dismissSearch) var dismissSearch
    @EnvironmentObject var speechAnalyzer: SpeechRecognitionService
    let columns = [
        GridItem(),
        GridItem()
    ]
    
    init() {
        UINavigationBar.appearance().largeTitleTextAttributes = [.foregroundColor: UIColor.mainGreen]
        
    }
    @State private var searchText = ""
    @State private var searchActive = false
    @State private var audio: Bool = false
    @State var selectedRecipe: Recipe? = nil
    
    var searchResults: [Recipe]{
        if searchText.isEmpty{
            return vm.recipes
        }
        else{
            return vm.recipes.filter{ $0.name.localizedStandardContains(searchText)}
        }
    }
    
    
    var body: some View {
        GeometryReader{ geo in
            NavigationStack{
                ZStack{
                    Image("Background")
                        .resizable()
                        .opacity(0.5)
                        .ignoresSafeArea(.all)
                    
                    ScrollView{
                        if vm.state == .loading { ProgressView("Carregando receitas…").padding() }
                        if case .failed(let message) = vm.state {
                            ContentUnavailableView {
                                Label("Não foi possível carregar", systemImage: "exclamationmark.triangle")
                            } description: { Text(message) } actions: {
                                Button("Tentar novamente") { Task { await vm.loadRecipes(force: true) } }
                            }
                        }
                        if vm.state == .empty {
                            ContentUnavailableView("Nenhuma receita disponível", systemImage: "book.closed")
                        } else if vm.state == .loaded, searchResults.isEmpty {
                            ContentUnavailableView.search(text: searchText)
                        }
                        LazyVGrid(columns: columns, spacing: 16){
                            ForEach(searchResults){ recipe in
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

}


#Preview {
    RecipesView()
        .environmentObject(SpeechRecognitionService())
}
