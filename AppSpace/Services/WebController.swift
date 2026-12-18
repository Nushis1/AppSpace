import Observation
import WebKit

@MainActor
@Observable
final class WebController {
    let webView: WKWebView

    private(set) var canGoBack = false
    private(set) var canGoForward = false
    private(set) var progress = 0.0
    private(set) var isLoading = false
    private(set) var currentURL: URL?
    private(set) var errorMessage: String?

    @ObservationIgnored private let delegate = WebDelegate()
    @ObservationIgnored private var observations: [NSKeyValueObservation] = []
    @ObservationIgnored private var failedURL: URL?
    @ObservationIgnored private let startURL: URL?

    init(instanceID: UUID, startURL: URL?) {
        self.startURL = startURL

        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = InstanceStorage.dataStore(for: instanceID)
        configuration.allowsInlineMediaPlayback = true
        configuration.mediaTypesRequiringUserActionForPlayback = []
        configuration.applicationNameForUserAgent = "Version/26.0 Safari/605.1.15"

        webView = WKWebView(frame: .zero, configuration: configuration)
        webView.allowsBackForwardNavigationGestures = true
        webView.allowsLinkPreview = true
        webView.navigationDelegate = delegate
        webView.uiDelegate = delegate
        #if DEBUG
        webView.isInspectable = true
        #endif

        delegate.onError = { [weak self] message, url in
            self?.errorMessage = message
            if message != nil { self?.failedURL = url }
        }

        observeWebView()

        if let startURL {
            webView.load(URLRequest(url: startURL))
        }
    }

    func goBack() {
        webView.goBack()
    }

    func goForward() {
        webView.goForward()
    }

    func reload() {
        if errorMessage == nil {
            webView.reload()
        } else {
            retry()
        }
    }

    func retry() {
        errorMessage = nil
        if let url = failedURL ?? webView.url ?? startURL {
            webView.load(URLRequest(url: url))
        }
    }

    private func observeWebView() {
        let refresh: @Sendable () -> Void = { [weak self] in
            Task { @MainActor in self?.refresh() }
        }
        observations = [
            webView.observe(\.estimatedProgress) { _, _ in refresh() },
            webView.observe(\.url) { _, _ in refresh() },
            webView.observe(\.canGoBack) { _, _ in refresh() },
            webView.observe(\.canGoForward) { _, _ in refresh() },
            webView.observe(\.isLoading) { _, _ in refresh() },
        ]
    }

    private func refresh() {
        currentURL = webView.url
        canGoBack = webView.canGoBack
        canGoForward = webView.canGoForward
        progress = webView.estimatedProgress
        isLoading = webView.isLoading
    }
}
