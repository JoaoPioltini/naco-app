import Combine

@MainActor
final class CookingSessionViewModel: ObservableObject {
    @Published private(set) var session: CookingSession
    private let parser = VoiceCommandParser()

    init(stepTotal: Int) { session = CookingSession(stepTotal: stepTotal) }
    func next() { session.next() }
    func previous() { session.previous() }
    func finish() { session.finish() }
    func dismissCompletion() { session.dismissCompletion() }
    func command(from text: String) -> VoiceCommand? { parser.command(from: text) }
}
