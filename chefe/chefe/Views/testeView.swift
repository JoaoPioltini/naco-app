//
//  testeView.swift
//  chefe
//
//  Created by Luigj Gu on 21/10/25.
//

import SwiftUI

struct testeView: View {
    @Binding var mudar_telas: String?
    var body: some View {
        Button{
            mudar_telas = nil
        }
        label:{
            Text("clean")
        }
    }
}

