//
//  IngredientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation


struct Ingredients{
    let id: UUID
    let quantity: Float
    let unit: [Unit]
    let image: String
}


enum Unit{
    case ml
    case l
    case g
    case mg
    
}
