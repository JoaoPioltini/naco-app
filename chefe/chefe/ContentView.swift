//
//  ContentView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 16/10/25.
//

import SwiftUI
import Foundation

struct ContentView: View {
    @StateObject var vm = ViewModel()
    var body: some View {
        VStack {
            Image(systemName: "globe")
                .imageScale(.large)
                .foregroundStyle(.tint)
            ForEach(vm.recipes) { i in
                Text("\(i.id)")
            }
        }
        
        .padding()
    }
    
}

#Preview {
    ContentView()
}
