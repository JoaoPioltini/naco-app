//
//  ReceitaModels.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Recipe: Identifiable, Hashable,CSVLoadable{
    let id: String 
    let name: String
    let time: String
    let recipeImage: String
    let security: String
    let tool: String
    let nutrients: String
//    let ingredients: [Ingredients]
//    let step: [Step]
    init? (raw: [String]){
        id = raw[0]
        name = raw[1]
        time = raw[2]
        recipeImage = raw[3]
        security = raw[4]
        tool = raw[5]
        nutrients = raw[6]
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





