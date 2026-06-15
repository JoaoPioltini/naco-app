//
//  StepViewHeader.swift
//  chefe
//
//  Created by João Pedro Pioltini de Oliveira on 15/06/26.
//
import SwiftUI

struct StepHeaderView: View {
    let recipeName: String
    @Binding var audio: Bool
    @Binding var microphone: Bool
    let onClose: () -> Void

    var body: some View {
        HStack(spacing: .zero) {
            Button(action: onClose) {
                Image(systemName: "x.circle")
                    .font(Font.custom("SF Pro", size: 38))
                    .foregroundStyle(.mainGreen)
            }
            .padding(.leading, 16)

            Spacer()

            Text(recipeName)
                .font(Font.custom("SF Pro", size: 28))
                .foregroundStyle(.mainGreen)
                .lineLimit(1)
                .minimumScaleFactor(0.7)

            Spacer()

            Menu("", systemImage: "ellipsis") {
                MicrofoneToggle(microphone: $microphone)

                Button {
                    audio.toggle()
                } label: {
                    Label(
                        audio ? "Leitura ligada" : "Leitura desligada",
                        systemImage: audio ? "speaker.wave.2.fill" : "speaker.slash.fill"
                    )
                }
            }
            .menuStyle(.borderlessButton)
            .font(Font.custom("SF Pro", size: 22))
            .foregroundStyle(Color.mainGreen)
            .padding(.trailing, 19)
        }
    }
}
