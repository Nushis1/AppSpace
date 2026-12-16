import SwiftData
import SwiftUI

struct InstanceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    /// Model używamy tylko w akcjach. Widok czyta wyłącznie kopie poniżej,
    /// bo po usunięciu instancji odczyt właściwości modelu mógłby się wywrócić.
    private let instance: AppInstance
    private let instanceID: UUID
    private let name: String
    private let host: String

    @State private var web: WebController?
    @State private var confirmReset = false
    @State private var confirmDelete = false
    @State private var isDeleting = false
    @State private var resetTick = 0

    init(instance: AppInstance) {
        self.instance = instance
        self.instanceID = instance.id
        self.name = instance.name
        self.host = instance.host
    }

    var body: some View {
        ZStack {
            if let web {
                WebContainer(webView: web.webView)
                    .ignoresSafeArea(edges: .bottom)
                if let message = web.errorMessage {
                    errorState(message, web: web)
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
        .navigationTitle(name)
        .navigationSubtitle(host)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Menu("Więcej", systemImage: "ellipsis") {
                    Button("Przeładuj", systemImage: "arrow.clockwise") { web?.reload() }
                    if let url = web?.currentURL {
                        Link(destination: url) {
                            Label("Otwórz w Safari", systemImage: "safari")
                        }
                    }
                    Divider()
                    Button("Zresetuj dane…", systemImage: "arrow.counterclockwise", role: .destructive) {
                        confirmReset = true
                    }
                    Button("Usuń instancję…", systemImage: "trash", role: .destructive) {
                        confirmDelete = true
                    }
                }
            }
            ToolbarItemGroup(placement: .bottomBar) {
                Button("Wstecz", systemImage: "chevron.backward") { web?.goBack() }
                    .disabled(!(web?.canGoBack ?? false))
                Button("Dalej", systemImage: "chevron.forward") { web?.goForward() }
                    .disabled(!(web?.canGoForward ?? false))
                Spacer()
                Button("Przeładuj", systemImage: "arrow.clockwise") { web?.reload() }
            }
        }
        .task {
            guard web == nil else { return }
            web = WebController(instanceID: instanceID, startURL: instance.startURL)
            instance.lastOpenedAt = .now
        }
        .onChange(of: web?.currentURL) { _, newValue in
            // Zapamiętujemy ostatni adres, żeby instancja wznawiała pracę w tym samym miejscu.
            guard !isDeleting, let newValue, ["http", "https"].contains(newValue.scheme?.lowercased()) else { return }
            instance.lastURLString = newValue.absoluteString
        }
        .confirmationDialog("Zresetować dane instancji?", isPresented: $confirmReset, titleVisibility: .visible) {
            Button("Zresetuj", role: .destructive) { resetInstance() }
        } message: {
            Text("Konta, ciasteczka i dane lokalne zostaną usunięte, a instancja wystartuje od nowa.")
        }
        .confirmationDialog("Usunąć instancję?", isPresented: $confirmDelete, titleVisibility: .visible) {
            Button("Usuń", role: .destructive) { deleteInstance() }
        } message: {
            Text("Instancja i wszystkie jej dane zostaną trwale usunięte.")
        }
        .sensoryFeedback(.success, trigger: resetTick)
    }

    private func errorState(_ message: String, web: WebController) -> some View {
        ContentUnavailableView {
            Label("Nie udało się załadować", systemImage: "wifi.exclamationmark")
        } description: {
            Text(message)
        } actions: {
            Button("Spróbuj ponownie") { web.retry() }
                .buttonStyle(.glassProminent)
        }
        .background(.background)
        .transition(.opacity)
    }

    private func resetInstance() {
        web = nil // zwalnia WKWebView razem z historią nawigacji
        Task {
            await InstanceStorage.reset(id: instanceID)
            instance.resetCount += 1
            instance.lastURLString = nil
            resetTick += 1
            web = WebController(instanceID: instanceID, startURL: instance.url)
        }
    }

    private func deleteInstance() {
        isDeleting = true
        let id = instanceID
        let model = instance
        let ctx = context
        dismiss()
        Task { @MainActor in
            // Najpierw czyścimy dane (działa nawet przy żywym WKWebView), potem usuwamy model.
            await InstanceStorage.reset(id: id)
            ctx.delete(model)
            try? ctx.save()
            // Magazyn można usunąć dopiero po zwolnieniu widoku; jeśli się nie uda,
            // zrobi to sprzątanie osieroconych magazynów przy starcie.
            try? await Task.sleep(for: .seconds(1.5))
            await InstanceStorage.destroy(id: id)
        }
    }
}
