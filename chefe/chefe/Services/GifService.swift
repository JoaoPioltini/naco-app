import SwiftUI
import WebKit

struct GifView: UIViewRepresentable {
    let source: String
    @Binding var isLoading: Bool
    
    
    func makeUIView(context: Context) -> WKWebView {
        let w = WKWebView()
        w.isOpaque = false
        w.backgroundColor = .clear
        w.scrollView.isScrollEnabled = false
        w.scrollView.bounces = false
        
        let html: String
        if let url = URL(string: source), ["http","https"].contains(url.scheme?.lowercased() ?? "") {
            html = """
            <!doctype html
            ><meta name="viewport" content="width=device-width, initial-scale=1">
            <style>
              html,body{
            margin:0;
            background:transparent
            }
              img{
            width:100%;
            height:100vh;
            border-radius:5%;
            object-fit:cover;
            display:block
            }
            </style>
            <img src="\(source)" alt="gif">
            """
            w.loadHTMLString(html, baseURL: nil)
        } else if let local = Bundle.main.url(forResource: source, withExtension: "gif") {
            html = """
            <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
            <style>
              html,body{
            margin:0;
            background:transparent
            }
              img{
            width:100%;
            height:100vh;
            border-radius: 5%;
            object-fit:cover;
            display:block
            }
            </style>
            <img src="\(local.lastPathComponent)" alt="gif">
            """
            w.loadHTMLString(html, baseURL: local.deletingLastPathComponent())
        }
        return w
    }
    

    
    func updateUIView(_ uiView: WKWebView, context: Context) {
    
        let html: String
        if let url = URL(string: source), ["http","https"].contains(url.scheme?.lowercased() ?? "") {
            html = """
            <!doctype html
            ><meta name="viewport" content="width=device-width, initial-scale=1">
            <style>
              html,body{
            margin:0;
            background:transparent
            }
              img{
            width:100%;
            height:100vh;
            border-radius:5%;
            object-fit:cover;
            display:block
            }
            </style>
            <img src="\(source)" alt="gif">
            """
            uiView.loadHTMLString(html, baseURL: nil)
        } else if let local = Bundle.main.url(forResource: source, withExtension: "gif") {
            html = """
            <!doctype html><meta name="viewport" content="width=device-width, initial-scale=1">
            <style>
              html,body{
            margin:0;
            background:transparent
            }
              img{
            width:100%;
            height:100vh;
            border-radius: 5%;
            object-fit:cover;
            display:block
            }
            </style>
            <img src="\(local.lastPathComponent)" alt="gif">
            """
            uiView.loadHTMLString(html, baseURL: local.deletingLastPathComponent())
            
        }
        
    }
    
}




