import AVFoundation


var audioPlayer: AVAudioPlayer?
func playSound(sound: String){
    
    let url = Bundle.main.url(forResource: sound, withExtension: "mp3")
    print(url)
        do{
            audioPlayer = try! AVAudioPlayer(contentsOf: url!)
            audioPlayer!.play()
        } catch{
            print("ERRO")
    }
}

