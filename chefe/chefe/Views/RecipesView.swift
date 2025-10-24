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
            ScrollView{
                LazyVGrid(columns: columns, spacing: 20){
                    ForEach(searchResults){ recipe in
                        NavigationLink(destination: SpecificationView(recipe: recipe).toolbar(.hidden, for: .tabBar)){
                            GridComponent(name: recipe.recipeImage)
                               
                        }
                        
                    }
                }
                .padding(.horizontal)
            }
          
            .toolbar{
                ToolbarItem(placement: .automatic){
                    Button{
                        searchActive = true
                    }
                    label:{
                        Image(systemName: "magnifyingglass")
                        
                    }
                }
                
                ToolbarItem(placement: .automatic){
                    Image(systemName: "slider.horizontal.3")
                    
                }
            }
            
            //.toolbarRole(.browser)
            
            
        }
        .searchable(text: $searchText, isPresented: $searchActive, placement: .navigationBarDrawer(displayMode: .automatic), prompt: "pesquise")
       
       
        
        .task{
            await vm.loadRecipes()
        }
    }
    
    
}


#Preview {
    RecipesView()
}
