//
//  CircleToggle.swift
//  chefe
//
//  Created by Luigj Gu on 22/10/25.
//

import SwiftUI
import Combine

struct MicrofoneToggle: View {
    private enum Constans {
        static let recognizeButtonSide: CGFloat = 100
    }
    @ObservedObject private var speechAnalyzer = SpeechAnalyzer()
    @State var microphone: Bool = false
    @Binding var stepCount: Int
    let timer = Timer.publish(every: 3, on: .main, in: .common).autoconnect()
    var body: some View {
        VStack{
            //            Text(speechAnalyzer.recognizedText ?? "Tap to begin")
            //                .padding()
            
            Button{
                microphone.toggle()
                if(microphone == true){
                    toggleSpeechRecognition()
                }
            }
            label:{
                if(microphone == true){
                    ZStack{
                        Circle()
                            .foregroundStyle(.green)
                            .ignoresSafeArea(.all)
                            .frame(width: 35, height: 35)
                        Image(systemName: "microphone.fill")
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
                        
                        Image(systemName: "microphone.slash")
                            .foregroundStyle(.green)
                    }
                }
            }
        }
        .onReceive(timer){ _ in
            if microphone && speechAnalyzer.isProcessing{
                NextStep()
            }
            
        }
        
        
        .onChange(of: stepCount){ i in
            Task{
                await NextStep()
            }
            
        }
    }
    
    var wordsNext: [String] = ["Próximo", "Próxima"]
    private func NextStep()  {
        guard let speech = speechAnalyzer.recognizedText else{
            return
        }
        let speechDetector = wordsNext.contains{ word in
            speech.lowercased().contains(word)
        }
        if speechDetector{
            stepCount+=1
        }
    }
}

private extension MicrofoneToggle {
    func toggleSpeechRecognition() {
        if speechAnalyzer.isProcessing {
            speechAnalyzer.stop()
        } else {
            speechAnalyzer.start()
        }
    }
}

#Preview {
    MicrofoneToggle(microphone: false, stepCount: .constant(1))
}
