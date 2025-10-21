//
//  GridComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 20/10/25.
//

import SwiftUI

struct GridComponent: View {
    @State var name: String
    @State var unStack: String?
    var body: some View {

            Image(name)
                .resizable()
                .frame(width: 160, height: 138)
                .clipShape(RoundedRectangle(
                    cornerRadius: 16)
                )
        
            
    }
}

#Preview {
    GridComponent(name: "suco de uva")
}
