//
//  chefeApp.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 16/10/25.
//

import SwiftUI

@main
struct chefeApp: App {
    @StateObject private var speechAnalyser = SpeechRecognitionService()
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RecipesView()
                .environmentObject(speechAnalyser)
                .speechFeedback()
                .onChange(of: scenePhase) { _, phase in
                    if phase == .background { speechAnalyser.stop() }
                }
        }
    }
}


