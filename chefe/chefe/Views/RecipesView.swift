//
//  RecipesView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 20/10/25.
//

import SwiftUI

struct RecipesView: View {
    let columns = [
        GridItem(),
        GridItem()
    ]
    @StateObject var vm = DataViewModel()
    @State var path = NavigationPath()
    @State private var searchText = ""
    @State private var searchActive = false
    @State private var microphone: Bool = false
    @State private var audio: Bool = false
    @Environment(\.dismissSearch) var dismissSearch
    var searchResults: [Recipe]{
        
        if searchText.isEmpty{
            return vm.recipes
        }
        else{
            return vm.recipes.filter{ $0.name.localizedStandardContains(searchText)}
        }
    }
    
    var body: some View {
        
        NavigationStack{
            ZStack{
                Image("Background")
                    .opacity(0.8)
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
                            microphone.toggle()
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
                
                .searchable(text: $searchText, isPresented: $searchActive, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "pesquise")
                .navigationTitle("Receitas")
                .toolbarTitleDisplayMode(.inlineLarge)
            }
            
            .task{
                await vm.loadRecipes()
            }
        }
    }
    
}

#Preview {
    RecipesView()
}
