import UIKit
import WebKit

/// Obsługuje to, co WKWebView domyślnie ignoruje: target=_blank, okna JS,
/// schematy spoza http(s), błędy ładowania i ubicie procesu WebContent.
@MainActor
final class WebDelegate: NSObject, WKNavigationDelegate, WKUIDelegate {
    /// (komunikat, adres, który się nie załadował); nil czyści błąd.
    var onError: ((String?, URL?) -> Void)?

    // MARK: Nawigacja

    func webView(_ webView: WKWebView, decidePolicyFor navigationAction: WKNavigationAction) async -> WKNavigationActionPolicy {
        guard let url = navigationAction.request.url else { return .allow }
        let scheme = url.scheme?.lowercased() ?? ""
        if ["http", "https", "about", "blob", "data", "file", "javascript"].contains(scheme) {
            return .allow
        }
        // tel:, mailto:, sms:, itms-apps: itd. - oddajemy systemowi.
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

    private func report(_ error: Error) {
        let ns = error as NSError
        // -999: anulowane przez użytkownika/stronę, 102: zmiana polityki (np. otwarcie w innej apce).
        guard ns.code != NSURLErrorCancelled, ns.code != 102 else { return }
        onError?(ns.localizedDescription, ns.userInfo[NSURLErrorFailingURLErrorKey] as? URL)
    }

    // MARK: Okna i linki target=_blank

    func webView(
        _ webView: WKWebView,
        createWebViewWith configuration: WKWebViewConfiguration,
        for navigationAction: WKNavigationAction,
        windowFeatures: WKWindowFeatures
    ) -> WKWebView? {
        // Bez własnego okna: linki otwierane "w nowej karcie" ładujemy w tej samej instancji.
        if navigationAction.targetFrame == nil {
            webView.load(navigationAction.request)
        }
        return nil
    }

    // MARK: Okna dialogowe JS

    func webView(_ webView: WKWebView, runJavaScriptAlertPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo) async {
        await withCheckedContinuation { (done: CheckedContinuation<Void, Never>) in
            let alert = makeAlert(message: message, frame: frame)
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in done.resume() })
            if !present(alert, from: webView) { done.resume() }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptConfirmPanelWithMessage message: String, initiatedByFrame frame: WKFrameInfo) async -> Bool {
        await withCheckedContinuation { (done: CheckedContinuation<Bool, Never>) in
            let alert = makeAlert(message: message, frame: frame)
            alert.addAction(UIAlertAction(title: "Anuluj", style: .cancel) { _ in done.resume(returning: false) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { _ in done.resume(returning: true) })
            if !present(alert, from: webView) { done.resume(returning: false) }
        }
    }

    func webView(_ webView: WKWebView, runJavaScriptTextInputPanelWithPrompt prompt: String, defaultText: String?, initiatedByFrame frame: WKFrameInfo) async -> String? {
        await withCheckedContinuation { (done: CheckedContinuation<String?, Never>) in
            let alert = makeAlert(message: prompt, frame: frame)
            alert.addTextField { $0.text = defaultText }
            alert.addAction(UIAlertAction(title: "Anuluj", style: .cancel) { _ in done.resume(returning: nil) })
            alert.addAction(UIAlertAction(title: "OK", style: .default) { [weak alert] _ in
                done.resume(returning: alert?.textFields?.first?.text)
            })
            if !present(alert, from: webView) { done.resume(returning: nil) }
        }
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
