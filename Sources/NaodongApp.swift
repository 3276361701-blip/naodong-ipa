import UIKit
import SwiftUI
import WebKit

@main
struct NaodongApp: App {
    var body: some Scene {
        WindowGroup {
            GameView()
                .ignoresSafeArea(.all)
                .preferredColorScheme(.dark)
        }
    }
}

struct GameView: UIViewRepresentable {
    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        cfg.preferences.javaScriptCanOpenWindowsAutomatically = true
        cfg.setURLSchemeHandler(GameSchemeHandler(), forURLScheme: "app")

        let wv = WKWebView(frame: .zero, configuration: cfg)
        wv.backgroundColor = UIColor(red: 0.016, green: 0.027, blue: 0.047, alpha: 1)
        wv.isOpaque = false
        wv.scrollView.isScrollEnabled = false
        wv.scrollView.bounces = false
        wv.scrollView.contentInsetAdjustmentBehavior = .never
        if #available(iOS 16.0, *) {
            wv.isInspectable = true
        }
        if let url = URL(string: "app://local/index.html") {
            wv.load(URLRequest(url: url))
        }
        return wv
    }

    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
