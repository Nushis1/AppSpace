import SwiftUI

struct InstanceContentView: View {
    let web: WebController?

    var body: some View {
        ZStack {
            if let web {
                WebContainer(webView: web.webView)
                    .ignoresSafeArea(edges: .bottom)
                if let message = web.errorMessage {
                    LoadErrorView(message: message, onRetry: web.retry)
                }
            } else {
                ProgressView()
            }
        }
        .overlay(alignment: .top) {
            if let web, web.isLoading {
                ProgressView(value: web.progress)
                    .progressViewStyle(.linear)
                    .transition(.opacity)
            }
        }
        .animation(.smooth, value: web?.isLoading)
        .animation(.smooth, value: web?.errorMessage)
    }
}
