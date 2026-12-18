import UIKit
import WebKit

@MainActor
final class WebDelegate: NSObject, WKNavigationDelegate, WKUIDelegate {
    var onError: ((String?, URL?) -> Void)?

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url else { return .allow }
        let webSchemes = ["http", "https", "about", "blob", "data", "file", "javascript"]
        if webSchemes.contains(url.scheme?.lowercased() ?? "") {
            return .allow
        }
        _ = await UIApplication.shared.open(url)
        return .cancel
    }

    func webView(_ webView: WKWebView, didCommit navigation: WKNavigation!) {
        onError?(nil, nil)
    }

    func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
        report(error)
    }

    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        report(error)
    }

    func webViewWebContentProcessDidTerminate(_ webView: WKWebView) {
        webView.reload()
    }

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo) async {
        await withCheckedContinuation { (continuation: CheckedContinuation<Void, Never>) in
            let alert = makeAlert(message: message, frame: frame)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in continuation.resume() })
            if !present(alert, from: webView) { continuation.resume() }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo) async -> Bool {
        await withCheckedContinuation { (continuation: CheckedContinuation<Bool, Never>) in
            let alert = makeAlert(message: message, frame: frame)
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in continuation.resume(returning: false) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in continuation.resume(returning: true) })
            if !present(alert, from: webView) { continuation.resume(returning: false) }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo) async -> String? {
        await withCheckedContinuation { (continuation: CheckedContinuation<String?, Never>) in
            let alert = makeAlert(message: prompt, frame: frame)
            alert.addTextField { $0.text = defaultText }
            alert.addAction(UIAlertAction(title: "Cancel", style: .cancel) { _ in continuation.resume(returning: nil) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak alert] _ in
                continuation.resume(returning: alert?.textFields?.first?.text)
            })
            if !present(alert, from: webView) { continuation.resume(returning: nil) }
        }
    }

    private func report(_ error: Error) {
        let nsError = error as NSError
        let ignoredCodes = [NSURLErrorCancelled, 102]
        guard !ignoredCodes.contains(nsError.code) else { return }
        onError?(nsError.localizedDescription, nsError.userInfo[NSURLErrorFailingURLErrorKey] as? URL)
    }

    private func makeAlert(message: String, frame: WKFrameInfo) -> UIAlertController {
        UIAlertController(title: frame.request.url?.host(percentEncoded: false), message: message, preferredStyle: .alert)
    }

    private func present(_ alert: UIAlertController, from webView: WKWebView) -> Bool {
        guard var top = webView.window?.rootViewController else { return false }
        while let next = top.presentedViewController { top = next }
        top.present(alert, animated: true)
        return true
    }
}
