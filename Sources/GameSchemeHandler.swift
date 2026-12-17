import Foundation
import WebKit

/// 把 app://local/xxx 映射到 App Bundle 里的 www/ 目录，供 WKWebView 离线加载游戏页面。
final class GameSchemeHandler: NSObject, WKURLSchemeHandler {

    func webView(_ webView: WKWebView, start urlSchemeTask: WKURLSchemeTask) {
        guard let url = urlSchemeTask.request.url else {
            urlSchemeTask.didFailWithError(NSError(domain: "app", code: 400))
            return
        }

        var path = url.path
        if path.isEmpty || path == "/" { path = "/index.html" }

        let baseDir = (Bundle.main.resourceURL ?? URL(fileURLWithPath: Bundle.main.bundlePath))
            .appendingPathComponent("www", isDirectory: true)
        let fileURL = baseDir.appendingPathComponent(String(path.drop(while: { $0 == "/" }))).standardizedFileURL

        let basePath = baseDir.standardizedFileURL.path
        guard fileURL.path.hasPrefix(basePath) else {
            urlSchemeTask.didFailWithError(NSError(domain: "app", code: 403))
            return
        }
        guard let data = try? Data(contentsOf: fileURL) else {
            urlSchemeTask.didFailWithError(NSError(domain: "app", code: 404))
            return
        }

        let mime: String
        switch fileURL.pathExtension.lowercased() {
        case "html", "htm": mime = "text/html"
        case "js", "mjs":   mime = "text/javascript"
        case "css":         mime = "text/css"
        case "json":        mime = "application/json"
        case "png":         mime = "image/png"
        case "jpg", "jpeg": mime = "image/jpeg"
        case "svg":         mime = "image/svg+xml"
        case "mp3":         mime = "audio/mpeg"
        case "wav":         mime = "audio/wav"
        default:            mime = "application/octet-stream"
        }

        let response = URLResponse(url: url,
                                   mimeType: mime,
                                   expectedContentLength: data.count,
                                   textEncodingName: "utf-8")
        urlSchemeTask.didReceive(response)
        urlSchemeTask.didReceive(data)
        urlSchemeTask.didFinish()
    }

    func webView(_ webView: WKWebView, stop urlSchemeTask: WKURLSchemeTask) {
    }
}
