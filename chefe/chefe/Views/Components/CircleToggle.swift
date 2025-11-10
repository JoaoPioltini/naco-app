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
                    .foregroundStyle(.mainGreen)
                    .ignoresSafeArea(.all)
                    .frame(width: 35, height: 35)
                Image(systemName: symble)
                    .foregroundStyle(.white)
            }
        }
        else{
            ZStack{
                Circle()
                    .stroke(Color(.mainGreen), lineWidth: 1)
                    .foregroundStyle(.offWhite)
                    .ignoresSafeArea(.all)
                    .frame(width: 35, height: 35)
                    
                Image(systemName: symble)
                    .foregroundStyle(.mainGreen)
            }

        }
    }
}

#Preview {
    CircleToggle(symble: "microphone.fill",activated: true)
}
