import SwiftData
import SwiftUI

struct RootView: View {
    let storage: Result<ModelContainer, any Error>

    var body: some View {
        switch storage {
        case .success(let container):
            HomeView()
                .modelContainer(container)
        case .failure(let error):
            ContentUnavailableView(
                "Storage Unavailable",
                systemImage: "exclamationmark.triangle",
                description: Text(error.localizedDescription)
            )
        }
    }
}
