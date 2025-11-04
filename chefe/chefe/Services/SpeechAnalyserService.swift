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
    private var lastCount: Int = 0
    var deltaText = PassthroughSubject<String, Never>()
    
    private override init(){}
    
    func start() {
        lastCount = 0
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
            var inputNode = inputNode
        else {
            assertionFailure("Unable to start the speech recognition!")
            return
            return
        }
        
        speechRecognizer.delegate = self
        
        inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)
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
                
                DispatchQueue.main.async{
                    if let recognized = self.recognizedText{
                        if recognized.count>self.lastCount{
                            let delta = recognized.suffix(recognized.count - self.lastCount)
                            self.lastCount = recognized.count
                            
                            let cleaned = self.normalize(String(delta))
                            self.deltaText.send(cleaned)
                            
                        }
                        if result.isFinal{
                            self.lastCount = 0
                        }
                    }
                }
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
    
    func normalize(_ s: String) -> String {
        let noMarks = s.folding(options: [.diacriticInsensitive, .caseInsensitive], locale: .current)
        let mapped = noMarks
            .replacingOccurrences(of: "ç", with: "c")
            .replacingOccurrences(of: "ñ", with: "n")
        let onlyAZ09 = mapped.lowercased()
            .replacingOccurrences(of: "[^a-z0-9]+", with: " ", options: .regularExpression)
            .trimmingCharacters(in: .whitespacesAndNewlines)
        return onlyAZ09.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
    }
}
