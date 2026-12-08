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
final class NarrationService: NSObject, ObservableObject, AVAudioPlayerDelegate {
    @Published private(set) var isPlaying = false
    @Published var errorMessage: String?
    private var player: AVAudioPlayer?
    private let speech: any SpeechListeningControlling
    private let bundle: Bundle
    private var interruption: AnyCancellable?

    init(speech: any SpeechListeningControlling, bundle: Bundle = .main) {
        self.speech = speech
        self.bundle = bundle
        super.init()
        interruption = NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .sink { [weak self] notification in
                let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                guard type == AVAudioSession.InterruptionType.began.rawValue else { return }
                Task { @MainActor [weak self] in self?.stop(resumeListening: false) }
            }
    }

    func play(resource: String) {
        // Do not briefly reopen the microphone between consecutive narrations.
        stop(resumeListening: false)
        errorMessage = nil
        speech.suspendForNarration()
        guard let url = bundle.url(forResource: resource, withExtension: "m4a") else {
            errorMessage = "A leitura desta etapa não está disponível. Você pode acompanhar as instruções na tela."
            speech.resumeAfterNarration(allowed: true)
            return
        }
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playback, mode: .spokenAudio)
            try session.setActive(true)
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
        player?.delegate = nil
        player?.stop()
        player = nil
        isPlaying = false
        try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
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
}
