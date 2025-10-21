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
    @State var mudar_telas: String?
    var body: some View {
        NavigationStack{
            ScrollView{
                LazyVGrid(columns: columns, spacing: 14){
                    ForEach(vm.recipes){ recipe in
                        Button{
                            mudar_telas = "oi"
                        }
                        label:{
                            Text("recipe")
                        }
                        ForEach(vm.FilterIngredients(id: recipe.id)){ ingrediente in
                            Text("\(ingrediente.name)")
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
            .navigationBarTitleDisplayMode(.automatic)
            .toolbarRole(.browser)
            .navigationTitle("Receitas")
            .navigationDestination(item: $mudar_telas){ ficha in
                testeView(mudar_telas: $mudar_telas)
            }
        }
       
    }
}

#Preview {
    RecipesView()
}
