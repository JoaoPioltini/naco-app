//
//  IngredientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation


struct Ingredients: Identifiable, Hashable,CSVLoadable{
    let id: UUID = UUID()
    let quantity: String
    let unit: String
    let image: String
    
    init? (raw: [String]){
        quantity = raw[0]
        unit = raw[1]
        image = raw[2]
    }
}


enum Unit{
    case ml
    case l
    case g
    case mg
    
}
