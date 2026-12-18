import SwiftUI

struct InstanceGrid: View {
    let instances: [AppInstance]
    let namespace: Namespace.ID
    let onRename: (AppInstance) -> Void
    let onReset: (AppInstance) -> Void
    let onDelete: (AppInstance) -> Void

    private let columns = [GridItem(.adaptive(minimum: 150), spacing: 16)]

    var body: some View {
        GlassEffectContainer(spacing: 16) {
            LazyVGrid(columns: columns, spacing: 16) {
                ForEach(instances) { instance in
                    NavigationLink(value: instance) {
                        InstanceCard(instance: instance)
                    }
                    .buttonStyle(.plain)
                    .matchedTransitionSource(id: instance.id, in: namespace)
                    .contextMenu {
                        Button("Rename", systemImage: "pencil") { onRename(instance) }
                        Button("Reset Data", systemImage: "arrow.counterclockwise") { onReset(instance) }
                        Button("Delete", systemImage: "trash", role: .destructive) { onDelete(instance) }
                    }
                }
            }
            .padding(.horizontal)
        }
        .animation(.smooth, value: instances.count)
    }
}
