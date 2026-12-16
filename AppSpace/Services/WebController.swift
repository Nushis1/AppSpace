import Observation
import SwiftUI
import WebKit

/// Właściciel WKWebView jednej instancji + stan nawigacji obserwowany przez SwiftUI.
/// Nie dotyka modelu SwiftData - dostaje tylko identyfikator i adres startowy,
/// dzięki czemu usunięcie instancji nie może go wywrócić.
@MainActor
@Observable
final class WebController {
    let webView: WKWebView

    var title = ""
    var canGoBack = false
    var canGoForward = false
    var progress = 0.0
    var isLoading = false
    var currentURL: URL?
    var errorMessage: String?

    @ObservationIgnored private let delegate = WebDelegate()
    @ObservationIgnored private var observers: [NSKeyValueObservation] = []
    @ObservationIgnored private var failedURL: URL?
    @ObservationIgnored private let startURL: URL?

    init(instanceID: UUID, startURL: URL?) {
        self.startURL = startURL

        let config = WKWebViewConfiguration()
        config.websiteDataStore = InstanceStorage.dataStore(for: instanceID)
        config.allowsInlineMediaPlayback = true
        config.mediaTypesRequiringUserActionForPlayback = []
        // Część serwisów serwuje uproszczoną wersję, gdy brakuje tokenu Safari w User-Agent.
        config.applicationNameForUserAgent = "Version/26.0 Safari/605.1.15"

        let view = WKWebView(frame: .zero, configuration: config)
        view.allowsBackForwardNavigationGestures = true
        view.allowsLinkPreview = true
        view.navigationDelegate = delegate
        view.uiDelegate = delegate
        #if DEBUG
        view.isInspectable = true
        #endif
        webView = view

        delegate.onError = { [weak self] message, url in
            self?.errorMessage = message
            if message != nil { self?.failedURL = url }
        }

        let sync: @Sendable () -> Void = { [weak self] in
            Task { @MainActor in self?.sync() }
        }
        observers = [
            view.observe(\.estimatedProgress) { _, _ in sync() },
            view.observe(\.title) { _, _ in sync() },
            view.observe(\.url) { _, _ in sync() },
            view.observe(\.canGoBack) { _, _ in sync() },
            view.observe(\.canGoForward) { _, _ in sync() },
            view.observe(\.isLoading) { _, _ in sync() },
        ]

        if let startURL {
            view.load(URLRequest(url: startURL))
        }
    }

    private func sync() {
        title = webView.title ?? ""
        currentURL = webView.url
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        progress = webView.estimatedProgress
        isLoading = webView.isLoading
    }

    func goBack() { webView.goBack() }
    func goForward() { webView.goForward() }

    func reload() {
        if errorMessage != nil { retry() } else { webView.reload() }
    }

    /// Ponawia nieudane ładowanie (np. po powrocie sieci).
    func retry() {
        errorMessage = nil
        if let url = failedURL ?? webView.url ?? startURL {
            webView.load(URLRequest(url: url))
        }
    }
}

struct WebContainer: UIViewRepresentable {
    let webView: WKWebView

    func makeUIView(context: Context) -> WKWebView { webView }
    func updateUIView(_ uiView: WKWebView, context: Context) {}
}
