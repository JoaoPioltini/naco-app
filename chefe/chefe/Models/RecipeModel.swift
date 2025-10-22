//
//  ReceitaModels.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Recipe: Identifiable, Hashable, Codable{
    let id: Int
    let name: String
    let time: String
    let recipeImage: String
    let security: [Security]
    let tool: [String]
    let nutrients: [String]
    let ingredients: [Ingredients]
    let steps: [Steps]
  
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





