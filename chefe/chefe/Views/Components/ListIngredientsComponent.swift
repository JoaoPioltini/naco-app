//
//  ListIngredientsComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI

struct mocklist: Hashable{
    var name: String
    var systemImage: String
}

struct ListIngredientsComponent: View {
    @StateObject var vm = DataViewModel()
    var body: some View {
            ZStack{
                Rectangle()
                    .foregroundColor(.clear)
                    .background(.white)
                    .cornerRadius(15)
                    .overlay(
                        RoundedRectangle(cornerRadius: 15)
                            .inset(by: 0.5)
                            .stroke(Color(red: 0.1, green: 0.34, blue: 0.2), lineWidth: 1)
                    )
                    
                VStack{
                    Text("Ingredientes")
                    Rectangle()
                        .stroke(style: StrokeStyle(lineWidth: 1, dash: [2, 2]))
                    let allIngredients = vm.recipes.flatMap{ $0.ingredients}
                    ForEach(Array(allIngredients.enumerated()), id: \.offset){ index, ingredient in
                        Text("aa\(ingredient.name)aa")
                            .foregroundStyle(Color.black)
                        
                        
                        
                    }
                }
            }
        
//            .border(.red)
        
    }
}

#Preview {
    ListIngredientsComponent()
    
}
