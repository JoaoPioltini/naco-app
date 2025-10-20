//
//  NutrientsModel.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Security: Identifiable, Hashable,CSVLoadable{
    let id: UUID = UUID()
    let dificulty: String
    let supervision: String
    
    init? (raw: [String]){
        dificulty = raw[0]
        supervision = raw[1]
    }
}
