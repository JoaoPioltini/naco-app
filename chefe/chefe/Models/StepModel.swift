//
//  StepM.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Step: Identifiable, Hashable,CSVLoadable{
    let id: String
    let order: String
    let desc: String
    let video: String
    let textVoice: String
    let voiceOver: String
    let speech: String
    
    init? (raw: [String]){
        id = raw[0]
        order = raw[1]
        desc = raw[2]
        video = raw[3]
        textVoice = raw[4]
        voiceOver = raw[5]
        speech = raw[6]
    }
}
