import SwiftUI
import Combine
import Speech


final class SpeechAnalyzer: NSObject, ObservableObject, SFSpeechRecognizerDelegate {
    static let shared = SpeechAnalyzer()
    
    private let audioEngine = AVAudioEngine()
    private var inputNode: AVAudioInputNode?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioSession: AVAudioSession?
    
    
    @Published var recognizedText: String?
    @Published var isProcessing: Bool = false
    @Published var isFinalChunk: Bool = false
    @Published var isOn: Bool = false
    
//    let timer = Timer.publish(every: 60, on: .main, in: .common).autoconnect()
    private override init(){}
    func start() {
        audioSession = AVAudioSession.sharedInstance()
        
        
        
        do {
            try audioSession?.setCategory(.playAndRecord, mode: .default, options: .defaultToSpeaker)
            try audioSession?.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Couldn't configure the audio session properly")
        }
        
        inputNode = audioEngine.inputNode
        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR"))
        
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest?.shouldReportPartialResults = true
        
        guard let speechRecognizer = speechRecognizer,
            speechRecognizer.isAvailable,
            let recognitionRequest = recognitionRequest,
            let inputNode = inputNode
        else {
            assertionFailure("Unable to start the speech recognition!")
            return
        }
        
        speechRecognizer.delegate = self
        
        let format = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(
            onBus: 0,
            bufferSize: 51200,
            format: format
        ) { buffer, when in
            recognitionRequest.append(buffer)
        }
        
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { result, error in
            if let result = result {
                self.recognizedText = result.bestTranscription.formattedString
                self.isFinalChunk = result.isFinal
                print("RECOGNIZED:", self.recognizedText ?? "nil", "| final:", result.isFinal)
            }
              
            if let error = error {
                print("Erro no reconhecimento:", error.localizedDescription)
                self.stop()
//                self.start()
            }
        }
        
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            isProcessing = true
            isOn = true
            print("isProcessing = true")
        } catch {
            print("Couldn't start audio engine!")
            stop()
        }
    }
    
    func clearRecognizedText() {
        recognizedText = nil
        isFinalChunk = false
        
        
        
    }
    func stop() {
        recognitionTask?.cancel()
        audioEngine.stop()
        inputNode?.removeTap(onBus: 0)
        
        try? audioSession?.setActive(false)
        audioSession = nil
        inputNode = nil
        
        isProcessing = false
        isOn = false
        recognizedText = nil
        isFinalChunk = false
        
        recognitionRequest = nil
        recognitionTask = nil
        speechRecognizer = nil
        
        
        print("isProcessing = false")
    }
    
    
}
