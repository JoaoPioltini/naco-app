import AVFoundation
import Combine
import Speech

/// Owns the legacy Speech API session. All UI state and lifecycle changes are serialized.
@MainActor
final class SpeechRecognitionService: ObservableObject {

    enum State: Equatable {
        case idle, requestingPermission, listening, interrupted, pausedForNarration
        case failed(String)
    }

    @Published private(set) var state: State = .idle
    @Published private(set) var recognizedText: String?
    @Published private(set) var isFinalChunk = false
    @Published var errorMessage: String?

    var isProcessing: Bool { state == .listening }
    var isOn: Bool { wantsListening }
    let utterances = PassthroughSubject<String, Never>()

    private let audioEngine = AVAudioEngine()
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?
    private var permissionTask: Task<Void, Never>?
    private var restartTask: Task<Void, Never>?
    private var rotationTask: Task<Void, Never>?
    private var observations = Set<AnyCancellable>()
    private var sessionID = UUID()
    private var hasTap = false
    private var ownsAudioSession = false
    private var wantsListening = false
    private var narrationIsPlaying = false
    private var utteranceTask: Task<Void, Never>?
    private var recoveryAttempts = 0

    init() {
        NotificationCenter.default.publisher(for: AVAudioSession.interruptionNotification)
            .sink { [weak self] notification in
                let type = notification.userInfo?[AVAudioSessionInterruptionTypeKey] as? UInt
                let options = notification.userInfo?[AVAudioSessionInterruptionOptionKey] as? UInt ?? 0
                Task { @MainActor [weak self] in
                    self?.handleInterruption(type: type, options: options)
                }
            }.store(in: &observations)
        NotificationCenter.default.publisher(for: AVAudioSession.routeChangeNotification)
            .sink { [weak self] notification in
                let reason = notification.userInfo?[AVAudioSessionRouteChangeReasonKey] as? UInt
                guard reason == AVAudioSession.RouteChangeReason.oldDeviceUnavailable.rawValue ||
                      reason == AVAudioSession.RouteChangeReason.newDeviceAvailable.rawValue else { return }
                Task { @MainActor [weak self] in
                    guard let self, self.state == .listening else { return }
                    self.scheduleRestart()
                }
            }.store(in: &observations)
    }

    func start() {
        guard !wantsListening else { return }
        wantsListening = true
        state = .requestingPermission
        errorMessage = nil
        recoveryAttempts = 0
        permissionTask = Task { [weak self] in
            let speechAllowed = await Self.speechPermission()
            guard !Task.isCancelled else { return }
            let microphoneAllowed = speechAllowed ? await Self.microphonePermission() : false
            guard !Task.isCancelled, let self, self.wantsListening else { return }
            guard speechAllowed, microphoneAllowed else {
                self.fail("Permita o acesso ao microfone e ao reconhecimento de fala nos Ajustes para usar comandos de voz.")
                return
            }
            if self.narrationIsPlaying { self.state = .pausedForNarration }
            else { self.beginRecognition() }
        }
    }

    func suspendForNarration() {
        narrationIsPlaying = true
        guard wantsListening, state != .requestingPermission else { return }
        restartTask?.cancel()
        tearDown()
        state = .pausedForNarration
    }

    func resumeAfterNarration(allowed: Bool = true) {
        narrationIsPlaying = false
        guard wantsListening, state == .pausedForNarration else { return }
        if allowed { scheduleRestart() } else { state = .interrupted }
    }

    func stop() {
        wantsListening = false
        permissionTask?.cancel()
        permissionTask = nil
        restartTask?.cancel()
        restartTask = nil
        tearDown()
        state = .idle
        clearRecognizedText()
    }

    func clearRecognizedText() {
        recognizedText = nil
        isFinalChunk = false
        utteranceTask?.cancel()
        utteranceTask = nil
    }

