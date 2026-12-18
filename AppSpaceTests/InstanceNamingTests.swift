import Testing
@testable import AppSpace

struct InstanceNamingTests {
    @Test func keepsUnusedName() {
        #expect(InstanceNaming.uniqueName(for: "YouTube", avoiding: []) == "YouTube")
    }

    @Test func appendsFirstFreeSuffix() {
        let names: Set = ["YouTube", "YouTube 2", "YouTube 4"]
        #expect(InstanceNaming.uniqueName(for: "YouTube", avoiding: names) == "YouTube 3")
    }
}
