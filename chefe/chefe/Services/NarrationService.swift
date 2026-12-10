import AVFoundation
import Combine

@MainActor
protocol SpeechListeningControlling: AnyObject {
    func suspendForNarration()
    func resumeAfterNarration(allowed: Bool)
}

extension SpeechRecognitionService: SpeechListeningControlling { }

/// One app-owned player coordinates narration with recognition and releases it on every exit path.
@MainActor
final class NarrationService: NSObject, ObservableObject, AVAudioPlayerDelegate, AVSpeechSynthesizerDelegate {
    @Published private(set) var isPlaying = false
    @Published var errorMessage: String?
    private var player: AVAudioPlayer?
    private var ownsAudioSession = false
    private let synthesizer = AVSpeechSynthesizer()
    private var utteranceID: ObjectIdentifier?
    private let speech: any SpeechListeningControlling
    private let bundle: Bundle
    private var interruption: AnyCancellable?

    init(speech: any SpeechListeningControlling, bundle: Bundle = .main) {
        self.speech = speech
        self.bundle = bundle
        super.init()
        synthesizer.delegate = self
        interruption = NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .sink { [weak self] notification in
                let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                guard type == AVAudioSession.InterruptionType.began.rawValue else { return }
                Task { @MainActor [weak self] in self?.stop(resumeListening: false) }
            }
    }

    func play(resource: String, fallbackText: String? = nil) {
        // Do not briefly reopen the microphone between consecutive narrations.
        stop(resumeListening: false)
        errorMessage = nil
        speech.suspendForNarration()
        let url = bundle.url(forResource: resource, withExtension: "m4a")
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio)
            try session.setActive(true)
            ownsAudioSession = true
            guard let url else {
                guard let fallbackText, !fallbackText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty else {
                    errorMessage = "A leitura desta etapa não está disponível. Acompanhe as instruções na tela."
                    stop()
                    return
                }
                let utterance = AVSpeechUtterance(string: fallbackText)
                utterance.voice = AVSpeechSynthesisVoice(language: "pt-BR")
                utteranceID = ObjectIdentifier(utterance)
                isPlaying = true
                synthesizer.speak(utterance)
                return
            }
            let nextPlayer = try AVAudioPlayer(contentsOf: url)
            nextPlayer.delegate = self
            nextPlayer.prepareToPlay()
            player = nextPlayer
            guard nextPlayer.play() else {
                errorMessage = "Não foi possível iniciar a leitura desta etapa."
                stop()
                return
            }
            isPlaying = true
        } catch {
            errorMessage = "Não foi possível reproduzir a leitura desta etapa."
            stop()
        }
    }

    func stop(resumeListening: Bool = true) {
        utteranceID = nil
        synthesizer.stopSpeaking(at: .immediate)
        player?.delegate = nil
        player?.stop()
        player = nil
        isPlaying = false
        if ownsAudioSession {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            ownsAudioSession = false
        }
        speech.resumeAfterNarration(allowed: resumeListening)
    }

    nonisolated func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        let identity = ObjectIdentifier(player)
        Task { @MainActor [weak self] in
            guard let self, let current = self.player, ObjectIdentifier(current) == identity else { return }
            if !flag { self.errorMessage = "A leitura foi interrompida. Tente repetir a etapa." }
            self.stop()
        }
    }

    nonisolated func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        let identity = ObjectIdentifier(player)
        Task { @MainActor [weak self] in
            guard let self, let current = self.player, ObjectIdentifier(current) == identity else { return }
            self.errorMessage = "Não foi possível ler o áudio desta etapa."
            self.stop()
        }
    }
    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didFinish utterance: AVSpeechUtterance) {
        finishSynthesizedUtterance(ObjectIdentifier(utterance))
    }

    nonisolated func speechSynthesizer(_ synthesizer: AVSpeechSynthesizer, didCancel utterance: AVSpeechUtterance) {
        finishSynthesizedUtterance(ObjectIdentifier(utterance))
    }

    private nonisolated func finishSynthesizedUtterance(_ identity: ObjectIdentifier) {
        Task { @MainActor [weak self] in
            guard let self, self.utteranceID == identity else { return }
            self.stop()
        }
    }

}
