//
//  ContentView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 16/10/25.
//

import SwiftUI
import Foundation

struct ContentView: View {
    var magi = Recipe.loadCSV(from: "Receita-Tabela")
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            Text("Hello, world!")
        }
        .padding()
    }
}

#Preview {
    ContentView()
}
