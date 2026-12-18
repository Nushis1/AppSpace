import SwiftUI

struct InstanceToolbar: ToolbarContent {
    let web: WebController?
    let onReset: () -> Void
    let onDelete: () -> Void

    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Menu("More", systemImage: "ellipsis") {
                Button("Reload", systemImage: "arrow.clockwise") { web?.reload() }
                if let url = web?.currentURL {
                    Link(destination: url) {
                        Label("Open in Safari", systemImage: "safari")
                    }
                }
                Divider()
                Button("Reset Data…", systemImage: "arrow.counterclockwise", role: .destructive, action: onReset)
                Button("Delete Instance…", systemImage: "trash", role: .destructive, action: onDelete)
            }
        }
        ToolbarItemGroup(placement: .bottomBar) {
            Button("Back", systemImage: "chevron.backward") { web?.goBack() }
                .disabled(!(web?.canGoBack ?? false))
            Button("Forward", systemImage: "chevron.forward") { web?.goForward() }
                .disabled(!(web?.canGoForward ?? false))
            Spacer()
            Button("Reload", systemImage: "arrow.clockwise") { web?.reload() }
        }
    }
}
