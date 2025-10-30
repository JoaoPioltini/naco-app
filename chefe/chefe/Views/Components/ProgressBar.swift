//
//  ProgressBar.swift
//  chefe
//
//  Created by Luigj Gu on 22/10/25.
//

import Foundation
import SwiftUI

struct GaugeProgressStyle: ProgressViewStyle {
    var strokeColor = Color.mainGreen
    var strokeWidth = 1.0
    var cor = Color.mainGreen
    func makeBody(configuration: Configuration) -> some View {
        return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 30)
                .stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .square))
                .frame(width: 345, height: 11)
            
            RoundedRectangle(cornerRadius: 30)
                .foregroundStyle(cor)
                
                .frame(width: 345 * CGFloat(configuration.fractionCompleted ?? 0.0), height: 11)
        }
    }
}
