//
//  testeView.swift
//  chefe
//
//  Created by Luigj Gu on 21/10/25.
//

import SwiftUI

struct StepView: View {
    //@StateObject var vm = ViewModel()
    //@Binding var mudar_telas: String?
    var step_image = "suco de uva"
    var recipe_name = "suco de uva"
    var texto = "isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,isso é um texto,"
    @State var step_max = 43
    @State var step_now = 1
    @State var alert: Bool = false
    @State var audio: Bool = true
    @State var microphone: Bool = true
    var body: some View {
        NavigationStack{
            //ScrollView{
            VStack{
                RoundedRectangle(cornerRadius: 0)
                    .frame(height: 8)
                Image(step_image)
                    .resizable()
                    .frame(width: 362,height: 345)
                    .clipShape(RoundedRectangle(cornerRadius: 30))
                ProgressView(value: Double(step_now), total: Double(step_max))
                    .progressViewStyle(GaugeProgressStyle())
                ZStack{
                    RoundedRectangle(cornerRadius: 15)
                        .stroke(Color(.green), lineWidth: 1)
                        .foregroundStyle(.clear)
                        .frame(width: 360, height: 150)
                    Text("\(texto)")
                        .font(Font.custom("SF Pro", size: 17))
                        .frame(width: 264)
                        .multilineTextAlignment(.center)
                }
                HStack{
                    Button{
                        if(step_now > 0){
                            step_now -= 1
                        }
                    }
                    label:{
                        ZStack{
                            Circle()
                                .frame(width: 46)
                            Image(systemName: "arrow.left")
                                .foregroundStyle(.white)
                        }
                    }
                    ZStack{
                        Circle()
                            .frame(width: 86)
                        Image(systemName: "arrow.trianglehead.counterclockwise")
                            .foregroundStyle(.white)
                    }
                    
                    Button{
                        if(step_now < step_max){
                            step_now += 1
                        }
                    }
                    label:{
                        ZStack{
                            Circle()
                                .frame(width: 46)
                            Image(systemName: "arrow.right")
                                .foregroundStyle(.white)
                        }
                    }
                }
                Text("\(step_now)/\(step_max)")
                
                Button("Desistir") {
                    alert.toggle()
                }
                .buttonStyle(.glassProminent)
                .alert("Gostaria de desistir da receita?", isPresented: $alert) {
                    Button("desistir realmente", role: .destructive) {
                        //mudar_telas = nil
                    }
                    Button("continuar", role: .cancel) {
                        
                    }
                }
            }
            
            //}
            .toolbar{
                ToolbarItem(placement: .automatic){
                    Button{
                        audio.toggle()
                    }
                    label:{
                        if(audio == true){
                            CircleToggle(symble: "speaker.wave.2",activated: audio)
                        }
                        else{
                                CircleToggle(symble: "speaker.slash.fill",activated: audio)
                        }
                    }
                }
                ToolbarItem(placement: .automatic){
                    Button{
                        microphone.toggle()
                    }
                    label:{
                        if(microphone == true){
                            CircleToggle(symble: "microphone.fill", activated: microphone)
                        }
                        else{
                            CircleToggle(symble: "microphone.slash.fill",activated: microphone)
                        }
                    }
                }
            }
            .navigationBarTitleDisplayMode(.automatic)
            .navigationTitle("\(recipe_name)")
        }
    }
}

#Preview {
    StepView()
}
