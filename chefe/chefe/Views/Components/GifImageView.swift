//
//  GifImageView.swift
//  chefe
//
//  Created by Emanuela Caetano on 05/11/25.
//
//import SwiftUI
//import WebKit
//struct GifImageView: UIViewRepresentable {
//    private let name: String
//    init(_ name: String) {
//        self.name = name
//    }
//func makeUIView(context: Context) -> WKWebView {
//        let webview = WKWebView()
//        let url = Bundle.main.url(forResource: name, withExtension: "gif")!
//        let data = try! Data(contentsOf: url)
//        webview.load(data, mimeType: "image/gif", characterEncodingName: "UTF-8", baseURL: url.deletingLastPathComponent())
//    webview.scrollView.contentInsetAdjustmentBehavior = .never
//    
//        return webview
//    }
//    func updateUIView(_ uiView: WKWebView, context: Context) {
//        uiView.reload()
//    }
//}

import SwiftUI
import WebKit

struct GifImageView: UIViewRepresentable {
    private let name: String
    
    init(_ name: String) {
        self.name = name
    }
    
    func makeUIView(context: Context) -> WKWebView {
        let webView = WKWebView()
        let url = Bundle.main.url(forResource: name, withExtension: "gif")!
        let data = try! Data(contentsOf: url)
        
        webView.load(data, mimeType: "image/gif", characterEncodingName: "UTF-8", baseURL: url.deletingLastPathComponent())
        
        return webView
    }
    
    func updateUIView(_ uiView: WKWebView, context: Context) {
        uiView.reload()
    }
}
