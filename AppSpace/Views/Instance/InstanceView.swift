import SwiftData
import SwiftUI

struct InstanceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss

    private let instance: AppInstance
    private let instanceID: UUID
    private let name: String
    private let host: String

    @State private var web: WebController?
    @State private var isConfirmingReset = false
    @State private var isConfirmingDelete = false
    @State private var isDeleting = false
    @State private var resetFeedback = 0

    init(instance: AppInstance) {
        self.instance = instance
        instanceID = instance.id
        name = instance.name
        host = instance.host
    }

    var body: some View {
        InstanceContentView(web: web)
            .navigationTitle(name)
            .navigationSubtitle(host)
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                InstanceToolbar(
                    web: web,
                    onReset: { isConfirmingReset = true },
                    onDelete: { isConfirmingDelete = true }
                )
            }
            .task { launchWebController() }
            .onChange(of: web?.currentURL) { _, url in rememberURL(url) }
            .confirmationDialog("Reset instance data?", isPresented: $isConfirmingReset, titleVisibility: .visible) {
                Button("Reset", role: .destructive, action: resetInstance)
            } message: {
                Text("Accounts, cookies, and local data will be removed and the instance will start fresh.")
            }
            .confirmationDialog("Delete instance?", isPresented: $isConfirmingDelete, titleVisibility: .visible) {
                Button("Delete", role: .destructive, action: deleteInstance)
            } message: {
                Text("The instance and all of its data will be permanently removed.")
            }
            .sensoryFeedback(.success, trigger: resetFeedback)
    }

    private func launchWebController() {
        guard web == nil else { return }
        web = WebController(instanceID: instanceID, startURL: instance.startURL)
        instance.lastOpenedAt = .now
    }

    private func rememberURL(_ url: URL?) {
        guard !isDeleting, let url, AppInstance.isWebURL(url) else { return }
        instance.lastURLString = url.absoluteString
    }

    private func resetInstance() {
        web = nil
        Task {
            await InstanceStorage.reset(id: instanceID)
            instance.resetCount += 1
            instance.lastURLString = nil
            resetFeedback += 1
            web = WebController(instanceID: instanceID, startURL: instance.url)
        }
    }

    private func deleteInstance() {
        isDeleting = true
        let id = instanceID
        let model = instance
        let context = context
        dismiss()
        Task {
            await InstanceStorage.reset(id: id)
            context.delete(model)
            try? context.save()
            try? await Task.sleep(for: .seconds(1.5))
            await InstanceStorage.destroy(id: id)
        }
    }
}
