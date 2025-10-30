//
//  TimeToPrepare.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI

struct StatsComponent: View {
    @Binding var recipe: Recipe
    
    var body: some View {
        
        HStack(spacing: 20){
            ZStack{
                RoundedRectangle(cornerRadius: 15)
                    .foregroundStyle(.mainGreen)
                    .frame(width: 172, height: 104)
                VStack(spacing: 20){
                    Text("Tempo de preparo")
                        .foregroundStyle(Color.white)
                        .font(.subheadline)
                        .bold()
                    
                    HStack{
                        Image(systemName: "stopwatch")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .bold()
                        Text(recipe.time)
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .bold()
                    }
                }
            }
            ZStack{
                RoundedRectangle(cornerRadius: 15)
                    .foregroundStyle(.mainGreen)
                    .frame(width: 172, height: 104)
                VStack(spacing: 20){
                    Text("Dificuldade:")
                        .foregroundStyle(Color.white)
                        .font(.subheadline)
                        .bold()
                    HStack{
                        let securityDificulty = recipe.security.compactMap{ $0.dificulty}
                        if !securityDificulty.isEmpty{
                            //                        let quantity = securityDificulty[0]
                            ForEach(0..<5, id: \.self){ i in
                                //                            let _ = print("\(i) < \(quantity)")
                                if(i < securityDificulty[0]){
                                    
                                    Image(systemName: "flame.fill")
                                        .foregroundStyle(Color.white)
                                }
                                else{
                                    Image(systemName: "flame")
                                        .foregroundStyle(Color.white)
                                }
                            }
                        }
                    }
                }
            }
        }
        
    }
}

#Preview {
    let Ingredients = [Ingredients(name: "Cenoura", quantity: "1", unit: "", image: "carrot.fill")]
    let security: [Security] = [Security(dificulty: 3, supervision: false)]
    StatsComponent(recipe: .constant(Recipe(id: 1, name: "Cenoura", time: "5 min", recipeImage: "", security: security, tool: [Tool(name: "microondas", image: "microwave")], nutrients: [], ingredients: Ingredients, steps: [])))
}
