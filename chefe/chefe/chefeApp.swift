//
//  chefeApp.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 16/10/25.
//

import SwiftUI

@main
struct chefeApp: App {
    @StateObject private var speechAnalyser: SpeechRecognitionService
    @StateObject private var narration: NarrationService

    init() {
        let speech = SpeechRecognitionService()
        _speechAnalyser = StateObject(wrappedValue: speech)
        _narration = StateObject(wrappedValue: NarrationService(speech: speech))
    }
    @Environment(\.scenePhase) private var scenePhase

    var body: some Scene {
        WindowGroup {
            RecipesView()
                .speechFeedback()
                .environmentObject(speechAnalyser)
                .environmentObject(narration)
                .onChange(of: scenePhase) { _, phase in
                    if phase == .background {
                        speechAnalyser.stop()
                        narration.stop(resumeListening: false)
                    }
                }
        }
    }
}


