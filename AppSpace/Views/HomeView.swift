import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \AppInstance.createdAt, order: .reverse) private var instances: [AppInstance]
    @Namespace private var zoom

    @State private var showingAdd = false
    @State private var pendingReset: AppInstance?
    @State private var pendingDelete: AppInstance?
    @State private var renaming: AppInstance?
    @State private var renameText = ""

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        NavigationStack {
            ScrollView {
                if instances.isEmpty {
                    emptyState
                } else {
                    GlassEffectContainer(spacing: 16) {
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(instances) { instance in
                                NavigationLink(value: instance) {
                                    InstanceCard(instance: instance)
                                }
                                .buttonStyle(.plain)
                                .matchedTransitionSource(id: instance.id, in: zoom)
                                .contextMenu {
                                    Button("Zmień nazwę", systemImage: "pencil") {
                                        renameText = instance.name
                                        renaming = instance
                                    }
                                    Button("Zresetuj dane", systemImage: "arrow.counterclockwise") {
                                        pendingReset = instance
                                    }
                                    Button("Usuń", systemImage: "trash", role: .destructive) {
                                        pendingDelete = instance
                                    }
                                }
                            }
                        }
                        .padding(.horizontal)
                    }
                    .animation(.smooth, value: instances.count)
                }
            }
            .background(Backdrop())
            .navigationTitle("AppSpace")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Dodaj", systemImage: "plus") { showingAdd = true }
                }
            }
            .navigationDestination(for: AppInstance.self) { instance in
                InstanceView(instance: instance)
                    .navigationTransition(.zoom(sourceID: instance.id, in: zoom))
            }
            .sheet(isPresented: $showingAdd) {
                AddInstanceView()
            }
            .task {
                // Sprzątanie magazynów po instancjach usuniętych w poprzedniej sesji.
                await InstanceStorage.removeOrphans(keeping: Set(instances.map(\.id)))
            }
            .alert(
                "Zmień nazwę",
                isPresented: Binding(get: { renaming != nil }, set: { if !$0 { renaming = nil } })
            ) {
                TextField("Nazwa", text: $renameText)
                Button("Anuluj", role: .cancel) {}
                Button("Zapisz") {
                    let trimmed = renameText.trimmingCharacters(in: .whitespacesAndNewlines)
                    if let renaming, !trimmed.isEmpty { renaming.name = trimmed }
                }
            }
            .confirmationDialog(
                "Zresetować dane instancji?",
                isPresented: Binding(get: { pendingReset != nil }, set: { if !$0 { pendingReset = nil } }),
                titleVisibility: .visible,
                presenting: pendingReset
            ) { instance in
                Button("Zresetuj \(instance.name)", role: .destructive) {
                    let id = instance.id
                    Task {
                        await InstanceStorage.reset(id: id)
                        instance.resetCount += 1
                        instance.lastURLString = nil
                    }
                }
            } message: { _ in
                Text("Konta, ciasteczka i dane lokalne tej instancji zostaną usunięte.")
            }
            .confirmationDialog(
                "Usunąć instancję?",
                isPresented: Binding(get: { pendingDelete != nil }, set: { if !$0 { pendingDelete = nil } }),
                titleVisibility: .visible,
                presenting: pendingDelete
            ) { instance in
                Button("Usuń \(instance.name)", role: .destructive) {
                    let id = instance.id
                    withAnimation(.smooth) { context.delete(instance) }
                    Task { await InstanceStorage.destroy(id: id) }
                }
            } message: { _ in
                Text("Instancja i wszystkie jej dane zostaną trwale usunięte.")
            }
        }
    }

    private var emptyState: some View {
        ContentUnavailableView {
            Label("Brak instancji", systemImage: "square.stack.3d.up")
        } description: {
            Text("Dodaj aplikację, a uruchomi się jako czysta, odizolowana instancja.")
        } actions: {
            Button("Dodaj aplikację") { showingAdd = true }
                .buttonStyle(.glassProminent)
        }
        .containerRelativeFrame(.vertical)
    }
}

struct InstanceCard: View {
    let instance: AppInstance

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            Image(systemName: instance.symbol)
                .font(.title3.weight(.semibold))
                .foregroundStyle(.white)
                .frame(width: 44, height: 44)
                .background(instance.tint.gradient, in: .rect(cornerRadius: 12, style: .continuous))

            Spacer(minLength: 16)

            VStack(alignment: .leading, spacing: 2) {
                Text(instance.name)
                    .font(.headline)
                    .lineLimit(1)
                Text(instance.host)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .lineLimit(1)
                if let opened = instance.lastOpenedAt {
                    Text(opened, format: .relative(presentation: .named))
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                        .lineLimit(1)
                } else {
                    Text("Nowa")
                        .font(.caption2)
                        .foregroundStyle(.tertiary)
                }
            }
        }
        .frame(maxWidth: .infinity, minHeight: 140, alignment: .leading)
        .padding(16)
        .glassEffect(.regular.interactive(), in: .rect(cornerRadius: 28, style: .continuous))
        .accessibilityElement(children: .combine)
    }
}

/// Delikatne tło, przez które szkło ma co załamywać.
struct Backdrop: View {
    var body: some View {
        MeshGradient(
            width: 3, height: 3,
            points: [
                [0, 0], [0.5, 0], [1, 0],
                [0, 0.5], [0.5, 0.5], [1, 0.5],
                [0, 1], [0.5, 1], [1, 1],
            ],
            colors: [
                .indigo.opacity(0.25), .blue.opacity(0.12), .teal.opacity(0.2),
                .purple.opacity(0.12), .clear, .mint.opacity(0.12),
                .pink.opacity(0.18), .clear, .cyan.opacity(0.2),
            ]
        )
        .ignoresSafeArea()
    }
}
