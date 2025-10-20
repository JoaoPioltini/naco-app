//
//  StepM.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Step: Identifiable, Hashable,CSVLoadable{
    let id: UUID = UUID()
    let order: String
    let desc: String
    let video: String
    let textVoice: String
    let voiceOver: String
    let speech: String
    
    init? (raw: [String]){
        order = raw[0]
        desc = raw[1]
        video = raw[2]
        textVoice = raw[3]
        voiceOver = raw[4]
        speech = raw[0]
    }
}
