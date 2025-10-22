//
//  CircleToggle.swift
//  chefe
//
//  Created by Luigj Gu on 22/10/25.
//

import SwiftUI

struct CircleToggle: View {
    var symble: String
    var activated: Bool
    var body: some View {
        if(activated == true){
            ZStack{
                Circle()
                    .foregroundStyle(.green)
                    .ignoresSafeArea(.all)
                    .frame(width: 35, height: 35)
                Image(systemName: symble)
                    .foregroundStyle(.white)
            }
        }
        else{
            ZStack{
                Circle()
                    .stroke(Color(.green), lineWidth: 1)
                    .foregroundStyle(.white)
                    .ignoresSafeArea(.all)
                    .frame(width: 35, height: 35)
                    
                Image(systemName: symble)
                    .foregroundStyle(.green)
            }

        }
    }
}

#Preview {
    CircleToggle(symble: "microphone.fill",activated: true)
}
