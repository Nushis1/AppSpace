import SwiftUI

struct EmptyInstancesView: View {
    let onAdd: () -> Void

    var body: some View {
        ContentUnavailableView {
            Label("No Instances", systemImage: "square.stack.3d.up")
        } description: {
            Text("Add a web app and it launches as a clean, isolated instance.")
        } actions: {
            Button("Add App", action: onAdd)
                .buttonStyle(.glassProminent)
        }
        .containerRelativeFrame(.vertical)
    }
}
