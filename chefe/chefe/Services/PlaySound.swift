import AVFoundation


var audioPlayer: AVAudioPlayer?

func playSound(sound: String){
    
    if let url = Bundle.main.url(forResource: sound, withExtension: "mp3"){
        do{
            audioPlayer = try AVAudioPlayer(contentsOf: url)
            audioPlayer!.play()
        } catch{
            print("ERRO")
        }
    }
    else{
        print("audio nao existe")
    }
}


