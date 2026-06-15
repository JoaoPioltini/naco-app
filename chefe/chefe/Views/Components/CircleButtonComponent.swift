//
//  CircleButtonComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 15/06/26.
//
import SwiftUI

struct CircleButton: View {
    let systemImage: String
    let size: CGFloat
    let isDisabled: Bool

    var body: some View {
        ZStack {
            Circle()
                .frame(maxWidth: size)
                .foregroundStyle(isDisabled ? Color.white : Color.mainGreen)

            Image(systemName: systemImage)
                .font(Font.custom("SF Pro", size: size > 60 ? 32 : 20))
                .foregroundStyle(isDisabled ? Color.black : Color.white)
        }
    }
}
