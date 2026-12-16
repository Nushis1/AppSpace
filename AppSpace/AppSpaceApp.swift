import SwiftData
import SwiftUI

@main
struct AppSpaceApp: App {
    // Testy są hostowane w tej aplikacji. Bez UI nie ściga się ona z testami o magazyny WebKit.
    private let isTesting = NSClassFromString("XCTestCase") != nil

    var body: some Scene {
        WindowGroup {
            if isTesting {
                Color.clear
            } else {
                HomeView()
                    .modelContainer(for: AppInstance.self)
            }
        }
    }
}
