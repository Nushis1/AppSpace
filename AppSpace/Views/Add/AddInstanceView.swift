import SwiftData
import SwiftUI

struct AddInstanceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var existing: [AppInstance]

    @State private var customName = ""
    @State private var customAddress = ""
    @State private var addedCount = 0
    @State private var recentlyAddedID: String?

    private var customURL: URL? { URLNormalizer.normalize(customAddress) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CatalogEntry.all) { entry in
                        CatalogRow(entry: entry, isRecentlyAdded: recentlyAddedID == entry.id) {
                            addCatalogEntry(entry)
                        }
                    }
                } header: {
                    Text("Catalog")
                } footer: {
                    Text("Every addition creates a new instance with its own cookies and data. Websites and web apps work; Google sign-in is often blocked in embedded web views.")
                }

                Section("Custom Address") {
                    TextField("Name (optional)", text: $customName)
                    TextField("example.com", text: $customAddress)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Add", action: addCustomAddress)
                        .disabled(customURL == nil)
                }
            }
            .navigationTitle("Add App")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done", systemImage: "checkmark") { dismiss() }
                }
            }
            .sensoryFeedback(.success, trigger: addedCount)
            .task(id: recentlyAddedID) {
                guard recentlyAddedID != nil else { return }
                do {
                    try await Task.sleep(for: .seconds(1.2))
                    withAnimation(.snappy) { recentlyAddedID = nil }
                } catch {
                    return
                }
            }
        }
    }

    private func addCatalogEntry(_ entry: CatalogEntry) {
        insert(AppInstance(name: entry.name, urlString: entry.urlString, symbol: entry.symbol, tintHex: entry.tintHex))
        withAnimation(.snappy) { recentlyAddedID = entry.id }
    }

    private func addCustomAddress() {
        guard let customURL else { return }
        let trimmed = customName.trimmingCharacters(in: .whitespaces)
        let fallback = customURL.host(percentEncoded: false) ?? "App"
        insert(AppInstance(name: trimmed.isEmpty ? fallback : trimmed, urlString: customURL.absoluteString))
        dismiss()
    }

    private func insert(_ instance: AppInstance) {
        instance.name = InstanceNaming.uniqueName(for: instance.name, avoiding: Set(existing.map(\.name)))
        withAnimation(.smooth) { context.insert(instance) }
        addedCount += 1
    }
}
