//
//  RecipesView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 20/10/25.
//

import SwiftUI

struct RecipesView: View {
    @StateObject var vm = ViewModel()
    let columns = [
        GridItem(),
        GridItem()
    ]
    var body: some View {
        NavigationStack{
            ScrollView{
                LazyVGrid(columns: columns, spacing: 14){
                    ForEach(vm.recipes){ recipe in
//                        NavigationLink(destination: MiniGamesView()){
                           GridComponent(name: recipe.recipeImage)
                            
//                        }
                            
                        
                    }
                }
            }
            .toolbar{
                ToolbarItem(placement: .automatic){
                    Image(systemName: "magnifyingglass")
                }
                ToolbarItem(placement: .automatic){
                    Image(systemName: "slider.horizontal.3")
                    
                }
            }
            .navigationBarTitleDisplayMode(.automatic)
            .toolbarRole(.browser)
            .navigationTitle("Receitas")

        }
       
    }
}

#Preview {
    RecipesView()
}
