import SwiftUI
import WebKit

struct GifView: UIViewRepresentable {
    let source: String
    @Binding var isLoading: Bool

    func makeCoordinator() -> Coordinator { Coordinator(isLoading: $isLoading) }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.userContentController.add(context.coordinator, name: "mediaState")
        let view = WKWebView(frame: .zero, configuration: configuration)
        view.isOpaque = false
        view.backgroundColor = .clear
        view.scrollView.isScrollEnabled = false
        view.scrollView.bounces = false
        view.navigationDelegate = context.coordinator
        return view
    }

    func updateUIView(_ view: WKWebView, context: Context) {
        let coordinator = context.coordinator
        coordinator.isLoading = $isLoading
        guard coordinator.source != source else { return }
        coordinator.source = source
        coordinator.generation += 1
        let generation = coordinator.generation
        coordinator.setLoading(true, generation: generation)

        let url: URL?
        let baseURL: URL?
        if let remote = URL(string: source), ["http", "https"].contains(remote.scheme?.lowercased() ?? "") {
            // Keep navigation UI tests deterministic; production still loads the original URL.
            url = ProcessInfo.processInfo.environment["NACO_UI_TEST_OFFLINE_MEDIA"] == "1" ? nil : remote
            baseURL = nil
        } else {
            url = Bundle.main.url(forResource: source, withExtension: "gif")
            baseURL = url?.deletingLastPathComponent()
        }
        guard let url else {
            view.loadHTMLString("<p>Demonstração indisponível. Siga as instruções da etapa.</p>", baseURL: nil)
            coordinator.setLoading(false, generation: generation)
            return
        }
        let address = (baseURL == nil ? url.absoluteString : url.lastPathComponent)
            .replacingOccurrences(of: "&", with: "&amp;")
            .replacingOccurrences(of: "\"", with: "&quot;")
            .replacingOccurrences(of: "<", with: "&lt;")
        let html = """
        <!doctype html><html lang="pt-BR"><head>
        <meta name="viewport" content="width=device-width, initial-scale=1">
        <style>body{margin:0;background:transparent;font:16px system-ui}img{width:100%;height:100vh;object-fit:contain}p{padding:16px}</style>
        </head><body>
        <img src="\(address)" alt="Demonstração da etapa"
          onload="window.webkit.messageHandlers.mediaState.postMessage({token:\(generation),state:'loaded'})"
          onerror="this.hidden=true;document.getElementById('fallback').hidden=false;window.webkit.messageHandlers.mediaState.postMessage({token:\(generation),state:'failed'})">
        <p id="fallback" hidden>Demonstração indisponível. Siga as instruções da etapa.</p>
        </body></html>
        """
        view.loadHTMLString(html, baseURL: baseURL)
    }

    static func dismantleUIView(_ view: WKWebView, coordinator: Coordinator) {
        coordinator.generation += 1
        view.stopLoading()
        view.navigationDelegate = nil
        view.configuration.userContentController.removeScriptMessageHandler(forName: "mediaState")
    }

    final class Coordinator: NSObject, WKNavigationDelegate, WKScriptMessageHandler {
        var source: String?
        var generation = 0
        var isLoading: Binding<Bool>
        init(isLoading: Binding<Bool>) { self.isLoading = isLoading }

        func setLoading(_ value: Bool, generation: Int) {
            // SwiftUI bindings must not be changed synchronously inside updateUIView.
            DispatchQueue.main.async { [weak self] in
                guard let self, self.generation == generation else { return }
                self.isLoading.wrappedValue = value
            }
        }
        func userContentController(_ userContentController: WKUserContentController, didReceive message: WKScriptMessage) {
            guard let body = message.body as? [String: Any], let token = body["token"] as? Int, token == generation else { return }
            setLoading(false, generation: token)
        }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
            setLoading(false, generation: generation)
        }
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            setLoading(false, generation: generation)
        }
    }
}
