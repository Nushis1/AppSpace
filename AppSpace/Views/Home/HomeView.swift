import SwiftData
import SwiftUI

struct HomeView: View {
    @Environment(\.modelContext) private var context
    @Query(sort: \AppInstance.createdAt, order: .reverse) private var instances: [AppInstance]
    @Namespace private var zoom

    @State private var isAdding = false
    @State private var isRenaming = false
    @State private var isConfirmingReset = false
    @State private var isConfirmingDelete = false
    @State private var selection: AppInstance?
    @State private var draftName = ""

    var body: some View {
        NavigationStack {
            ScrollView {
                if instances.isEmpty {
                    EmptyInstancesView { isAdding = true }
                } else {
                    InstanceGrid(
                        instances: instances,
                        namespace: zoom,
                        onRename: beginRename,
                        onReset: beginReset,
                        onDelete: beginDelete
                    )
                }
            }
            .background(GradientBackdrop())
            .navigationTitle("AppSpace")
            .toolbar {
                ToolbarItem(placement: .primaryAction) {
                    Button("Add", systemImage: "plus") { isAdding = true }
                }
            }
            .navigationDestination(for: AppInstance.self) { instance in
                InstanceView(instance: instance)
                    .navigationTransition(.zoom(sourceID: instance.id, in: zoom))
            }
            .sheet(isPresented: $isAdding) {
                AddInstanceView()
            }
            .task {
                await InstanceStorage.removeOrphans(keeping: Set(instances.map(\.id)))
            }
            .alert("Rename", isPresented: $isRenaming) {
                TextField("Name", text: $draftName)
                Button("Cancel", role: .cancel) {}
                Button("Save", action: commitRename)
            }
            .confirmationDialog(
                "Reset instance data?",
                isPresented: $isConfirmingReset,
                titleVisibility: .visible,
                presenting: selection
            ) { instance in
                Button("Reset \(instance.name)", role: .destructive) { reset(instance) }
            } message: { _ in
                Text("Accounts, cookies, and local data of this instance will be removed.")
            }
            .confirmationDialog(
                "Delete instance?",
                isPresented: $isConfirmingDelete,
                titleVisibility: .visible,
                presenting: selection
            ) { instance in
                Button("Delete \(instance.name)", role: .destructive) { delete(instance) }
            } message: { _ in
                Text("The instance and all of its data will be permanently removed.")
            }
        }
    }

    private func beginRename(_ instance: AppInstance) {
        selection = instance
        draftName = instance.name
        isRenaming = true
    }

    private func beginReset(_ instance: AppInstance) {
        selection = instance
        isConfirmingReset = true
    }

    private func beginDelete(_ instance: AppInstance) {
        selection = instance
        isConfirmingDelete = true
    }

    private func commitRename() {
        let name = draftName.trimmingCharacters(in: .whitespacesAndNewlines)
        if let selection, !name.isEmpty {
            selection.name = name
        }
        selection = nil
    }

    private func reset(_ instance: AppInstance) {
        selection = nil
        let id = instance.id
        Task {
            await InstanceStorage.reset(id: id)
            instance.resetCount += 1
            instance.lastURLString = nil
        }
    }

    private func delete(_ instance: AppInstance) {
        selection = nil
        let id = instance.id
        withAnimation(.smooth) { context.delete(instance) }
        Task { await InstanceStorage.destroy(id: id) }
    }
}
