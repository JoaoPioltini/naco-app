////
////  HeaderComponent.swift
////  chefe
////
////  Created by João Pedro Pioltini de Oliveira on 03/11/25.
////
//
//import SwiftUI
//import Combine
//
//struct HeaderComponent: View{
//    @Binding var microphone: Bool
//    @Binding var audio: Bool
//    @StateObject var vm = DataViewModel()
//    @StateObject private var speechAnalyzer = SpeechAnalyzer()
//    let timer = Timer.publish(every: 1, on: .main, in: .common).autoconnect()
//    @State var count: Int = 0
//    
//    var body: some View{
//        HStack{
//            Text("Receitas")
//                .font(Font.custom("SF Pro", size: 34))
//                .foregroundStyle(.mainGreen)
//                .padding(.horizontal)
//            Spacer()
//            Menu("",systemImage: "ellipsis"){
//                Button{
//                    microphone.toggle()
//                    if microphone{
//                        speechAnalyzer.start()
//                        speechAnalyzer.clearRecognizedText()
//                    }
//                    else{
//                        speechAnalyzer.stop()
//                    }
//                }
//                label:{
//                    if(microphone == true){
//                        
//                        Image(systemName: "microphone.fill")
//                        Text("Controle por voz")
//                    }
//                    else{
//                        Image(systemName: "microphone.slash.fill")
//                        Text("Controle por voz")
//                    }
//                }
//                Button(){
//                    audio.toggle()
//                }
//                label:{
//                    if(audio == true){
//                        Image(systemName: "speaker.wave.2.fill")
//                        Text("Leitura Assistida")
//                    }
//                    else{
//                        HStack{
//                            Image(systemName: "speaker.slash.fill")
//                            Text("Leitura Assistida")
//                        }
//                    }
//                    
//                }
//            }
//            .menuStyle(.borderlessButton)
//            .font(Font.custom("SF Pro", size: 22))
//            .foregroundStyle(Color.mainGreen)
//            .padding(.trailing, 19)
//        }
//        .onReceive(timer){ _ in
////            speech()
//        }
//        .task{
//            await vm.loadRecipes()
//        }
//        
//    }
//}
//
//
//
//#Preview {
//    HeaderComponent(microphone: .constant(false), audio: .constant(false), vm: DataViewModel(), count: 1)
//}
