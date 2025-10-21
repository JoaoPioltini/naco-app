//
//  IngredientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation


struct Ingredients: Identifiable, Hashable,CSVLoadable{
    let id: String
    let id_recipe:String
    let name: String
    let quantity: String
    let unit: String
    let image: String
    
    init? (raw: [String]){
        id = raw[0]
        id_recipe = raw[1]
        name = raw[2]
        quantity = raw[3]
        unit = raw[4]
        image = raw[5]
    }
}


enum Unit{
    case ml
    case l
    case g
    case mg
    
}
