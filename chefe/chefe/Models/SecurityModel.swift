//
//  NutrientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Security: Identifiable, Hashable,CSVLoadable{
    let id: String
    let dificulty: String
    let supervision: String
    
    init? (raw: [String]){
        id = raw[0]
        dificulty = raw[1]
        supervision = raw[2]
    }
}
