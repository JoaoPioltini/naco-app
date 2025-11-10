//
//  ProgressBar.swift
//  chefe
//
//  Created by Luigj Gu on 22/10/25.
//

import Foundation
import SwiftUI

struct GaugeProgressStyle: ProgressViewStyle {
    var strokeColor = Color.black
    var strokeWidth = 2.0
    var cor = LinearGradient(
        stops: [
        Gradient.Stop(color: Color(red: 0.06, green: 0.3, blue: 0.16), location: 0.00),
        Gradient.Stop(color: Color(red: 0.35, green: 0.67, blue: 0.49), location: 1.00),
        ],
        startPoint: UnitPoint(x: 0, y: 0.5),
        endPoint: UnitPoint(x: 1, y: 0.5)
        )
    func makeBody(configuration: Configuration) -> some View {
        return ZStack(alignment: .leading) {
            RoundedRectangle(cornerRadius: 30)
                .stroke(strokeColor, style: StrokeStyle(lineWidth: strokeWidth, lineCap: .square))
                .frame(width: 300, height: 10)
            
            RoundedRectangle(cornerRadius: 30)
                .foregroundStyle(cor)
                
                .frame(width: 300 * CGFloat(configuration.fractionCompleted ?? 0.0), height: 10)
        }
    }
}
