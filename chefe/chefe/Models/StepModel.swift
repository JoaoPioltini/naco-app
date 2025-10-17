//
//  StepM.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 17/10/25.
//

import Foundation

struct Step{
    private let id: UUID
    let ordem: Int
    let desc: String
    let image: String
    let textVoice: String
    let voiceOver: Bool
    let speech: Bool
}
