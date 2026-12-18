import Testing
@testable import AppSpace

struct AppInstanceTests {
    @Test func startURLPrefersLastVisitedWebURL() {
        let instance = AppInstance(name: "Test", urlString: "https://example.com")
        #expect(instance.startURL?.absoluteString == "https://example.com")

        instance.lastURLString = "https://example.com/inbox"
        #expect(instance.startURL?.absoluteString == "https://example.com/inbox")

        instance.lastURLString = "tel:123"
        #expect(instance.startURL?.absoluteString == "https://example.com")
    }

    @Test func hostStripsWWWPrefix() {
        #expect(AppInstance(name: "Reddit", urlString: "https://www.reddit.com").host == "reddit.com")
    }
}
