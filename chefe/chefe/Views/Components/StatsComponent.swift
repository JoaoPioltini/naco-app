//
//  TimeToPrepare.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 21/10/25.
//

import SwiftUI

struct StatsComponent: View {
//    @StateObject var vm = ViewModel()
    var body: some View {
        
        HStack(spacing: 20){
            ZStack{
                RoundedRectangle(cornerRadius: 15)
                    .foregroundStyle(Color.green)
                    .frame(width: 172, height: 104)
                VStack(spacing: 20){
                    Text("Tempo de preparo")
                        .foregroundStyle(Color.white)
                        .font(.subheadline)
                        .bold()
                    
                    HStack{
                        Image(systemName: "clock")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .bold()
                        Text("5 min")
                            .foregroundStyle(Color.white)
                            .font(.title3)
                            .bold()
                    }
                }
            }
            ZStack{
                RoundedRectangle(cornerRadius: 15)
                    .foregroundStyle(Color.green)
                    .frame(width: 172, height: 104)
                VStack(spacing: 20){
                    Text("Dificuldade:")
                        .foregroundStyle(Color.white)
                        .font(.subheadline)
                        .bold()
                Image(systemName: "flame.fill")
                    .foregroundStyle(Color.white)
                }
            }
        }
        
    }
}

#Preview {
    StatsComponent()
}
