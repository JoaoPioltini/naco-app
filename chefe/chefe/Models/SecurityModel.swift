//
//  NutrientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Security: Identifiable, Hashable,CSVLoadable{
    let id: String
    let id_recipe:String
    let dificulty: String
    let supervision: String
    
    init? (raw: [String]){
        id = raw[0]
        id_recipe = raw[1]
        dificulty = raw[2]
        supervision = raw[3]
    }
}
