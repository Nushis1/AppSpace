import SwiftData
import SwiftUI

struct AddInstanceView: View {
    @Environment(\.modelContext) private var context
    @Environment(\.dismiss) private var dismiss
    @Query private var existing: [AppInstance]

    @State private var customName = ""
    @State private var customURL = ""
    @State private var added = 0
    @State private var flashID: String?

    private var normalizedURL: URL? { URLNormalizer.normalize(customURL) }

    var body: some View {
        NavigationStack {
            List {
                Section {
                    ForEach(CatalogEntry.all) { entry in
                        Button {
                            add(name: entry.name, url: entry.urlString, symbol: entry.symbol, tint: entry.tintHex)
                            flash(entry.id)
                        } label: {
                            HStack(spacing: 14) {
                                Image(systemName: entry.symbol)
                                    .foregroundStyle(.white)
                                    .frame(width: 36, height: 36)
                                    .background(Color(hex: entry.tintHex).gradient, in: .rect(cornerRadius: 10, style: .continuous))
                                VStack(alignment: .leading) {
                                    Text(entry.name).foregroundStyle(.primary)
                                    Text(URL(string: entry.urlString)?.host(percentEncoded: false) ?? "")
                                        .font(.caption)
                                        .foregroundStyle(.secondary)
                                }
                                Spacer()
                                Image(systemName: flashID == entry.id ? "checkmark.circle.fill" : "plus.circle.fill")
                                    .symbolRenderingMode(.hierarchical)
                                    .foregroundStyle(flashID == entry.id ? Color.green : Color.accentColor)
                                    .contentTransition(.symbolEffect(.replace))
                            }
                        }
                        .accessibilityLabel("Dodaj \(entry.name)")
                    }
                } header: {
                    Text("Katalog")
                } footer: {
                    Text("Każde dodanie tworzy nową instancję z własnymi ciasteczkami i danymi. Działają strony i aplikacje webowe; logowanie przez Google bywa w nich blokowane.")
                }

                Section("Własny adres") {
                    TextField("Nazwa (opcjonalnie)", text: $customName)
                    TextField("adres.pl", text: $customURL)
                        .keyboardType(.URL)
                        .textInputAutocapitalization(.never)
                        .autocorrectionDisabled()
                    Button("Dodaj") {
                        guard let url = normalizedURL else { return }
                        let name = customName.trimmingCharacters(in: .whitespaces)
                        add(
                            name: name.isEmpty ? (url.host(percentEncoded: false) ?? "Aplikacja") : name,
                            url: url.absoluteString, symbol: "globe", tint: "#5E5CE6"
                        )
                        dismiss()
                    }
                    .disabled(normalizedURL == nil)
                }
            }
            .navigationTitle("Dodaj aplikację")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Gotowe", systemImage: "checkmark") { dismiss() }
                }
            }
            .sensoryFeedback(.success, trigger: added)
        }
        .presentationDetents([.large])
    }

    private func add(name: String, url: String, symbol: String, tint: String) {
        withAnimation(.smooth) {
            context.insert(AppInstance(name: uniqueName(name), urlString: url, symbol: symbol, tintHex: tint))
        }
        added += 1
    }

    /// "YouTube", "YouTube 2", "YouTube 3"... bez powtórzeń także po usunięciu środkowej instancji.
    private func uniqueName(_ base: String) -> String {
        let names = Set(existing.map(\.name))
        guard names.contains(base) else { return base }
        var n = 2
        while names.contains("\(base) \(n)") { n += 1 }
        return "\(base) \(n)"
    }

    private func flash(_ id: String) {
        withAnimation(.snappy) { flashID = id }
        Task {
            try? await Task.sleep(for: .seconds(1.2))
            if flashID == id { withAnimation(.snappy) { flashID = nil } }
        }
    }
}
