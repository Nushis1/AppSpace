import SwiftData
import SwiftUI

@main
struct AppSpaceApp: App {
    private let storage = Result { try ModelContainer(for: AppInstance.self) }
    private let isRunningTests = NSClassFromString("XCTestCase") != nil

    var body: some Scene {
        WindowGroup {
            if isRunningTests {
                Color.clear
            } else {
                RootView(storage: storage)
            }
        }
    }
}
