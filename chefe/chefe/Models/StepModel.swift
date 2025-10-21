//
//  StepM.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Step: Identifiable, Hashable,CSVLoadable{
    let id: String
    let id_recipe:String
    let order: String
    let desc: String
    let video: String
    let textVoice: String
    let voiceOver: String
    let speech: String
    
    init? (raw: [String]){
        id = raw[0]
        id_recipe = raw[1]
        order = raw[2]
        desc = raw[3]
        video = raw[4]
        textVoice = raw[5]
        voiceOver = raw[6]
        speech = raw[7]
    }
}
