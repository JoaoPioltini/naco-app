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
    
  
    var body: some View {
        NavigationStack{
            ScrollView{
                LazyVGrid(columns: columns){
                    ForEach(vm.recipes){ recipe in
                        NavigationLink(destination: SpecificationView(recipe: recipe)){
                            GridComponent(name: recipe.recipeImage)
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
            
        }
       
        
        .task{
            await vm.loadRecipes()
        }
    }
    
    
}


#Preview {
    RecipesView()
}
