import SwiftUI
import Foundation
import Combine

struct MicrofoneToggle: View {
    @EnvironmentObject var speechAnalyzer: SpeechAnalyzer
    @Binding var microphone: Bool
 
    var body: some View {
        VStack {
            Button {
                if speechAnalyzer.isOn {
                    speechAnalyzer.stop()
                    print("microfone desligado")
                } else {
                    speechAnalyzer.start()
                }
                
            } label: {
                HStack{
                    Image(systemName: speechAnalyzer.isOn ? "microphone.fill": "microphone.slash.fill" )
                    Text(speechAnalyzer.isOn ? "Microfone ligado" : "Microfone desligado")
                }
            }
        }

    }
    
}

