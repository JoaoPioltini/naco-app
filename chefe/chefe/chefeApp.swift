//
//  chefeApp.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 16/10/25.
//

import SwiftUI

@main
struct chefeApp: App {
    @StateObject private var speechAnalyser = SpeechAnalyzer.shared
    var body: some Scene {
        WindowGroup {
            RecipesView()
                .environmentObject(speechAnalyser)
        }
    }
}