    private func beginRecognition() {
        guard wantsListening, !narrationIsPlaying else { return }
        tearDown()
        clearRecognizedText()
        guard let recognizer = SFSpeechRecognizer(locale: Locale(identifier: "pt-BR")), recognizer.isAvailable else {
            fail("O reconhecimento de fala está indisponível. Tente novamente mais tarde.")
            return
        }
        speechRecognizer = recognizer
        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        // Offline recognition is preferred when this device supports the selected locale.
        request.requiresOnDeviceRecognition = recognizer.supportsOnDeviceRecognition
        recognitionRequest = request
        let token = sessionID
        do {
            let session = AVAudioSession.sharedInstance()
            try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
            try session.setActive(true)
            ownsAudioSession = true
            let input = audioEngine.inputNode
            let format = input.outputFormat(forBus: 0)
            guard format.sampleRate > 0, format.channelCount > 0 else {
                fail("Nenhum microfone está disponível. Verifique a conexão do dispositivo.")
                return
            }
            input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in
                request.append(buffer)
            }
            hasTap = true
            recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
                let text = result?.bestTranscription.formattedString
                let isFinal = result?.isFinal ?? false
                let failed = error != nil
                Task { @MainActor [weak self] in
                    guard let self, self.sessionID == token, self.wantsListening else { return }
                    if let text {
                        self.recoveryAttempts = 0
                        self.recognizedText = text
                        self.isFinalChunk = isFinal
                        self.utteranceTask?.cancel()
                        if !isFinal {
                            // Use a complete, stable hypothesis, never a character-count delta.
                            self.utteranceTask = Task { [weak self] in
                                try? await Task.sleep(for: .milliseconds(900))
                                guard !Task.isCancelled, let self, self.sessionID == token else { return }
                                self.emitUtterance(text)
                            }
                        }
                    }
                    if isFinal {
                        if let text { self.emitUtterance(text) } else { self.scheduleRestart() }
                    } else if failed {
                        self.recoveryAttempts += 1
                        if self.recoveryAttempts <= 2 {
                            self.scheduleRestart()
                        } else {
                            self.fail("Não foi possível manter a escuta. Toque no microfone para tentar novamente.")
                        }
                    }
                }
            }
            audioEngine.prepare()
            try audioEngine.start()
            state = .listening
            rotationTask = Task { [weak self] in
                try? await Task.sleep(for: .seconds(50))
                guard !Task.isCancelled, let self, self.sessionID == token else { return }
                self.scheduleRestart()
            }
        } catch {
            fail("Não foi possível iniciar o microfone. Verifique o áudio e tente novamente.")
        }
    }

    private func emitUtterance(_ text: String) {
        guard state == .listening else { return }
        let normalized = VoiceCommandParser.normalize(text)
        // Reset before publishing so view transitions cannot consume this utterance twice.
        scheduleRestart()
        if !normalized.isEmpty { utterances.send(normalized) }
    }

    private func scheduleRestart() {
        guard wantsListening, !narrationIsPlaying else { return }
        tearDown()
        state = .interrupted
        restartTask?.cancel()
        restartTask = Task { [weak self] in
            try? await Task.sleep(for: .milliseconds(300))
            guard !Task.isCancelled, let self, self.wantsListening else { return }
            self.beginRecognition()
        }
    }

    private func tearDown() {
        // Invalidate callbacks before cancellation: an old task must never stop a newer session.
        sessionID = UUID()
        utteranceTask?.cancel()
        utteranceTask = nil
        rotationTask?.cancel()
        rotationTask = nil
        audioEngine.stop()
        if hasTap {
            audioEngine.inputNode.removeTap(onBus: 0)
            hasTap = false
        }
        recognitionRequest?.endAudio()
        recognitionTask?.cancel()
        recognitionTask = nil
        recognitionRequest = nil
        speechRecognizer = nil
        if ownsAudioSession {
            try? AVAudioSession.sharedInstance().setActive(false, options: .notifyOthersOnDeactivation)
            ownsAudioSession = false
        }
    }

    private func fail(_ message: String) {
        stop()
        state = .failed(message)
        errorMessage = message
    }

    private func handleInterruption(type: UInt?, options: UInt) {
        guard let type, let interruption = AVAudioSession.InterruptionType(rawValue: type), wantsListening else { return }
        if interruption == .began {
            restartTask?.cancel()
            tearDown()
            state = .interrupted
        } else if AVAudioSession.InterruptionOptions(rawValue: options).contains(.shouldResume) {
            scheduleRestart()
        } else {
            stop()
        }
    }

    private static func speechPermission() async -> Bool {
        await withCheckedContinuation { continuation in
            SFSpeechRecognizer.requestAuthorization { status in
                continuation.resume(returning: status == .authorized)
            }
        }
    }

    private static func microphonePermission() async -> Bool {
        await withCheckedContinuation { continuation in
            AVAudioApplication.requestRecordPermission { allowed in
                continuation.resume(returning: allowed)
            }
        }
    }

}
