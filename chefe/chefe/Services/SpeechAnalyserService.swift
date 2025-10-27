import Speech
import SwiftUI
import Combine


///This class is responsible for configuring, starting and ending the
final class SpeechAnalyzer: NSObject, ObservableObject, SFSpeechRecognizerDelegate {
    private let audioEngine = AVAudioEngine()
    private var inputNode: AVAudioInputNode?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioSession: AVAudioSession?
    
    @Published var recognizedText: String?
    @Published var isProcessing: Bool = false
    
    /// **Audio configuration**
    ///
    /// The function define the type of audio that's gonna be captured and notify other audio apps on the deactivation
    /// ```swift
    /// try audioSession?.setCategory(.record, mode: .measurement, options: .duckOthers)
    ///try audioSession?.setActive(true, options: .notifyOthersOnDeactivation)
    ///```
    ///
    ///  The audio input is configurated and if the support device recognition is available the audio record is started in the language specified
    ///```swift
    ///inputNode = audioEngine.inputNode
    ///self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR"))
    ///```
    ///all captured audio is read into a buffer and then saved in a variable, during this process, some success checks are made to ensure that the audio is working
    ///```swift
    ///let recordingFormat = inputNode.outputFormat(forBus: 0)
    ///    inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { (buffer: AVAudioPCMBuffer, when: AVAudioTime) in
    ///       recognitionRequest.append(buffer)
    ///    }
    ///
    ///  recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
    ///        self?.recognizedText = result?.bestTranscription.formattedString
    ///
    ///        guard error != nil || result?.isFinal == true else { return }
    ///        self?.stop()
    ///    }
    func start() {
        
        audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession?.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession?.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Couldn't configure the audio session properly")
        }
        
        inputNode = audioEngine.inputNode
        
        speechRecognizer = SFSpeechRecognizer()
        print("Supports on device recognition: \(speechRecognizer?.supportsOnDeviceRecognition == true ? "✅" : "🔴")")
        
        // Force specified locale
        self.speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR"))
        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        
        // Disable partial results
        // recognitionRequest?.shouldReportPartialResults = false
        
        // Enable on-device recognition
        // recognitionRequest?.requiresOnDeviceRecognition = true
        
        guard let speechRecognizer = speechRecognizer,
              speechRecognizer.isAvailable,
              let recognitionRequest = recognitionRequest,
              let inputNode = inputNode
        else {
            assertionFailure("Unable to start the speech recognition!")
            return
        }
        
        speechRecognizer.delegate = self
        
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { (buffer: AVAudioPCMBuffer, when: AVAudioTime) in
            recognitionRequest.append(buffer)
        }
        
        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            self?.recognizedText = result?.bestTranscription.formattedString
            
            guard error != nil || result?.isFinal == true else { return }
            self?.stop()
        }
        audioEngine.prepare()
        
        do {
            try audioEngine.start()
            isProcessing = true
        } catch {
            print("Coudn't start audio engine!")
            stop()
        }
    }
    
    ///The function for the audio pickup, resetting the variables to values
    ///```swift
    ///recognitionTask?.cancel()
    ///audioEngine.stop()
    ///try? audioSession?.setActive(false)
    ///    audioSession = nil
    ///    inputNode = nil
    ///    isProcessing = false
    ///    recognitionRequest = nil
    ///    recognitionTask = nil
    ///    speechRecognizer = nil
    func stop() {
        recognitionTask?.cancel()
        
        audioEngine.stop()
        
        inputNode?.removeTap(onBus: 0)
        try? audioSession?.setActive(false)
        audioSession = nil
        inputNode = nil
        
        isProcessing = false
        
        recognitionRequest = nil
        recognitionTask = nil
        speechRecognizer = nil
    }
    
    ///The function verify if the speech recognizer is available
    public func speechRecognizer(_ speechRecognizer: SFSpeechRecognizer, availabilityDidChange available: Bool) {
        if available {
            print("✅ Available")
        } else {
            print("🔴 Unavailable")
            recognizedText = "Text recognition unavailable. Sorry!"
            stop()
        }
    }
    
    func TaskPeriodic() async{
        try? await Task.sleep(for: .seconds(2))
        
    }
}


