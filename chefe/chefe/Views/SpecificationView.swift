//
//  SpecificationView.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI

struct SpecificationView: View {
    @StateObject var vm = ViewModel()
    var img: String = "suco de uva"
    var body: some View {
        VStack{
            Image(img)
                .resizable()
                .frame(maxWidth: .infinity, maxHeight: 250)
            
            Text("Nome da receita")
            Rectangle()
                .frame(height: 2)
                .foregroundStyle(Color.green)
          
            StatsComponent()
            
               
            
            
        }
    }
}

#Preview {
    SpecificationView()
}
