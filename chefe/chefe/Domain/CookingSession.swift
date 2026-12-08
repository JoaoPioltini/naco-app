import Foundation

/// Recipe navigation has one source of truth for both buttons and voice commands.
struct CookingSession: Equatable {
    let stepTotal: Int
    private(set) var stepIndex = 0
    private(set) var isCompletionPresented = false

    init(stepTotal: Int) { self.stepTotal = max(0, stepTotal) }
    var canGoBack: Bool { stepIndex > 0 }
    var canGoForward: Bool { stepIndex + 1 < stepTotal }
    var hasSteps: Bool { stepTotal > 0 }

    mutating func next() {
        guard hasSteps else { return }
        if canGoForward { stepIndex += 1 } else { isCompletionPresented = true }
    }
    mutating func previous() {
        guard canGoBack else { return }
        stepIndex -= 1
    }
    mutating func finish() {
        guard hasSteps else { return }
        isCompletionPresented = true
    }
    mutating func dismissCompletion() { isCompletionPresented = false }
}
