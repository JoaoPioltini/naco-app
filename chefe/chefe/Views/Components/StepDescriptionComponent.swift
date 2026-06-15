//
//  StepDescriptionComponent.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 15/06/26.
//

import SwiftUI

struct StepDescriptionComponent: View {
    let description: String
    let horizontalSizeClass: UserInterfaceSizeClass?

    var body: some View {
        Group {
            if horizontalSizeClass == .regular {
                ZStack(alignment: .center) {
                    Image("chef")
                        .resizable()
                        .scaledToFit()
                        .frame(maxWidth: 480)

                    Text(description)
                        .font(.system(.title3, design: .rounded))
                        .multilineTextAlignment(.center)
                        .padding(.vertical, 14)
                        .padding(.horizontal, 16)
                        .frame(maxWidth: 520)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding(.horizontal)
            } else {
                ZStack {
                    Image("chef")
                        .resizable()
                        .scaledToFit()
                        .frame(maxHeight: 240)
                        .padding(.trailing)

                    Text(description)
                        .font(.system(.body, design: .rounded))
                        .multilineTextAlignment(.center)
                        .padding(.bottom, 15)
                        .padding(.leading, 90)
                        .frame(maxWidth: 230)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
        }
        .padding(.top, 6)
    }
}
