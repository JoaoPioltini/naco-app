import Speech
import SwiftUI
import Combine


final class SpeechAnalyzer: NSObject, ObservableObject, SFSpeechRecognizerDelegate {
    private let audioEngine = AVAudioEngine()
    private var inputNode: AVAudioInputNode?
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var audioSession: AVAudioSession?

    @Published var recognizedText: String?
    @Published var isProcessing: Bool = false

    func start() {
        audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession?.setCategory(.record, mode: .measurement, options: .duckOthers)
            try audioSession?.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            print("Couldn't configure the audio session properly")
        }

        inputNode = audioEngine.inputNode

        speechRecognizer = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR"))

        recognitionRequest = SFSpeechAudioBufferRecognitionRequest()
        recognitionRequest?.shouldReportPartialResults = true

        guard
            let speechRecognizer = speechRecognizer,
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
            bufferSize: 1024,
            format: format
        ) { buffer, when in
            recognitionRequest.append(buffer)
        }

        recognitionTask = speechRecognizer.recognitionTask(with: recognitionRequest) { [weak self] result, error in
            guard let self = self else { return }

            if let result = result {
                self.recognizedText = result.bestTranscription.formattedString
                print("RECOGNIZED:", self.recognizedText ?? "nil", "| final:", result.isFinal)
            }

            if let error = error {
                print("Erro no reconhecimento:", error.localizedDescription)
                self.stop()
            }
        }

        audioEngine.prepare()

        do {
            try audioEngine.start()
            isProcessing = true
            print("isProcessing = true")
        } catch {
            print("Couldn't start audio engine!")
            stop()
        }
    }

    func stop() {
        recognitionTask?.cancel()
        audioEngine.stop()
        inputNode?.removeTap(onBus: 0)

        try? audioSession?.setActive(false)
        audioSession = nil
        inputNode = nil

        isProcessing = false
        recognizedText = nil

        recognitionRequest = nil
        recognitionTask = nil
        speechRecognizer = nil

        print("isProcessing = false")
    }
}
