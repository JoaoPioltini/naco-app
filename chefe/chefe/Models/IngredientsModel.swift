//
//  IngredientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation


struct Ingredients: Identifiable, Hashable,CSVLoadable{
    let id: String
    let name: String
    let quantity: String
    let unit: String
    let image: String
    
    init? (raw: [String]){
        id = raw[0]
        name = raw[1]
        quantity = raw[2]
        unit = raw[3]
        image = raw[4]
    }
}


enum Unit{
    case ml
    case l
    case g
    case mg
    
}
