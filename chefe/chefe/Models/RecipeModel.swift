//
//  ReceitaModels.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Recipe: Identifiable, Hashable,CSVLoadable{
    let id: UUID = UUID()
    let name: String
    let time: String
    let recipeImage: String
    let security: String
    let tool: String
    let nutrients: String
//    let ingredients: [Ingredients]
//    let step: [Step]
    init? (raw: [String]){
        name = raw[0]
        time = raw[1]
        recipeImage = raw[2]
        security = raw[3]
        tool = raw[4]
        nutrients = raw[5]
    }
}
enum Nutrients{
    case vitaminaA
    case vitaminaB
    case vitaminaC
    case vitaminaD
    case vitaminaE
    case vitaminaK
}

enum Tool{
    case knife
    case fork
    case blender
    case oven
}





