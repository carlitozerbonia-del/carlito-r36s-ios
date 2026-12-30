import SwiftUI
import WebKit

struct WebView: UIViewRepresentable {
    let urlString: String
    let reloadToken: Int

    func makeCoordinator() -> Coordinator {
        Coordinator()
    }

    func makeUIView(context: Context) -> WKWebView {
        let cfg = WKWebViewConfiguration()
        cfg.allowsInlineMediaPlayback = true
        let web = WKWebView(frame: .zero, configuration: cfg)
        web.isOpaque = false
        web.backgroundColor = UIColor(red: 0.027, green: 0.035, blue: 0.075, alpha: 1.0)
        web.scrollView.backgroundColor = web.backgroundColor
        return web
    }

    func updateUIView(_ web: WKWebView, context: Context) {
        if context.coordinator.lastURL != urlString || context.coordinator.lastToken != reloadToken {
            context.coordinator.lastURL = urlString
            context.coordinator.lastToken = reloadToken
            if let url = URL(string: urlString) {
                web.load(URLRequest(url: url, cachePolicy: .reloadIgnoringLocalCacheData, timeoutInterval: 10))
            }
        }
    }

    final class Coordinator {
        var lastURL: String = ""
        var lastToken: Int = -1
    }
}
