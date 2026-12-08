//
//  IngredientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation


struct Ingredients: Hashable, Codable, Sendable{
    let name: String
    let quantity: String
    let unit: String
    let image: String
    
   
}


enum Unit{
    case ml
    case l
    case g
    case mg
    
}
