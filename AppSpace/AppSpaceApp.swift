import SwiftData
import SwiftUI

@main
struct AppSpaceApp: App {
    var body: some Scene {
        WindowGroup {
            HomeView()
        }
        .modelContainer(for: AppInstance.self)
    }
}
