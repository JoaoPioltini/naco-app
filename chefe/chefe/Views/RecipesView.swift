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
    @State var changeScreen: String?
    @State var recipe: Recipe?
    var body: some View {
        NavigationStack{
            ScrollView{
                LazyVGrid(columns: columns){
                    ForEach(vm.recipes){ r in
                        Button{
                            recipe = r
                            changeScreen = ""
                        }
                        
                        label: {
                            GridComponent(name: r.recipeImage)
                        }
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
            .toolbarRole(.browser)
            .navigationDestination(item: $changeScreen){ _ in
                SpecificationView(recipe: recipe!, changeScreen: $changeScreen)
            }
        }
       
        
        .task{
            await vm.loadRecipes()
        }
    }
    
    
}


#Preview {
    RecipesView(changeScreen: "", recipe: Recipe(id: 1, name: "", time: "", recipeImage: "", security: [], tool: [], nutrients: [], ingredients: [], steps: []))
}
