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
    @State var ingredients: [mocklist] =
    [mocklist(name: "Cenoura", systemImage: "figure.walk"),
     mocklist(name: "Cenoura", systemImage: "figure.walk"),
     mocklist(name: "Cenoura", systemImage: "figure.walk"),
     mocklist(name: "Cenoura", systemImage: "figure.walk")]
    
    var body: some View {
        
        VStack{
            UnevenRoundedRectangle(cornerRadii: .init(topLeading: 15.0, topTrailing: 15.0), style: .continuous)
                .frame(width: 400, height: 30)
              
            List(ingredients, id: \.self){ ingredient in
                HStack(spacing: 30){
                    Image(systemName: ingredient.systemImage)
                        .font(.largeTitle)
                    Text(ingredient.name)
                        .font(.largeTitle)
                }
                .padding()
                
            }
        }
        
    }
}

#Preview {
    ListIngredientsComponent()
}
